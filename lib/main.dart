import 'package:flutter/material.dart';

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
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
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
      appBar: AppBar(
        title: const Text('My Gym Tracker', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.teal.shade700,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // 1. INPUT SECTION CARD
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  children: [
                    TextFormField(
                      controller: _exerciseController,
                      decoration: const InputDecoration(labelText: 'Exercise (e.g., Bench Press)'),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _weightController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(labelText: 'Weight (kg)'),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: TextFormField(
                            controller: _repsController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(labelText: 'Reps'),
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
                        backgroundColor: Colors.teal,
                        foregroundColor: Colors.white,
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
              children: [
                Icon(Icons.history, color: Colors.teal),
                SizedBox(width: 8),
                Text('Today\'s Session History', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ],
            ),
            const Divider(),

            // 3. LOGGED SETS SCROLLING LIST
            Expanded(
              child: _loggedSets.isEmpty
                  ? const Center(child: Text('No sets logged yet. Get to work! 🏋️‍♂️'))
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