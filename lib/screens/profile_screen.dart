import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final nameController = TextEditingController();
  final ageController = TextEditingController();
  final heightController = TextEditingController();
  final weightController = TextEditingController();

  String goal = 'Build muscle';

  double get bmi {
    final weight = double.tryParse(weightController.text) ?? 0;
    final heightCm = double.tryParse(heightController.text) ?? 0;

    if (weight <= 0 || heightCm <= 0) return 0;

    final heightM = heightCm / 100;
    return weight / (heightM * heightM);
  }

  String get bmiStatus {
    if (bmi == 0) return 'Enter height and weight';
    if (bmi < 18.5) return 'Underweight';
    if (bmi < 25) return 'Normal';
    if (bmi < 30) return 'Overweight';
    return 'Obese';
  }

  Color get bmiColor {
    if (bmi == 0) return Colors.white70;
    if (bmi < 18.5) return Colors.blue;
    if (bmi < 25) return Colors.green;
    if (bmi < 30) return Colors.orange;
    return Colors.red;
  }

  double get idealMinWeight {
    final heightCm = double.tryParse(heightController.text) ?? 0;
    if (heightCm <= 0) return 0;

    final heightM = heightCm / 100;
    return 18.5 * heightM * heightM;
  }

  double get idealMaxWeight {
    final heightCm = double.tryParse(heightController.text) ?? 0;
    if (heightCm <= 0) return 0;

    final heightM = heightCm / 100;
    return 24.9 * heightM * heightM;
  }

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  Future<void> loadProfile() async {
    final prefs = await SharedPreferences.getInstance();

    setState(() {
      nameController.text = prefs.getString('user_name') ?? '';
      ageController.text = prefs.getString('user_age') ?? '';
      heightController.text = prefs.getString('user_height') ?? '';
      weightController.text =
          (prefs.getDouble('user_bodyweight') ?? 0.0) == 0.0
              ? ''
              : (prefs.getDouble('user_bodyweight') ?? 0.0).toString();

      goal = prefs.getString('user_goal') ?? 'Build muscle';
    });
  }

  Future<void> saveProfile() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString('user_name', nameController.text);
    await prefs.setString('user_age', ageController.text);
    await prefs.setString('user_height', heightController.text);
    await prefs.setDouble(
      'user_bodyweight',
      double.tryParse(weightController.text) ?? 0.0,
    );
    await prefs.setString('user_goal', goal);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile saved')),
    );
  }

  Widget inputField(
    String label,
    TextEditingController controller, {
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      onChanged: (_) => setState(() {}),
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white70),
        enabledBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: Colors.white38),
        ),
        focusedBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: Color(0xff94a3b7)),
        ),
      ),
    );
  }

  Widget bmiCard() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 22),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xff2b333d),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Body Metrics',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 16),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                bmi == 0 ? '--' : bmi.toStringAsFixed(1),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 38,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: bmiColor.withOpacity(0.18),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  bmiStatus,
                  style: TextStyle(
                    color: bmiColor,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 6),

          const Text(
            'BMI',
            style: TextStyle(
              color: Colors.white60,
              fontSize: 15,
            ),
          ),

          const SizedBox(height: 22),

          LayoutBuilder(
            builder: (context, constraints) {
              final safeBmi = bmi == 0 ? 10.0 : bmi.clamp(10.0, 40.0);
              final indicatorPosition =
                  ((safeBmi - 10.0) / 30.0) * constraints.maxWidth;

              return Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    height: 14,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      gradient: const LinearGradient(
                        colors: [
                          Colors.blue,
                          Colors.green,
                          Colors.orange,
                          Colors.red,
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    left: indicatorPosition - 9,
                    top: -4,
                    child: Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: const Color(0xff1a1e24),
                          width: 3,
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),

          const SizedBox(height: 10),

          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Low', style: TextStyle(color: Colors.white54, fontSize: 12)),
              Text('Normal',
                  style: TextStyle(color: Colors.white54, fontSize: 12)),
              Text('High',
                  style: TextStyle(color: Colors.white54, fontSize: 12)),
              Text('Obese',
                  style: TextStyle(color: Colors.white54, fontSize: 12)),
            ],
          ),

          const SizedBox(height: 22),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xff353e4a),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Ideal Weight Range',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  idealMinWeight == 0
                      ? '-- kg'
                      : '${idealMinWeight.toStringAsFixed(0)} - ${idealMaxWeight.toStringAsFixed(0)} kg',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff1a1e24),
      appBar: AppBar(
        title: const Text(
          'Profile',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 26),
        ),
        backgroundColor: const Color(0xff1a1e24),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xff353e4a),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                children: [
                  const CircleAvatar(
                    radius: 45,
                    backgroundColor: Color(0xff94a3b7),
                    child: Icon(Icons.person, size: 55, color: Colors.black),
                  ),

                  const SizedBox(height: 16),

                  inputField('Name', nameController),
                  inputField(
                    'Age',
                    ageController,
                    keyboardType: TextInputType.number,
                  ),
                  inputField(
                    'Height (cm)',
                    heightController,
                    keyboardType: TextInputType.number,
                  ),
                  inputField(
                    'Weight (kg)',
                    weightController,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                  ),

                  bmiCard(),

                  const SizedBox(height: 18),

                  DropdownButtonFormField<String>(
                    value: goal,
                    dropdownColor: const Color(0xff353e4a),
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      labelText: 'Fitness Goal',
                      labelStyle: TextStyle(color: Colors.white70),
                      enabledBorder: UnderlineInputBorder(
                        borderSide: BorderSide(color: Colors.white38),
                      ),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'Build muscle',
                        child: Text('Build muscle'),
                      ),
                      DropdownMenuItem(
                        value: 'Lose weight',
                        child: Text('Lose weight'),
                      ),
                      DropdownMenuItem(
                        value: 'Stay healthy',
                        child: Text('Stay healthy'),
                      ),
                    ],
                    onChanged: (value) {
                      setState(() {
                        goal = value!;
                      });
                    },
                  ),

                  const SizedBox(height: 26),

                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton.icon(
                      onPressed: saveProfile,
                      icon: const Icon(Icons.save),
                      label: const Text(
                        'Save Profile',
                        style: TextStyle(fontSize: 16),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xff94a3b7),
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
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