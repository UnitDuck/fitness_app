import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/services.dart';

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

  String _savedName = '';
  int _savedAge = 0;
  double _savedHeight = 0.0;
  double _savedWeight = 0.0;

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
        _savedName = prefs.getString('user_name') ?? '';
        nameController.text = _savedName;
        
        _savedAge = prefs.getInt('user_age') ?? 0;
        ageController.text = _savedAge == 0 ? '' : _savedAge.toString();
        
        _savedHeight = prefs.getDouble('user_height') ?? 0.0;
        if (_savedHeight == 0.0) {
          heightController.text = '';
        } else {
          heightController.text = _savedHeight % 1 == 0 
              ? _savedHeight.toInt().toString() 
              : _savedHeight.toString();
        }
        
        _savedWeight = prefs.getDouble('user_bodyweight') ?? 0.0;
        weightController.text = _savedWeight == 0.0 ? '' : _savedWeight.toString();

        goal = prefs.getString('user_goal') ?? 'Build muscle';
      });
    }

  // --- DEDICATED INLINE AUTO-SAVE INDEPENDENT OPERATIONS ---

  void _showSaveFeedback(String fieldName) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$fieldName updated successfully'),
        duration: const Duration(seconds: 1),
        backgroundColor: const Color(0xff2b333d),
      ),
    );
  }

  Future<void> _saveName() async {
      final cleanName = nameController.text.trim();
      if (cleanName.isEmpty) return; // Prevent saving an empty name

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_name', cleanName);
      setState(() {
        _savedName = cleanName;
      });
      _showSaveFeedback('Name');
      FocusScope.of(context).unfocus();
    }

  Future<void> _saveAge() async {
    final int? parsedAge = int.tryParse(ageController.text);
    // 1-3 digits means age must be between 1 and 999
    if (parsedAge != null && parsedAge >= 1 && parsedAge <= 999) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('user_age', parsedAge);
      setState(() {
        _savedAge = parsedAge;
      });
      _showSaveFeedback('Age');
    } else {
      _showErrorFeedback('Please enter a valid age (1-3 digits)');
    }
    FocusScope.of(context).unfocus();
  }

  Future<void> _saveHeight() async {
    final double? parsedHeight = double.tryParse(heightController.text);
    // Strictly 3 digits means height must be between 100 cm and 999 cm
    if (parsedHeight != null && parsedHeight >= 100.0 && parsedHeight <= 999.0) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble('user_height', parsedHeight);
      setState(() {
        _savedHeight = parsedHeight;
      });
      _showSaveFeedback('Height');
    } else {
      _showErrorFeedback('Please enter a valid height (3 digits)');
    }
    FocusScope.of(context).unfocus();
  }

  Future<void> _saveWeight() async {
    final double? parsedWeight = double.tryParse(weightController.text);
    // 2-3 digits before decimal means weight must be between 10.0 kg and 999.9 kg
    if (parsedWeight != null && parsedWeight >= 10.0 && parsedWeight <= 999.9) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble('user_bodyweight', parsedWeight);
      setState(() {
        _savedWeight = parsedWeight;
      });
      _showSaveFeedback('Weight');
    } else {
      _showErrorFeedback('Please enter a valid weight (2-3 digits)');
    }
    FocusScope.of(context).unfocus();
  }

  // Helper helper to display errors in red matching your dashboard alert styles
  void _showErrorFeedback(String message) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: const Color(0xffc64e4e), // Matte alert red
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _saveGoal(String newGoal) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_goal', newGoal);
    setState(() {
      goal = newGoal;
    });
    _showSaveFeedback('Fitness Goal');
  }

  // Re-designed input field builder to mount interactive click check marks
  Widget inputField(
      String label,
      TextEditingController controller,
      VoidCallback onSavePressed,
      bool showCheckmark, {
      TextInputType keyboardType = TextInputType.text,
      List<TextInputFormatter>? inputFormatters, // Add this optional argument
    }) {
      return TextField(
        controller: controller,
        keyboardType: keyboardType,
        inputFormatters: inputFormatters, // Pass it down to the engine here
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
          suffixIcon: showCheckmark
              ? IconButton(
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  icon: const Icon(Icons.done),
                  color: const Color(0xff94a3b7),
                  iconSize: 20,
                  onPressed: onSavePressed,
                )
              : null,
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

                  // MAPPED EACH INPUT DIRECTLY TO ITS OWN ATOMIC AUTO-SAVE ACTION BUTTON
                  // Inside your build method widget tree:
                  // 1. NAME FIELD: Limits length to 24 characters and allows only letters/spaces
                  inputField(
                    'Name', 
                    nameController, 
                    _saveName, 
                    nameController.text != _savedName,
                    inputFormatters: [
                      LengthLimitingTextInputFormatter(24),
                      FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z\s]')), // Letters and spaces only
                    ],
                  ),

                  // 2. AGE FIELD: Max 3 digits total
                  inputField(
                    'Age',
                    ageController,
                    _saveAge,
                    ageController.text != (_savedAge == 0 ? '' : _savedAge.toString()),
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(3),
                    ],
                  ),

                  // 3. HEIGHT FIELD: Max 3 digits total
                  inputField(
                    'Height (cm)',
                    heightController,
                    _saveHeight,
                    heightController.text != (_savedHeight == 0.0 ? '' : (_savedHeight % 1 == 0 ? _savedHeight.toInt().toString() : _savedHeight.toString())),
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(3),
                    ],
                  ),

                  // 4. WEIGHT FIELD: Allows 2 or 3 digits with an optional decimal
                  inputField(
                    'Weight (kg)',
                    weightController,
                    _saveWeight,
                    weightController.text != (_savedWeight == 0.0 ? '' : _savedWeight.toString()),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                      LengthLimitingTextInputFormatter(5), // Safely accommodates layout sizing like "100.25"
                    ],
                  ),

                  const SizedBox(height: 22),

                  DropdownButtonFormField<String>(
                    initialValue: goal,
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
                      DropdownMenuItem(value: 'Build muscle', child: Text('Build muscle')),
                      DropdownMenuItem(value: 'Lose weight', child: Text('Lose weight')),
                      DropdownMenuItem(value: 'Stay healthy', child: Text('Stay healthy')),
                    ],
                    // Fires instantly into disk write blocks without intermediate staging dependencies
                    onChanged: (value) => _saveGoal(value!),
                  ),
                  
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}