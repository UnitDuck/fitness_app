import 'dart:convert'; 
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart'; 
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
  
  int _selectedWeight = 60; 
  int _selectedReps = 10;   

  @override
  void initState() {
    super.initState();
    // Default select the first item on startup
    _selectedExercise = _weightedExercises.first;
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
    if (_selectedExercise == null) return;

    setState(() {
      _allSavedSets.add({
        'exercise': _selectedExercise,
        'weight': _isBodyweightMode ? 0 : _selectedWeight, 
        'reps': _selectedReps,
        'timestamp': DateTime.now(),
      });
    });

    _saveSetsToDevice();
  }

  void _showNumericPicker({
    required String title,
    required int initialIndex,
    required int itemCount,
    required int Function(int index) valueMapping,
    required String unit,
    required ValueChanged<int> onValueSelected,
  }) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xff2b333d),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (BuildContext context) {
        return SizedBox(
          height: 300,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(title, style: const TextStyle(color: Colors.white70, fontSize: 16, fontWeight: FontWeight.bold)),
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: const Text('Done', style: TextStyle(color: Color(0xff94a3b7), fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ),
              const Divider(color: Colors.white12, height: 1),
              Expanded(
                child: CupertinoPicker(
                  scrollController: FixedExtentScrollController(initialItem: initialIndex),
                  itemExtent: 40,
                  magnification: 1.22,
                  squeeze: 1.2,
                  useMagnifier: true,
                  onSelectedItemChanged: (index) {
                    onValueSelected(valueMapping(index));
                  },
                  children: List.generate(itemCount, (i) {
                    final displayVal = valueMapping(i);
                    return Center(
                      child: Text(
                        '$displayVal $unit', 
                        style: const TextStyle(color: Colors.white, fontSize: 20),
                      ),
                    );
                  }),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  List<Map<String, dynamic>> get _todaysFilteredSets {
    final now = DateTime.now();
    return _allSavedSets.where((set) {
      final setDate = set['timestamp'] as DateTime;
      return setDate.year == now.year && setDate.month == now.month && setDate.day == now.day;
    }).toList();
  }

  Widget _logMetricTile({
    required String label, 
    required String value, 
    required VoidCallback onTap, 
    bool enabled = true,
  }) {
    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(10),
      child: Opacity(
        opacity: enabled ? 1.0 : 0.35, 
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: Colors.white12, width: 1)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: const TextStyle(color: Colors.white70, fontSize: 14)),
              Row(
                children: [
                  Text(value, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.normal)),
                  const SizedBox(width: 4),
                  if (enabled) const Icon(Icons.arrow_drop_down, color: Colors.white30, size: 20),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredHistoryList = _todaysFilteredSets;
    final activeExercises = _isBodyweightMode ? _bodyweightExercises : _weightedExercises;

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
                    SizedBox(
                      height: 42, 
                      child: ShaderMask(
                        shaderCallback: (Rect bounds) {
                          return const LinearGradient(
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                            colors: [
                              Colors.transparent, // Smooth fade-in at the absolute left edge
                              Colors.black,       // Fully visible active zone starts here
                              Colors.black,       // Fully visible active zone ends here
                              Colors.transparent, // Smooth fade-out at the absolute right edge
                            ],
                            stops: [0.0, 0.05, 0.95, 1.0], // Controls exactly where the fade transitions occur
                          ).createShader(bounds);
                        },
                        blendMode: BlendMode.dstIn, // Essential: tells Flutter to use the gradient as an alpha mask
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          // We add horizontal padding inside the list view so the first and last cards 
                          // can be scrolled past the faded boundaries completely if needed.
                          padding: const EdgeInsets.symmetric(horizontal: 8.0), 
                          itemCount: activeExercises.length,
                          itemBuilder: (context, index) {
                            final currentExercise = activeExercises[index];
                            final bool isSelected = _selectedExercise == currentExercise;

                            return Padding(
                              padding: const EdgeInsets.only(right: 8.0),
                              child: ChoiceChip(
                                label: Text(
                                  currentExercise,
                                  style: TextStyle(
                                    color: isSelected ? Colors.black : Colors.white,
                                    fontWeight: isSelected ? FontWeight.normal : FontWeight.normal,
                                    fontSize: 14,
                                  ),
                                ),
                                selected: isSelected,
                                selectedColor: const Color.fromARGB(255, 148, 163, 183),
                                backgroundColor: const Color(0xff4e5560),
                                showCheckmark: false,
                                side: BorderSide(
                                  color: isSelected ? const Color.fromARGB(176, 184, 200, 221) : Colors.white12,
                                  width: 1,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                onSelected: (bool selected) {
                                  if (selected) {
                                    setState(() {
                                      _selectedExercise = currentExercise;
                                    });
                                  }
                                },
                              ),
                            );
                          },
                        ),
                      ),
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
                              height: 154, 
                              padding: const EdgeInsets.all(8.0),
                              decoration: BoxDecoration(
                                color: const Color(0xff94a3b7),
                                borderRadius: BorderRadius.circular(12),
                              ),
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

                        // RIGHT HALF: Interactive Scroll Metrics Selection Panel
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              _logMetricTile(
                                label: 'Weight',
                                value: _isBodyweightMode ? 'Body' : '$_selectedWeight kg',
                                enabled: !_isBodyweightMode, 
                                onTap: () {
                                  _showNumericPicker(
                                    title: 'Select Weight',
                                    initialIndex: (_selectedWeight).clamp(0, 300),
                                    itemCount: 301, 
                                    valueMapping: (index) => index,
                                    unit: 'kg',
                                    onValueSelected: (val) => setState(() => _selectedWeight = val),
                                  );
                                },
                              ),
                              const SizedBox(height: 6),
                              
                              _logMetricTile(
                                label: 'Reps',
                                value: '$_selectedReps reps',
                                onTap: () {
                                  _showNumericPicker(
                                    title: 'Select Reps',
                                    initialIndex: _selectedReps - 1,
                                    itemCount: 100, 
                                    valueMapping: (index) => index + 1,
                                    unit: 'reps',
                                    onValueSelected: (val) => setState(() => _selectedReps = val),
                                  );
                                },
                              ),

                              const SizedBox(height: 14),

                              // LOWER ACTION SWITCH DECK ROW
                              Row(
                                children: [
                                  SizedBox(
                                    width: 48, 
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
                                          // Auto-set tracking to first item of newly active list
                                          _selectedExercise = value 
                                              ? _bodyweightExercises.first 
                                              : _weightedExercises.first; 
                                        });
                                      },
                                    ),
                                  ),
                                  
                                  const SizedBox(width: 12),

                                  Expanded(
                                    child: ElevatedButton(
                                      onPressed: _addSet,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: const Color(0xff94a3b7),
                                        foregroundColor: Colors.black,
                                        minimumSize: const Size(0, 42), 
                                        elevation: 0,
                                        padding: const EdgeInsets.symmetric(horizontal: 4), 
                                        side: const BorderSide(
                                          color: Color.fromARGB(176, 184, 200, 221),
                                          width: 1.5,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                      ),
                                      child: const Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Icon(Icons.add, size: 16),
                                          SizedBox(width: 2),
                                          Text(
                                            'Set', 
                                            style: TextStyle(fontWeight: FontWeight.normal, fontSize: 13),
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
            
            const Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                SizedBox(width: 8),
                Text('Today\'s Session History', style: TextStyle(fontSize: 18, fontWeight: FontWeight.normal, color: Colors.white)),
              ],
            ),
            const Divider(thickness: 1, endIndent: 5, indent: 5),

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
                                : '${weight.toInt()} kg × $reps reps'; 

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
                                    style: const TextStyle(fontWeight: FontWeight.normal, color: Colors.white),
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