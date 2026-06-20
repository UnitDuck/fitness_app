import 'dart:convert'; 
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class WorkoutLogScreen extends StatefulWidget {
  const WorkoutLogScreen({super.key});

  @override
  State<WorkoutLogScreen> createState() => _WorkoutLogScreenState();
}

class _WorkoutLogScreenState extends State<WorkoutLogScreen> {
  final List<String> _weightedExercises = [
    'Flat Bench Press',
    'Incline Bench Press',
    'Flat Dumbbell Press',
    'Incline Dumbbell Press',
  ];

  final List<String> _bodyweightExercises = [
    'Pull-ups',
    'Push-ups',
    'Dips',
  ];

  bool _isBodyweightMode = false;

  final Map<String, String> _exerciseImages = {
    'Flat Bench Press': 'assets/images/flat_bench_press.png',
    'Incline Bench Press': 'assets/images/incline_bench_press.png',
    'Flat Dumbbell Press': 'assets/images/flat_dumbbell_press.png',
    'Incline Dumbbell Press': 'assets/images/incline_dumbbell_press.png',
    'Pull-ups': 'assets/images/pull-ups.png',
    'Push-ups': 'assets/images/push-ups.png',
    'Dips': 'assets/images/dips.png',
  };

  String? _selectedExercise;
  List<Map<String, dynamic>> _allSavedSets = [];
  
  final _weightController = TextEditingController();
  final _repsController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadSetsFromDevice();
  }

  Future<void> _loadSetsFromDevice() async {
    final prefs = await SharedPreferences.getInstance();
    final String? encryptedJsonString = prefs.getString('saved_workout_sets');

    if (encryptedJsonString != null) {
      final List<dynamic> decodedList = jsonDecode(encryptedJsonString);
      setState(() {
        _allSavedSets = decodedList.map((item) {
          return {
            'exercise': item['exercise'],
            'weight': item['weight'],
            'reps': item['reps'],
            'timestamp': DateTime.parse(item['timestamp']),
          };
        }).toList();
      });
    }
  }

  Future<void> _saveSetsToDevice() async {
    final prefs = await SharedPreferences.getInstance();
    final List<Map<String, dynamic>> jsonReadyList = _allSavedSets.map((item) {
      return {
        'exercise': item['exercise'],
        'weight': item['weight'],
        'reps': item['reps'],
        'timestamp': (item['timestamp'] as DateTime).toIso8601String(),
      };
    }).toList();

    final String encodedString = jsonEncode(jsonReadyList);
    await prefs.setString('saved_workout_sets', encodedString);
  }

  void _addSet() {
    bool isInputInvalid = _selectedExercise == null || _repsController.text.isEmpty;
    if (!_isBodyweightMode && _weightController.text.isEmpty) {
      isInputInvalid = true;
    }

    if (isInputInvalid) return;

    setState(() {
      _allSavedSets.add({
        'exercise': _selectedExercise,
        'weight': _isBodyweightMode ? 0.0 : (double.tryParse(_weightController.text) ?? 0.0),
        'reps': int.tryParse(_repsController.text) ?? 0,
        'timestamp': DateTime.now(),
      });
      
      _weightController.clear();
      _repsController.clear();
    });

    _saveSetsToDevice();
  }

  List<Map<String, dynamic>> get _todaysFilteredSets {
    final now = DateTime.now();
    return _allSavedSets.where((set) {
      final setDate = set['timestamp'] as DateTime;
      return setDate.year == now.year && setDate.month == now.month && setDate.day == now.day;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final filteredHistoryList = _todaysFilteredSets;

    return Scaffold(
      backgroundColor: const Color(0xff1a1e24),
      appBar: AppBar(
        title: const Text(
          'Workout Tracker', 
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xff1a1e24),
        foregroundColor: const Color(0xffffffff),
        elevation: 0,
        // REMOVED actions array entirely to clean up the navigation layout header!
      ),
      body: Padding(
        padding: const EdgeInsets.only(top: 12.0, left: 12.0, right: 12.0, bottom: 16.0),
        child: Column(
          children: [
            // 1. INPUT SECTION CARD
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              color: const Color(0xff353e4a),
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  children: [
                    DropdownButtonFormField<String>(
                      initialValue: _selectedExercise,
                      hint: Text(
                        'Select Exercise',
                        style: TextStyle(color: Colors.white.withAlpha(128), fontWeight: FontWeight.bold, fontSize: 18),
                      ),
                      dropdownColor: const Color(0xff353e4a),
                      style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.normal),
                      decoration: const InputDecoration(
                        contentPadding: EdgeInsets.symmetric(horizontal: 5, vertical: 5),
                      ),
                      items: (_isBodyweightMode ? _bodyweightExercises : _weightedExercises).map((String exercise) {
                        return DropdownMenuItem<String>(
                          value: exercise,
                          child: Text(exercise),
                        );
                      }).toList(),
                      onChanged: (String? newValue) {
                        setState(() {
                          _selectedExercise = newValue;
                        });
                      },
                    ),

                    const SizedBox(height: 16),

                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start, 
                      children: [
                        // LEFT HALF: The Exercise Image
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              color: const Color(0xff94a3b7), 
                              height: 154, 
                              padding: const EdgeInsets.all(8.0),
                              child: Image.asset(
                                _exerciseImages[_selectedExercise] ?? 'assets/images/default_placeholder.png',
                                fit: BoxFit.contain,
                                errorBuilder: (context, error, stackTrace) {
                                  return const Icon(
                                    Icons.fitness_center, 
                                    color: Colors.white54, 
                                    size: 110,
                                  );
                                },
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(width: 16),

                        // RIGHT HALF: Stacking Inputs & Action Row Components
                        Expanded(
                          child: Column(
                            children: [
                              TextFormField(
                                controller: _weightController,
                                keyboardType: TextInputType.number,
                                style: const TextStyle(color: Colors.white),
                                enabled: !_isBodyweightMode, // Reverted to freeze input without changing label text
                                decoration: InputDecoration(
                                  labelText: 'Weight (kg)',
                                  labelStyle: TextStyle(color: Colors.white.withAlpha(128)),
                                ),
                              ),
                              const SizedBox(height: 8),
                              TextFormField(
                                controller: _repsController,
                                keyboardType: TextInputType.number,
                                style: const TextStyle(color: Colors.white),
                                decoration: InputDecoration(
                                  labelText: 'Reps',
                                  labelStyle: TextStyle(color: Colors.white.withAlpha(128)),
                                ),
                              ),

                              const SizedBox(height: 14),

                              // FIXED: Compact, overflow-proof action row
                              Row(
                                children: [
                                  // 1. LEFT SIDE: Fixed-width Switch (No Expanded, no container overhead)
                                  SizedBox(
                                    width: 48, // Gives the switch exactly what it needs to sit comfortably
                                    height: 42,
                                    child: Switch(
                                      value: _isBodyweightMode,
                                      activeThumbColor: const Color(0xff94a3b7),
                                      activeTrackColor: const Color(0xff94a3b7).withAlpha(100),
                                      inactiveThumbColor: Colors.white38,
                                      inactiveTrackColor: Colors.white12,
                                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                      onChanged: (bool value) {
                                        setState(() {
                                          _isBodyweightMode = value;
                                          _selectedExercise = null; 
                                          _weightController.clear();
                                        });
                                      },
                                    ),
                                  ),
                                  
                                  // A tightened safety gap to maximize button space
                                  const SizedBox(width: 16),

                                  // 2. RIGHT SIDE: Expanded Button taking up all remaining width
                                  Expanded(
                                    child: ElevatedButton(
                                      onPressed: _addSet,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: const Color(0xff94a3b7),
                                        foregroundColor: Colors.black,
                                        minimumSize: const Size(0, 42), 
                                        elevation: 0,
                                        // CRUCIAL: Reduces default internal padding so content doesn't push outward
                                        padding: const EdgeInsets.symmetric(horizontal: 4), 
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                      ),
                                      // Simplified content to prevent text clipping
                                      child: const Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Icon(Icons.add, size: 16),
                                          SizedBox(width: 2),
                                          Text(
                                            'Set', 
                                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            
            // 2. OUTPUT HISTORY HEADER
            const Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                SizedBox(width: 8),
                Text('Today\'s Session History', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
              ],
            ),
            const Divider(thickness: 1, endIndent: 5, indent: 5),

            // 3. LOGGED SETS SCROLLING LIST
            Expanded(
              child: filteredHistoryList.isEmpty
                  ? const Center(child: Text('No sets logged yet. Get to work!'))
                  : ClipRect(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4.0), 
                        child: ListView.builder(
                          padding: EdgeInsets.zero,
                          itemCount: filteredHistoryList.length,
                          itemBuilder: (context, index) {
                            final reversedIndex = filteredHistoryList.length - 1 - index;
                            final item = filteredHistoryList[reversedIndex];
                            
                            final String exerciseName = item['exercise']?.toString() ?? 'Unknown';
                            final double weight = double.tryParse(item['weight']?.toString() ?? '0') ?? 0.0;
                            final int reps = int.tryParse(item['reps']?.toString() ?? '0') ?? 0;
                            
                            String formattedTime = '--:--';
                            if (item['timestamp'] != null) {
                              try {
                                final DateTime time = item['timestamp'] is DateTime 
                                    ? item['timestamp'] 
                                    : DateTime.parse(item['timestamp'].toString());
                                    
                                formattedTime = '${time.hour}:${time.minute.toString().padLeft(2, '0')}';
                              } catch (_) {}
                            }

                            final String subtitleText = weight == 0.0 
                                ? '$reps reps' 
                                : '$weight kg × $reps reps';

                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4.0),
                              child: Material(
                                color: const Color(0xff353e4a),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                child: ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor: const Color(0xff94a3b7),
                                    foregroundColor: Colors.black,
                                    child: Text('${reversedIndex + 1}'),
                                  ),
                                  title: Text(
                                    exerciseName, 
                                    style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
                                  ),
                                  subtitle: Text(
                                    subtitleText,
                                    style: const TextStyle(color: Color.fromRGBO(154, 159, 165, 1)),
                                  ),
                                  trailing: Text(
                                    formattedTime,
                                    style: const TextStyle(color: Color.fromRGBO(154, 159, 165, 1)),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}