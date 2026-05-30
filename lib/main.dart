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
  final List<Map<String, dynamic>> _loggedSets = [];
  
  final _exerciseController = TextEditingController();
  final _weightController = TextEditingController();
  final _repsController = TextEditingController();

  void _addSet() {
    if (_exerciseController.text.isEmpty || 
        _weightController.text.isEmpty || 
        _repsController.text.isEmpty) {
      return; // Quick check to ensure fields aren't completely blank
    }

    setState(() {
      _loggedSets.add({
        'exercise': _exerciseController.text,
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
            'Gym Tracker', 
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24),
          ),
        ),
        centerTitle: false,
        backgroundColor: Color(0xff1a1e24),
        foregroundColor: Color(0xffffffff),
        elevation: 0,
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
              color: Color(0xff353e4a),
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  children: [
                    TextFormField(
                      controller: _exerciseController,
                      decoration: const InputDecoration(
                        labelText: 'Exercise (e.g., Bench Press)',
                        labelStyle: TextStyle(
                          color: Color.fromRGBO(255, 255, 255, 0.75),
                          fontWeight: FontWeight.bold,
                        )
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _weightController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Weight (kg)',
                              labelStyle: TextStyle(
                                color: Color.fromRGBO(255, 255, 255, 0.75),
                                fontWeight: FontWeight.bold,
                              )
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: TextFormField(
                            controller: _repsController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Reps',
                              labelStyle: TextStyle(
                                color: Color.fromRGBO(255, 255, 255, 0.75),
                                fontWeight: FontWeight.bold,
                              )
                            ),
                          ),
                        ),
                      ],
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
                        final item = _loggedSets[index];
                        return Card(
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: Colors.teal.shade100,
                              child: Text('${index + 1}'),
                            ),
                            title: Text(item['exercise'], style: const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Text('${item['weight']} kg × ${item['reps']} reps'),
                            trailing: Text(
                              '${item['timestamp'].hour}:${item['timestamp'].minute.toString().padLeft(2, '0')}',
                              style: TextStyle(color: Colors.grey.shade600),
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