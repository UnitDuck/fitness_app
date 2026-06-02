import 'dart:convert'; 
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class WorkoutLogScreen extends StatefulWidget {
  const WorkoutLogScreen({super.key});

  @override
  State<WorkoutLogScreen> createState() => _WorkoutLogScreenState();
}

class _WorkoutLogScreenState extends State<WorkoutLogScreen> {
  // Simple state lists to hold our user input numbers temporarily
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
            // Convert the saved String timestamp back into a real, live DateTime object
            'timestamp': DateTime.parse(item['timestamp']),
          };
        }).toList();
      });
    }
  }

  // SAVE: Converts our live map array into a flat JSON string and writes to disk
  Future<void> _saveSetsToDevice() async {
    final prefs = await SharedPreferences.getInstance();
    
    // We must map our DateTime objects into ISO-8601 strings so JSON encoder can read it safely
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
      
      // Clear input fields for the next set, but keep exercise name filled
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
      backgroundColor: Color(0xff1a1e24),
      appBar: AppBar(
        title: Transform.translate(
          offset: const Offset(4.0, 0.0),
          child: const Text(
            'Workout Tracker', 
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24),
          ),
        ),
        centerTitle: false,
        backgroundColor: Color(0xff1a1e24),
        foregroundColor: Color(0xffffffff),
        elevation: 0,

        actions: [
          IconButton(
            iconSize: 28,

            padding: EdgeInsets.zero,

            constraints: const BoxConstraints(),
            tooltip: _isBodyweightMode ? 'Bodyweight' : 'Weighted',

            hoverColor: Colors.white.withValues(alpha: 0.1),  // Soft white glow on hover
            // Switch the icon look based on which mode is selected
            icon: Icon(
              _isBodyweightMode ? Icons.accessibility_new : Icons.fitness_center,
              color: Colors.white,
            ),
            onPressed: () {
              setState(() {
                _isBodyweightMode = !_isBodyweightMode; // Flips true to false, or false to true
                _selectedExercise = null; // Reset the selected dropdown item so it doesn't mismatch
                _weightController.clear(); // Clear out old weight inputs automatically
              });
            },
          ),
          const SizedBox(width: 20), // Little padding from the right edge of the screen
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.only(
          top: 4.0,
          left: 16.0,
          right: 16.0,
          bottom: 16.0,
        ),
        child: Column(
          children: [
            // 1. INPUT SECTION CARD
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20)
              ),
              color: Color(0xff353e4a),
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  children: [

                    DropdownButtonFormField<String>(
                      initialValue: _selectedExercise,
                      hint: Text(
                        'Select Exercise',
                        style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontWeight: FontWeight.bold, fontSize: 18),
                      ),
                      dropdownColor: const Color(0xff353e4a),
                      style: const TextStyle(color: Color.fromRGBO(255, 255, 255, 1), fontSize: 18, fontWeight: FontWeight.normal,),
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
                      crossAxisAlignment: CrossAxisAlignment.start, // Aligns elements nicely at the top edge
                      children: [
                        // LEFT HALF: The Exercise Image
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12), // Softens image corners to match cards
                            child: Container(
                              color: const Color(0xff94a3b7), 
                              height: 154, // Keep the height locked on the container wrapper
                              padding: const EdgeInsets.all(8.0),

                              child: Image.asset(
                                _exerciseImages[_selectedExercise] ?? 'assets/images/default_placeholder.png',
                                fit: BoxFit.contain,
                                errorBuilder: (context, error, stackTrace) {
                                  return const Icon(
                                    Icons.fitness_center, 
                                    color: Colors.white54, 
                                    size: 140,
                                  );
                                },
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(width: 16), // The vertical channel gap between image and text fields

                        // RIGHT HALF: Stacking Weight and Reps inputs vertically
                        Expanded(
                          child: Column(
                            children: [
                              TextFormField(
                                controller: _weightController,
                                keyboardType: TextInputType.number,
                                style: const TextStyle(color: Colors.white),

                                enabled: !_isBodyweightMode,

                                decoration: InputDecoration(
                                  labelText: 'Weight (kg)',
                                  labelStyle: TextStyle(color: Colors.white.withValues(alpha: 0.5)),
                                ),
                              ),
                              const SizedBox(height: 8),
                              TextFormField(
                                controller: _repsController,
                                keyboardType: TextInputType.number,
                                style: const TextStyle(color: Colors.white),
                                decoration: InputDecoration(
                                  labelText: 'Reps',
                                  labelStyle: TextStyle(color: Colors.white.withValues(alpha: 0.5)),
                                ),
                              ),

                              const SizedBox(height: 12),

                              ElevatedButton.icon(
                                onPressed: _addSet,
                                icon: const Icon(Icons.add),
                                label: const Text('Log Set'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Color(0xff94a3b7),
                                  foregroundColor: Colors.black,
                                  minimumSize: const Size(double.infinity, 45),
                                ),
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
            const Divider(
              thickness: 1,
              endIndent: 5,
              indent: 5,
            ),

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
                            
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4.0),
                              child: Material (
                                color: const Color(0xff353e4a),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),

                                child: ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor: const Color(0xff94a3b7),
                                    foregroundColor: Colors.black,
                                    child: Text('${reversedIndex + 1}'),
                                  ),
                                  title: Text(
                                    item['exercise'], 
                                    style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
                                  ),
                                  subtitle: Text(
                                    item['weight'] == 0.0
                                      ? '${item['reps']} reps'
                                      : '${item['weight']} kg × ${item['reps']} reps',

                                    style: const TextStyle(color: Color.fromRGBO(154, 159, 165, 1)),
                                  ),
                                  trailing: Text(
                                    '${item['timestamp'].hour}:${item['timestamp'].minute.toString().padLeft(2, '0')}',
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
/////////////////////////////////////////////

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _daysSinceLastWorkout = 0;
  double _currentBodyweight = 0.0;
  
  bool _isEditingWeight = false;
  final _weightInputController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _calculateDaysSinceLastWorkout();
    _loadBodyweight();
  }

  // 1. CALCULATE DAYS ELAPSED: Reads the shared workout log to find the latest timestamp
  Future<void> _calculateDaysSinceLastWorkout() async {
    final prefs = await SharedPreferences.getInstance();
    final String? encryptedJsonString = prefs.getString('saved_workout_sets');

    if (encryptedJsonString != null) {
      final List<dynamic> decodedList = jsonDecode(encryptedJsonString);
      if (decodedList.isNotEmpty) {
        // Find the absolute latest timestamp in the history list
        DateTime latestDate = DateTime.parse(decodedList.first['timestamp']);
        for (var item in decodedList) {
          final itemDate = DateTime.parse(item['timestamp']);
          if (itemDate.isAfter(latestDate)) {
            latestDate = itemDate;
          }
        }

        final now = DateTime.now();
        // Calculate the absolute difference in days
        final difference = now.difference(latestDate).inDays;
        
        setState(() {
          _daysSinceLastWorkout = difference < 0 ? 0 : difference;
        });
        return;
      }
    }
    
    // Default fallback if no sets have ever been logged
    setState(() {
      _daysSinceLastWorkout = 0;
    });
  }

  // 2. LOAD BODYWEIGHT: Pulls user weight from disk
  Future<void> _loadBodyweight() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _currentBodyweight = prefs.getDouble('user_bodyweight') ?? 0.0;
      _weightInputController.text = _currentBodyweight == 0.0 ? '' : _currentBodyweight.toString();
    });
  }

  // 3. SAVE BODYWEIGHT: Writes updated weight to disk
  Future<void> _saveBodyweight(double newWeight) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('user_bodyweight', newWeight);
    setState(() {
      _currentBodyweight = newWeight;
    });
  }

  @override
  void dispose() {
    _weightInputController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff1a1e24), // Matches your background palette
      appBar: AppBar(
        title: Transform.translate(
          offset: const Offset(4.0, 0.0),
          child: const Text(
            'Dashboard', 
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 26),
          ),
        ),
        centerTitle: false,
        backgroundColor: const Color(0xff1a1e24),
        foregroundColor: const Color(0xffffffff),
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ROW CONTAINER FOR THE TOP TWO CARDS
            Row(
              children: [
                // LEFT CARD: Days since last workout
                Expanded(
                  child: Container(
                    height: 120,
                    decoration: BoxDecoration(
                      color: const Color(0xff353e4a), // Matches your card color
                      borderRadius: BorderRadius.circular(20),
                    ),
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        RichText(
                          text: TextSpan(
                            children: [
                              // The big bold number
                              TextSpan(
                                text: '$_daysSinceLastWorkout ',
                                style: const TextStyle(
                                  color: Colors.white, 
                                  fontSize: 48, 
                                  fontWeight: FontWeight.bold
                                ),
                              ),
                              // The smaller label matching your lower description style
                              const TextSpan(
                                text: 'days',
                                style: TextStyle(
                                  color: Colors.white70, 
                                  fontSize: 20, 
                                  fontWeight: FontWeight.w500
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Text(
                          'Since Last Workout',
                          style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  ),
                ),
                
                const SizedBox(width: 16), // Gap channel between the cards

                // RIGHT CARD: Dynamic inline weight editing card
                Expanded(
                  child: Container(
                    height: 120,
                    decoration: BoxDecoration(
                      color: const Color(0xff353e4a),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    padding: const EdgeInsets.only(left: 16.0, right: 4.0, top: 4.0, bottom: 16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Card Header Row: Text + Edit Action Button
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(right: 12.0, top: 12.0),
                              child: _isEditingWeight
                                  ? SizedBox(
                                      height: 52,
                                      child: TextFormField(
                                        controller: _weightInputController,
                                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                        style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.bold),
                                        autofocus: true,
                                        decoration: const InputDecoration(
                                          isDense: true,
                                          contentPadding: EdgeInsets.symmetric(vertical: 4),
                                          suffixText: 'kg',
                                          suffixStyle: TextStyle(color: Colors.white70, fontSize: 16),
                                          enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.white38)),
                                          focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Color(0xff94a3b7))),
                                        ),
                                      ),
                                    )
                                  : RichText(
                                    text: TextSpan(
                                      children: [
                                        // The big bold number
                                        TextSpan(
                                          text: '$_currentBodyweight ',
                                          style: const TextStyle(
                                            color: Colors.white, 
                                            fontSize: 48, 
                                            fontWeight: FontWeight.bold
                                          ),
                                        ),
                                        // The smaller label matching your lower description style
                                        const TextSpan(
                                          text: 'kg',
                                          style: TextStyle(
                                            color: Colors.white70, 
                                            fontSize: 20, 
                                            fontWeight: FontWeight.w500
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                            ),
                            IconButton(
                              iconSize: 20,
                              icon: Icon(
                                _isEditingWeight ? Icons.done : Icons.tune,
                                color: _isEditingWeight ? const Color(0xff94a3b7) : Colors.white70,
                              ),
                              onPressed: () {
                                setState(() {
                                  if (_isEditingWeight) {
                                    // Turning off edit mode -> Save the value safely
                                    double parsedWeight = double.tryParse(_weightInputController.text) ?? 0.0;
                                    _saveBodyweight(parsedWeight);
                                    _isEditingWeight = false;
                                  } else {
                                    // Turning on edit mode
                                    _isEditingWeight = true;
                                  }
                                });
                              },
                            ),
                          ],
                        ),
                        
                        const Spacer(),

                        const Text(
                          'Current Weight',
                          style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w500),
                        ),

                        // Card Footer Content: Interactive swap between text and textfield
                        
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key});
  @override
  Widget build(BuildContext context) => const Center(child: Text('History & Statistics', style: TextStyle(fontSize: 24)));
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});
  @override
  Widget build(BuildContext context) => const Center(child: Text('User Profile', style: TextStyle(fontSize: 24)));
}

class MainShellPage extends StatefulWidget {
  const MainShellPage({super.key});

  @override
  State<MainShellPage> createState() => _MainShellPageState();
}

class _MainShellPageState extends State<MainShellPage> {
  // Keeps track of which navigation item is highlighted
  int _currentIndex = 0; // Default to 1 so it opens up straight on your logging screen!

  // The array of screens your navigation bar can pull onto the frame
  final List<Widget> _pages = [
    const HomeScreen(),
    const WorkoutLogScreen(), // Your existing advanced logging widget code
    const StatisticsScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // The body updates dynamically to display whichever screen matches our active index
      body: _pages[_currentIndex],
      
      // THE BOTTOM NAVIGATION BAR (Material 3 standard)
      bottomNavigationBar: NavigationBarTheme(
        data: NavigationBarThemeData(
          indicatorColor: const Color(0xff94a3b7), // The pill background color around active icons
          labelTextStyle: WidgetStateProperty.all(
            const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.white),
          ),
        ),
        child: NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected: (int index) {
            setState(() {
              _currentIndex = index; // Updates state and repaints body canvas
            });
          },
          backgroundColor: const Color(0xff1a1e24), // Matches your app's deep background color
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined, color: Colors.white70),
              selectedIcon: Icon(Icons.home, color: Colors.black),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.fitness_center_outlined, color: Colors.white70),
              selectedIcon: Icon(Icons.fitness_center, color: Colors.black),
              label: 'Workout',
            ),
            NavigationDestination(
              icon: Icon(Icons.analytics_outlined, color: Colors.white70),
              selectedIcon: Icon(Icons.analytics, color: Colors.black),
              label: 'Statistics',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline, color: Colors.white70),
              selectedIcon: Icon(Icons.person, color: Colors.black),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}