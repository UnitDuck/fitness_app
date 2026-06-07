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

  Widget inputField(String label, TextEditingController controller,
      {TextInputType keyboardType = TextInputType.text}) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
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
                  inputField('Age', ageController,
                      keyboardType: TextInputType.number),
                  inputField('Height (cm)', heightController,
                      keyboardType: TextInputType.number),
                  inputField('Weight (kg)', weightController,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true)),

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