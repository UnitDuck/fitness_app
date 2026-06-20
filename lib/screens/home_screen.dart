import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/services.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _daysSinceLastWorkout = 0;
  double _currentBodyweight = 0.0;
  double _userHeight = 0.0; // Added to hold user height for BMI calculation
  
  bool _isEditingWeight = false;
  final _weightInputController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _calculateDaysSinceLastWorkout();
    _loadBodyweightAndHeight();
  }

  // 1. CALCULATE DAYS ELAPSED: Reads the shared workout log to find the latest timestamp
  Future<void> _calculateDaysSinceLastWorkout() async {
    final prefs = await SharedPreferences.getInstance();
    final String? encryptedJsonString = prefs.getString('saved_workout_sets');

    if (encryptedJsonString != null) {
      final List<dynamic> decodedList = jsonDecode(encryptedJsonString);
      if (decodedList.isNotEmpty) {
        DateTime latestDate = DateTime.parse(decodedList.first['timestamp']);
        for (var item in decodedList) {
          final itemDate = DateTime.parse(item['timestamp']);
          if (itemDate.isAfter(latestDate)) {
            latestDate = itemDate;
          }
        }

        final now = DateTime.now();
        final difference = now.difference(latestDate).inDays;
        
        setState(() {
          _daysSinceLastWorkout = difference < 0 ? 0 : difference;
        });
        return;
      }
    }
    
    setState(() {
      _daysSinceLastWorkout = 0;
    });
  }

  // 2. LOAD DATA: Pulls user weight and height from disk
  Future<void> _loadBodyweightAndHeight() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _currentBodyweight = prefs.getDouble('user_bodyweight') ?? 0.0;
      _userHeight = prefs.getDouble('user_height') ?? 0.0; // Key should match ProfileScreen
      _weightInputController.text = _currentBodyweight == 0.0 ? '' : _currentBodyweight.toString();
    });
  }

  // 3. SAVE BODYWEIGHT: Writes updated weight to disk & updates state
  Future<void> _saveBodyweight(double newWeight) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('user_bodyweight', newWeight);
    setState(() {
      _currentBodyweight = newWeight;
    });
  }

  // Helper Methods for BMI Logic
  double _calculateBMI() {
    if (_userHeight <= 0 || _currentBodyweight <= 0) return 0.0;
    // Formula: weight (kg) / height (m)^2
    double heightInMeters = _userHeight / 100;
    return _currentBodyweight / (heightInMeters * heightInMeters);
  }

  Color _getBMIColor(double bmi) {
    if (bmi <= 0) return Colors.white70;
    if (bmi < 18.5) return const Color(0xff5bc0de); // Low / Underweight (Blue)
    if (bmi < 25.0) return const Color(0xff5cb85c); // Normal (Green)
    if (bmi < 30.0) return const Color(0xfff0ad4e); // High / Overweight (Orange)
    return const Color(0xffd9534f); // Obese (Red)
  }

  String _getBMILabel(double bmi) {
    if (bmi <= 0) return 'No Data';
    if (bmi < 18.5) return 'Low';
    if (bmi < 25.0) return 'Normal';
    if (bmi < 30.0) return 'High';
    return 'Obese';
  }

  // Maps BMI range (15.0 to 35.0) down to Alignment x coordinates (-1.0 to 1.0)
  double _getSliderAlignmentX(double bmi) {
    if (bmi <= 15.0) return -1.0;
    if (bmi >= 35.0) return 1.0;
    // Map linear ratio between [15, 35] to [-1, 1]
    return ((bmi - 15.0) / (35.0 - 15.0) * 2.0) - 1.0;
  }

  @override
  void dispose() {
    _weightInputController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double bmiValue = _calculateBMI();
    final Color bmiColor = _getBMIColor(bmiValue);
    final String bmiLabel = _getBMILabel(bmiValue);
    final double sliderAlignmentX = _getSliderAlignmentX(bmiValue);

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
            // ROW CONTAINER FOR THE TOP TWO CARDS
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

                // RIGHT CARD: Dynamic weight editing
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
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: _isEditingWeight
                                  ? SizedBox(
                                      height: 48,
                                      child: TextFormField(
                                        controller: _weightInputController,
                                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                        style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold),
                                        autofocus: true,
                                        inputFormatters: [
                                          FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                                          LengthLimitingTextInputFormatter(3),
                                        ],
                                        decoration: const InputDecoration(
                                          isDense: true,
                                          contentPadding: EdgeInsets.symmetric(vertical: 2),
                                          suffixText: 'kg',
                                          suffixStyle: TextStyle(color: Colors.white70, fontSize: 16),
                                          enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.white38)),
                                          focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Color(0xff94a3b7))),
                                        ),
                                      ),
                                    )
                                  : FittedBox(
                                      fit: BoxFit.scaleDown,
                                      alignment: Alignment.centerLeft,
                                      child: RichText(
                                        text: TextSpan(
                                          children: [
                                            TextSpan(
                                              text: '${_currentBodyweight % 1 == 0 ? _currentBodyweight.toInt() : _currentBodyweight} ',
                                              style: const TextStyle(
                                                color: Colors.white, 
                                                fontSize: 42, 
                                                fontWeight: FontWeight.bold
                                              ),
                                            ),
                                            const TextSpan(
                                              text: 'kg',
                                              style: TextStyle(
                                                color: Colors.white70, 
                                                fontSize: 18, 
                                                fontWeight: FontWeight.w500
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                            ),
                            IconButton(
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                              iconSize: 20,
                              icon: Icon(
                                _isEditingWeight ? Icons.done : Icons.tune,
                                color: _isEditingWeight ? const Color(0xff94a3b7) : Colors.white70,
                              ),
                              onPressed: () {
                                setState(() {
                                  if (_isEditingWeight) {
                                    double parsedWeight = double.tryParse(_weightInputController.text) ?? 0.0;
                                    if (parsedWeight >= 10.0 && parsedWeight <= 999.0) {
                                      _saveBodyweight(parsedWeight);
                                      _isEditingWeight = false;
                                    } else {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                          content: Text('Please enter a valid weight (2-3 digits)'),
                                          duration: Duration(seconds: 2),
                                          backgroundColor: Color(0xff353e4a),
                                        ),
                                      );
                                    }
                                  } else {
                                    _isEditingWeight = true;
                                  }
                                });
                              },
                            ),
                          ],
                        ),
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
            
            const SizedBox(height: 16), // Sized vertical spacing separator

            // NEW FULL-WIDTH BMI METRIC VIEW CARD BLOCK
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xff353e4a),
                borderRadius: BorderRadius.circular(20),
              ),
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title Header Line Row containing calculation value data
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Body Mass Index (BMI)',
                        style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        bmiValue <= 0 ? '--' : bmiValue.toStringAsFixed(1),
                        style: TextStyle(color: bmiColor, fontSize: 24, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 18),

                  // The Visual Gauge Track Slider Canvas Container Component
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        height: 12,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(6),
                          gradient: const LinearGradient(
                            colors: [
                              Color(0xff5bc0de), // Blue
                              Color(0xff5cb85c), // Green
                              Color(0xfff0ad4e), // Orange
                              Color(0xffd9534f), // Red
                            ],
                          ),
                        ),
                      ),
                      
                      if (bmiValue > 0)
                        AnimatedAlign(
                          duration: const Duration(milliseconds: 400),
                          curve: Curves.easeOutBack,
                          alignment: Alignment(sliderAlignmentX, 0.0),
                          child: Container(
                            height: 22,
                            width: 22,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white,
                              boxShadow: [
                                BoxShadow(color: Colors.black45, blurRadius: 4, offset: Offset(0, 2)),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  // Scale Label Row Descriptions text alignment distribution pass
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Low', style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w500)),
                      Text('Normal', style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w500)),
                      Text('High', style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w500)),
                      Text('Obese', style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w500)),
                    ],
                  ),

                  // NEW VERBAGE ADDED HERE AT THE BOTTOM
                  const SizedBox(height: 14), // Muted vertical separation gap
                  const Text(
                    'May be inaccurate if you have high muscle mass.',
                    style: TextStyle(
                      color: Colors.white30, // Highly muted grey color to keep it subtle
                      fontSize: 11, 
                      fontStyle: FontStyle.italic,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}