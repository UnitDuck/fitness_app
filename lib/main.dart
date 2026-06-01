import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  runApp(const GymTrackerApp());
}

class GymTrackerApp extends StatelessWidget {
  const GymTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Color(0xff1a1e24)),
        useMaterial3: true,

        textTheme: GoogleFonts.interTextTheme(
          Theme.of(context).textTheme.copyWith(
            bodyLarge: const TextStyle(color: Colors.white),
            bodyMedium: const TextStyle(color: Colors.white),
            titleLarge: const TextStyle(color: Colors.white),
          ),
        ),
      ),
      home: const WorkoutLogScreen(),
    );
  }
}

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

  final List<Map<String, dynamic>> _loggedSets = [];
  
  final _weightController = TextEditingController();
  final _repsController = TextEditingController();

  void _addSet() {
    bool isInputInvalid = _selectedExercise == null || _repsController.text.isEmpty;
    if (!_isBodyweightMode && _weightController.text.isEmpty) {
      isInputInvalid = true;
    }

    if (isInputInvalid) return;

    setState(() {
      _loggedSets.add({
        'exercise': _selectedExercise,
        'weight': double.tryParse(_weightController.text) ?? 0.0,
        'reps': int.tryParse(_repsController.text) ?? 0,
        'timestamp': DateTime.now(),
      });
      
      // Clear input fields for the next set, but keep exercise name filled
      _weightController.clear();
      _repsController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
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
              child: _loggedSets.isEmpty
                  ? const Center(child: Text('No sets logged yet. Get to work!'))
                  : ListView.builder(
                      itemCount: _loggedSets.length,
                      itemBuilder: (context, index) {
                        final reversedIndex = _loggedSets.length - 1 - index;
                        final item = _loggedSets[reversedIndex];
                        
                        // We use Padding instead of Card to give spacing between your items
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4.0),
                          child: ListTile(
                            tileColor: const Color(0xff353e4a),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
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
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}