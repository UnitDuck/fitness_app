import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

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
          'weight': (item['weight'] as num).toInt(),
          'reps': (item['reps'] as num).toInt(),
          'timestamp': DateTime.parse(item['timestamp'] as String),
        };
      }).toList();
    } catch (_) {
      return [];
    }
  }

  /// Appends a bodyweight entry to a historical timeline tracking array.
  /// Call this inside your _saveBodyweight methods alongside your standard save!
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
        if (log['weight'] > maxWeight) {
          maxWeight = log['weight'];
        }
      }
    }
    return maxWeight;
  }

  /// Computes the PR achieved *within* a specific historical window, and the delta growth 
  /// compared to the baseline period immediately *before* that window opened.
  static Map<String, dynamic> getPRDelta({
    required List<Map<String, dynamic>> logs,
    required String exercise,
    required int daysWindow, // 30, 90, 180, or 0 for All Time
  }) {
    final now = DateTime.now();
    final windowCutoff = now.subtract(Duration(days: daysWindow));

    double currentWindowPR = 0.0;
    double baselinePR = 0.0;

    // Sort logs chronologically to handle timeline calculations safely
    final sortedLogs = List<Map<String, dynamic>>.from(logs)
      ..sort((a, b) => (a['timestamp'] as DateTime).compareTo(b['timestamp'] as DateTime));

    for (var log in sortedLogs) {
      if (log['exercise'] != exercise) continue;

      final DateTime logDate = log['timestamp'];
      final double weight = log['weight'];

      if (daysWindow == 0) {
        // For All-Time view, compare latest logged PR with their very first tracked session entry
        if (currentWindowPR == 0.0) {
          baselinePR = weight; 
        }
        if (weight > currentWindowPR) currentWindowPR = weight;
      } else {
        // Standard window logic (e.g., 1 Month)
        if (logDate.isAfter(windowCutoff)) {
          if (weight > currentWindowPR) currentWindowPR = weight;
        } else {
          if (weight > baselinePR) baselinePR = weight;
        }
      }
    }

    // Edge case handling: If no historical baseline exists, fallback to current window minimum or default 0
    if (baselinePR == 0.0) baselinePR = currentWindowPR;
    
    double delta = currentWindowPR - baselinePR;

    return {
      'currentPR': currentWindowPR,
      'delta': delta,
      'isNew': baselinePR == currentWindowPR && delta == 0,
    };
  }
}