import 'package:fitness_app/utils/stats_engine.dart';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart'; // REQUIRED for CupertinoPicker wheel selectors
import 'package:shared_preferences/shared_preferences.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final nameController = TextEditingController();

  // Core values loaded and stored on disk natively
  String _savedName = '';
  int _selectedAge = 25;       // Default starting fallback values
  int _selectedHeight = 175;   // Default starting fallback values
  int _selectedWeight = 70; // Default starting fallback values

  String goal = 'Build muscle';

  // --- DATA FORMULA METRICS COMPUTATION LAYER ---
  double get bmi {
    if (_selectedWeight <= 0 || _selectedHeight <= 0) return 0;
    final heightM = _selectedHeight / 100;
    return _selectedWeight / (heightM * heightM);
  }

  String get bmiStatus {
    if (bmi == 0) return 'Enter metrics';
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
    if (_selectedHeight <= 0) return 0;
    final heightM = _selectedHeight / 100;
    return 18.5 * heightM * heightM;
  }

  double get idealMaxWeight {
    if (_selectedHeight <= 0) return 0;
    final heightM = _selectedHeight / 100;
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
      
      // Load raw native formats directly from disk storage
      _selectedAge = prefs.getInt('user_age') ?? 25;
      _selectedHeight = prefs.getInt('user_height') ?? 175;
      _selectedWeight = prefs.getInt('user_bodyweight') ?? 70;
      
      goal = prefs.getString('user_goal') ?? 'Build muscle';
    });
  }

  void _showSaveFeedback(String fieldName) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$fieldName auto-saved'),
        duration: const Duration(milliseconds: 800),
        backgroundColor: const Color(0xff2b333d),
      ),
    );
  }

  // --- ATOMIC AUTO-SAVE STORAGE WRITERS ---

  Future<void> _saveName() async {
    final cleanName = nameController.text.trim();
    if (cleanName.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_name', cleanName);
    setState(() { _savedName = cleanName; });
    _showSaveFeedback('Name');
    FocusScope.of(context).unfocus();
  }

  Future<void> _saveAge(int age) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('user_age', age);
    setState(() { _selectedAge = age; });
  }

  Future<void> _saveHeight(int heightCm) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('user_height', heightCm);
    setState(() { _selectedHeight = heightCm; });
  }

  Future<void> _saveWeight(int weightKg) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('user_bodyweight', weightKg);

    await StatsEngine.logBodyweightHistory(weightKg);

    setState(() { _selectedWeight = weightKg; });
  }

  Future<void> _saveGoal(String newGoal) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_goal', newGoal);
    setState(() { goal = newGoal; });
    _showSaveFeedback('Fitness Goal');
  }

  // --- SHOW MODAL iOS PICKER SHEET WRAPPER ---
  void _showWheelPicker({
    required String title,
    required int initialIndex,
    required List<Widget> children,
    required ValueChanged<int> onSelectedItemChanged,
    required VoidCallback onDismiss,
  }) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xff2b333d), // Matches card slate canvas
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (BuildContext context) {
        return SizedBox(
          height: 300,
          child: Column(
            children: [
              // Header control tray strip bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(title, style: const TextStyle(color: Colors.white70, fontSize: 16, fontWeight: FontWeight.bold)),
                    GestureDetector(
                      onTap: () {
                        onDismiss();
                        Navigator.pop(context);
                      },
                      child: const Text('Done', style: TextStyle(color: Color(0xff94a3b7), fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ),
              const Divider(color: Colors.white12, height: 1),
              // The Apple Scroll Wheel Engine Selector
              Expanded(
                child: CupertinoPicker(
                  scrollController: FixedExtentScrollController(initialItem: initialIndex),
                  itemExtent: 40, // Height spacing of individual row lines
                  onSelectedItemChanged: onSelectedItemChanged,
                  magnification: 1.22,
                  squeeze: 1.2,
                  useMagnifier: true,
                  children: children,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // Helper template row item leading to the scroll wheel popup trigger sheet
  Widget metricTile(String displayValue, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14.0, horizontal: 4.0),
        child: Row(
          // Aligns all contents cleanly to the left edge of the card
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Text(
              displayValue, 
              style: const TextStyle(
                color: Colors.white, 
                fontSize: 18, // Slightly larger to act as the primary row title
                fontWeight: FontWeight.bold
              ),
            ),
            const SizedBox(width: 8),
            const Icon(
              Icons.arrow_forward_ios_rounded, 
              color: Colors.white30, 
              size: 14
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff1a1e24),
      appBar: AppBar(
        title: const Text('Profile', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 26)),
        centerTitle: true,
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

                  // 1. Text Field remains only for Name
                  TextField(
                    controller: nameController,
                    style: const TextStyle(color: Colors.white),
                    
                    // ADD THIS LINE TO FORCE A REBUILD ON EVERY KEYSTROKE
                    onChanged: (_) => setState(() {}), 

                    decoration: InputDecoration(
                      labelText: 'Name',
                      labelStyle: const TextStyle(color: Colors.white70),
                      enabledBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Colors.white38)),
                      focusedBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Color(0xff94a3b7))),
                      suffixIcon: nameController.text != _savedName
                          ? IconButton(
                              icon: const Icon(Icons.done, color: Color(0xff94a3b7), size: 20),
                              onPressed: _saveName,
                            )
                          : null,
                    ),
                  ),
                  
                  const SizedBox(height: 10),

                  // 2. AGE METRIC PICKER ROW
                  metricTile('$_selectedAge y.o. ', () {
                    _showWheelPicker(
                      title: 'Select Age',
                      initialIndex: _selectedAge - 1,
                      children: List.generate(120, (i) => Center(child: Text('${i + 1}', style: const TextStyle(color: Colors.white, fontSize: 20)))),
                      onSelectedItemChanged: (index) => _saveAge(index + 1),
                      onDismiss: () => _showSaveFeedback('Age'),
                    );
                  }),
                  const Divider(color: Colors.white12, height: 1),

                  // 3. HEIGHT METRIC PICKER ROW
                  metricTile('$_selectedHeight cm', () {
                    _showWheelPicker(
                      title: 'Select Height',
                      initialIndex: _selectedHeight - 100,
                      children: List.generate(151, (i) => Center(child: Text('${i + 100} cm', style: const TextStyle(color: Colors.white, fontSize: 20)))),
                      onSelectedItemChanged: (index) => _saveHeight(index + 100),
                      onDismiss: () => _showSaveFeedback('Height'),
                    );
                  }),
                  const Divider(color: Colors.white12, height: 1),

                  // 4. WEIGHT METRIC PICKER ROW
                  metricTile('$_selectedWeight kg', () { // FIXED: Removed float conversion string method
                    _showWheelPicker(
                      title: 'Select Weight',
                      initialIndex: (_selectedWeight - 30).clamp(0, 170), // FIXED: Pure integer indexing match
                      children: List.generate(221, (i) { // 30 to 250kg range
                        int w = 30 + i;
                        return Center(
                          child: Text(
                            '$w kg', // FIXED: Simplified to clean integer print
                            style: const TextStyle(color: Colors.white, fontSize: 20),
                          ),
                        );
                      }),
                      onSelectedItemChanged: (index) => _saveWeight(30 + index),
                      onDismiss: () => _showSaveFeedback('Weight'),
                    );
                  }),

                  const SizedBox(height: 18),

                  DropdownButtonFormField<String>(
                    initialValue: goal,
                    dropdownColor: const Color(0xff353e4a),
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      labelText: 'Fitness Goal',
                      labelStyle: TextStyle(color: Colors.white70),
                      enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.white38)),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'Build muscle', child: Text('Build muscle')),
                      DropdownMenuItem(value: 'Lose weight', child: Text('Lose weight')),
                      DropdownMenuItem(value: 'Stay healthy', child: Text('Stay healthy')),
                    ],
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