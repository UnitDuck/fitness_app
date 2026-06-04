import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
      backgroundColor: const Color(0xff1a1e24),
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
            Row(
              children: [
                // LEFT CARD: Days since last workout
                Expanded(
                  child: Container(
                    height: 120,
                    decoration: BoxDecoration(
                      color: const Color(0xff353e4a), 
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
                              TextSpan(
                                text: '$_daysSinceLastWorkout ',
                                style: const TextStyle(
                                  color: Colors.white, 
                                  fontSize: 48, 
                                  fontWeight: FontWeight.bold
                                ),
                              ),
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
                
                const SizedBox(width: 16),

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
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Padding(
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
                                            TextSpan(
                                              text: '$_currentBodyweight ',
                                              style: const TextStyle(
                                                color: Colors.white, 
                                                fontSize: 48, 
                                                fontWeight: FontWeight.bold
                                              ),
                                            ),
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
                                    double parsedWeight = double.tryParse(_weightInputController.text) ?? 0.0;
                                    _saveBodyweight(parsedWeight);
                                    _isEditingWeight = false;
                                  } else {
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