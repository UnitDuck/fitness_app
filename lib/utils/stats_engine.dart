import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class ExerciseStats {
  final String exerciseName;
  final String maxWeight;
  final String delta;
  final bool isPositive;

  ExerciseStats({
    required this.exerciseName,
    required this.maxWeight,
    required this.delta,
    required this.isPositive,
  });
}

class StatsEngine {
  /// Loads all raw workout logs from local storage
  static Future<List<Map<String, dynamic>>> loadRawLogs() async {
    final prefs = await SharedPreferences.getInstance();
    final String? jsonString = prefs.getString('saved_workout_sets');
    if (jsonString == null) return [];

    try {
      final List<dynamic> decoded = jsonDecode(jsonString);
      return decoded.map((item) {
        return {
          'exercise': item['exercise'] as String,
          'weight': (item['weight'] as num).toDouble(),
          'reps': (item['reps'] as num).toInt(),
          'timestamp': DateTime.parse(item['timestamp'] as String),
        };
      }).toList();
    } catch (_) {
      return [];
    }
  }

  /// Appends a bodyweight entry to a historical timeline tracking array.
  static Future<void> logBodyweightHistory(int weight) async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> history = prefs.getStringList('bodyweight_history_log') ?? [];
    
    final entry = {
      'weight': weight,
      'timestamp': DateTime.now().toIso8601String(),
    };
    
    history.add(jsonEncode(entry));
    await prefs.setStringList('bodyweight_history_log', history);
  }

  /// Parses historical bodyweight entries into a clean chronology matching the time window
  static Future<Map<DateTime, double>> getBodyweightTimeline(int daysWindow) async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> rawHistory = prefs.getStringList('bodyweight_history_log') ?? [];
    final Map<DateTime, double> timeline = {};
    
    final now = DateTime.now();
    final cutoffDate = now.subtract(Duration(days: daysWindow));

    for (var rawEntry in rawHistory) {
      try {
        final entry = jsonDecode(rawEntry);
        final date = DateTime.parse(entry['timestamp'] as String);
        
        // Filter out entries outside our active target time horizon window
        if (daysWindow != 0 && date.isBefore(cutoffDate)) continue;
        
        // Normalize time to midnight to easily map chart X-axis coordinates
        final normalDate = DateTime(date.year, date.month, date.day);
        timeline[normalDate] = (entry['weight'] as num).toDouble();
      } catch (_) {}
    }
    return timeline;
  }

  /// Computes the absolute All-Time Personal Record (PR) for every unique exercise logged.
  static double calculateAllTimePR(List<Map<String, dynamic>> logs, String exercise) {
    double maxWeight = 0.0;
    for (var log in logs) {
      if (log['exercise'] == exercise) {
        if ((log['weight'] as double) > maxWeight) {
          maxWeight = log['weight'];
        }
      }
    }
    return maxWeight;
  }

  /// Computes the PR achieved *within* a specific historical window, and the delta growth 
  /// compared to the baseline period immediately *before* that window opened.
  /// Works for both weighted exercises (evaluates weight) and bodyweight exercises (evaluates reps).
  static Map<String, dynamic> getPRDelta({
    required List<Map<String, dynamic>> logs,
    required String exercise,
    required int daysWindow, // 30, 90, 180, or 0 for All Time
  }) {
    final now = DateTime.now();
    final windowCutoff = now.subtract(Duration(days: daysWindow));

    // Filter logs for this specific exercise and sort chronologically (oldest -> newest)
    final exerciseLogs = logs
        .where((log) => log['exercise'] == exercise)
        .toList()
      ..sort((a, b) => (a['timestamp'] as DateTime).compareTo(b['timestamp'] as DateTime));

    if (exerciseLogs.isEmpty) {
      return {'currentPR': 0.0, 'delta': 0.0, 'isBodyweight': false, 'isNew': true};
    }

    // Check if this exercise is bodyweight based on its first log entry
    final bool isBodyweight = (exerciseLogs.first['weight'] as num).toDouble() == 0.0;

    double currentWindowPR = 0.0;
    double baselinePR = 0.0;

    final DateTime oldestLogDate = exerciseLogs.first['timestamp'] as DateTime;
    final bool logsAreNewerThanWindow = daysWindow != 0 && oldestLogDate.isAfter(windowCutoff);

    // Extract performance metric (reps for bodyweight, weight for weighted)
    double getMetric(Map<String, dynamic> log) {
      if (isBodyweight) {
        return (log['reps'] as num).toDouble();
      } else {
        return (log['weight'] as num).toDouble();
      }
    }

    if (daysWindow == 0 || logsAreNewerThanWindow) {
      baselinePR = getMetric(exerciseLogs.first);

      for (var log in exerciseLogs) {
        final double metric = getMetric(log);
        if (metric > currentWindowPR) currentWindowPR = metric;
      }
    } else {
      // Standard window calculation (user has history older than the cutoff date)
      for (var log in exerciseLogs) {
        final DateTime logDate = log['timestamp'] as DateTime;
        final double metric = getMetric(log);

        if (logDate.isAfter(windowCutoff)) {
          if (metric > currentWindowPR) currentWindowPR = metric;
        } else {
          if (metric > baselinePR) baselinePR = metric;
        }
      }
    }

    if (currentWindowPR == 0.0) currentWindowPR = baselinePR;

    double delta = currentWindowPR - baselinePR;

    return {
      'currentPR': currentWindowPR,
      'delta': delta,
      'isBodyweight': isBodyweight,
      'isNew': baselinePR == currentWindowPR && delta == 0,
    };
  }

  /// NEW METHOD: Generates list of ExerciseStats models for StatsScreen UI cards
  /// Generates list of ExerciseStats models for StatsScreen UI cards
  /// Generates list of ExerciseStats models sorted by most recently logged exercise first
  static Future<List<ExerciseStats>> getExercisePerformance(int daysWindow) async {
    final logs = await loadRawLogs();
    if (logs.isEmpty) return [];

    // Extract unique exercise names
    final uniqueExercises = logs.map((l) => l['exercise'] as String).toSet();

    // Map each exercise to its most recent logged timestamp
    final Map<String, DateTime> latestTimestamps = {};
    for (var log in logs) {
      final String exercise = log['exercise'] as String;
      final DateTime timestamp = log['timestamp'] as DateTime;
      
      if (!latestTimestamps.containsKey(exercise) || timestamp.isAfter(latestTimestamps[exercise]!)) {
        latestTimestamps[exercise] = timestamp;
      }
    }

    final List<ExerciseStats> results = [];

    for (var exercise in uniqueExercises) {
      final prData = getPRDelta(
        logs: logs,
        exercise: exercise,
        daysWindow: daysWindow,
      );

      final double currentPR = prData['currentPR'] as double;
      final double delta = prData['delta'] as double;
      final bool isBodyweight = prData['isBodyweight'] as bool;

      // Skip rendering exercises with no tracked data for this period
      if (currentPR == 0.0 && daysWindow != 0) continue;

      String maxWeightDisplay = isBodyweight
          ? '${currentPR.toInt()} reps'
          : '${currentPR.toInt()} kg';

      String unit = isBodyweight ? 'reps' : 'kg';
      String deltaDisplay = delta >= 0 
          ? '+${delta.toInt()} $unit' 
          : '${delta.toInt()} $unit';

      results.add(ExerciseStats(
        exerciseName: exercise,
        maxWeight: maxWeightDisplay,
        delta: deltaDisplay,
        isPositive: delta >= 0,
      ));
    }

    // SORT: Exercise with the newest logged set comes first!
    results.sort((a, b) {
      final timeA = latestTimestamps[a.exerciseName] ?? DateTime.fromMillisecondsSinceEpoch(0);
      final timeB = latestTimestamps[b.exerciseName] ?? DateTime.fromMillisecondsSinceEpoch(0);
      return timeB.compareTo(timeA); // Descending order
    });

    return results;
  }
}