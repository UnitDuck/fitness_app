import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart'; // REQUIRED for CupertinoPicker wheel selectors
import 'package:shared_preferences/shared_preferences.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _daysSinceLastWorkout = 0;
  int _currentBodyweight = 70;
  int _userHeight = 175; 

  @override
  void initState() {
    super.initState();
    _calculateDaysSinceLastWorkout();
    _loadBodyweightAndHeight();
  }

  // 1. CALCULATE DAYS ELAPSED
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

  // 2. LOAD DATA
  Future<void> _loadBodyweightAndHeight() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _currentBodyweight = prefs.getInt('user_bodyweight') ?? 0; // Fallback to safe starting default
      _userHeight = prefs.getInt('user_height') ?? 0;
    });
  }

  // 3. SAVE BODYWEIGHT: Writes updated weight to disk & updates state natively
  Future<void> _saveBodyweight(int newWeight) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('user_bodyweight', newWeight);
    setState(() {
      _currentBodyweight = newWeight;
    });
  }

  void _showSaveFeedback() {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Weight auto-saved'),
        duration: Duration(milliseconds: 800),
        backgroundColor: Color(0xff2b333d),
      ),
    );
  }

  // --- SHOW MODAL iOS PICKER SHEET WRAPPER ---
  void _showWeightWheelPicker() {
    // Standard starting range index evaluation matching profile formulas
    int initialIndex = (_currentBodyweight.toInt() - 30).clamp(0, 170);

    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xff2b333d), // Slate background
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
                    const Text(
                      'Select Weight', 
                      style: TextStyle(color: Colors.white70, fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    GestureDetector(
                      onTap: () {
                        _showSaveFeedback();
                        Navigator.pop(context);
                      },
                      child: const Text(
                        'Done', 
                        style: TextStyle(color: Color(0xff94a3b7), fontSize: 16, fontWeight: FontWeight.bold),
                      ),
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
                    int calculatedWeight = 30 + index;
                    _saveBodyweight(calculatedWeight);
                  },
                  children: List.generate(221, (i) {
                    int w = 30 + i;
                    return Center(
                      child: Text(
                        '$w kg', 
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

  // Helper Methods for BMI Logic
  double _calculateBMI() {
    if (_userHeight <= 0 || _currentBodyweight <= 0) return 0.0;
    double heightInMeters = _userHeight / 100;
    return _currentBodyweight / (heightInMeters * heightInMeters);
  }

  Color _getBMIColor(double bmi) {
    if (bmi <= 0) return Colors.white70;
    if (bmi < 18.5) return const Color(0xff5bc0de); 
    if (bmi < 25.0) return const Color(0xff5cb85c); 
    if (bmi < 30.0) return const Color(0xfff0ad4e); 
    return const Color(0xffd9534f); 
  }

  String _getBMILabel(double bmi) {
    if (bmi <= 0) return 'No Data';
    if (bmi < 18.5) return 'Low';
    if (bmi < 25.0) return 'Normal';
    if (bmi < 30.0) return 'High';
    return 'Obese';
  }

  double _getSliderAlignmentX(double bmi) {
    if (bmi <= 15.0) return -1.0;
    if (bmi >= 35.0) return 1.0;
    return ((bmi - 15.0) / (35.0 - 15.0) * 2.0) - 1.0;
  }

  @override
  Widget build(BuildContext context) {
    final double bmiValue = _calculateBMI();
    final Color bmiColor = _getBMIColor(bmiValue);
    final double sliderAlignmentX = _getSliderAlignmentX(bmiValue);

    return Scaffold(
      backgroundColor: const Color(0xff1a1e24),
      appBar: AppBar(
        title: const Text(
          'Dashboard', 
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 26),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xff1a1e24),
        foregroundColor: const Color(0xffffffff),
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // FIXED: Wrapped inside a SizedBox to give the stretched Row an explicit layout boundary
            SizedBox(
              height: 120, // Forces both cards to be exactly 120px tall symmetrically
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch, 
                children: [
                  // LEFT CARD: Days since last workout
                  Expanded(
                    child: Container(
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
                                  style: const TextStyle(color: Colors.white, fontSize: 48, fontWeight: FontWeight.bold),
                                ),
                                const TextSpan(
                                  text: 'days',
                                  style: TextStyle(color: Colors.white70, fontSize: 20, fontWeight: FontWeight.w500),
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

                  // RIGHT CARD: Cleaned Tappable Cupertino Wheel Trigger Frame (Now 100% Stable)
                  Expanded(
                    child: Material(
                      color: const Color(0xff353e4a),
                      borderRadius: BorderRadius.circular(20),
                      child: InkWell(
                        onTap: _showWeightWheelPicker, 
                        borderRadius: BorderRadius.circular(20),
                        child: Stack(
                          children: [
                            const Positioned(
                              top: 16,
                              right: 16,
                              child: Icon(
                                Icons.tune, 
                                color: Colors.white30,
                                size: 18,
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.spaceBetween, 
                                children: [
                                  // Clean text layout frame with an absolute locked font size
                                  RichText(
                                    text: TextSpan(
                                      children: [
                                        TextSpan(
                                          // FIXED: Displays purely as a clean integer with no trailing dot decimals
                                          text: '${_currentBodyweight.toInt()} ',
                                          style: const TextStyle(
                                            color: Colors.white, 
                                            fontSize: 42, // Guaranteed to stay exactly this size
                                            fontWeight: FontWeight.bold
                                          ),
                                        ),
                                        const TextSpan(
                                          text: 'kg',
                                          style: TextStyle(color: Colors.white70, fontSize: 18, fontWeight: FontWeight.w500),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Text(
                                    'Current Weight',
                                    style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w500),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 16), 

            // BMI GAUGE SECTION CARD BLOCK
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

                  Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        height: 12,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(6),
                          gradient: const LinearGradient(
                            colors: [
                              Color(0xff5bc0de), 
                              Color(0xff5cb85c), 
                              Color(0xfff0ad4e), 
                              Color(0xffd9534f), 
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

                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Low', style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w500)),
                      Text('Normal', style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w500)),
                      Text('High', style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w500)),
                      Text('Obese', style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w500)),
                    ],
                  ),

                  const SizedBox(height: 14), 
                  const Text(
                    'May be inaccurate if you have high muscle mass.',
                    style: TextStyle(
                      color: Colors.white30, 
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