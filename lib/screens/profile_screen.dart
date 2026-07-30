import 'dart:io';

import 'package:fitness_app/utils/stats_engine.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ======================================================
// PROFILE SCREEN
// Stores and displays the user's profile information:
// name, age, height, weight, fitness goal and profile photo.
// ======================================================
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // ======================================================
  // CONTROLLERS
  // The name is entered manually using a text field.
  // ======================================================
  final TextEditingController nameController = TextEditingController();

  // ======================================================
  // PROFILE STATE
  // Default values are used until saved data is loaded.
  // ======================================================
  String _savedName = '';
  int _selectedAge = 25;
  int _selectedHeight = 175;
  int _selectedWeight = 70;
  String goal = 'Build muscle';

  // The permanent local path of the selected profile image.
  String? _profileImagePath;

  // Image picker used for the gallery and camera.
  final ImagePicker _imagePicker = ImagePicker();

  // ======================================================
  // SCREEN INITIALIZATION
  // Loads saved profile data when the screen is created.
  // ======================================================
  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  // ======================================================
  // CLEANUP
  // Releases the text controller when the screen is removed.
  // ======================================================
  @override
  void dispose() {
    nameController.dispose();
    super.dispose();
  }

  // ======================================================
  // VALUE CONVERSION
  // Supports old saved values stored as either int or double.
  // ======================================================
  int _readSavedInt(
    SharedPreferences prefs,
    String key,
    int fallback,
  ) {
    final Object? value = prefs.get(key);

    if (value is int) return value;
    if (value is double) return value.round();
    if (value is String) return int.tryParse(value) ?? fallback;

    return fallback;
  }

  // ======================================================
  // LOAD PROFILE DATA
  // Reads all saved values from SharedPreferences.
  // ======================================================
  Future<void> loadProfile() async {
    final SharedPreferences prefs =
        await SharedPreferences.getInstance();

    final String savedName = prefs.getString('user_name') ?? '';
    final int savedAge = _readSavedInt(prefs, 'user_age', 25);
    final int savedHeight = _readSavedInt(prefs, 'user_height', 175);
    final int savedWeight = _readSavedInt(prefs, 'user_bodyweight', 70);
    final String savedGoal =
        prefs.getString('user_goal') ?? 'Build muscle';
    final String? savedImagePath =
        prefs.getString('user_profile_image_path');

    if (!mounted) return;

    setState(() {
      _savedName = savedName;
      nameController.text = savedName;
      _selectedAge = savedAge;
      _selectedHeight = savedHeight;
      _selectedWeight = savedWeight;
      goal = savedGoal;
      _profileImagePath = savedImagePath;
    });
  }

  // ======================================================
  // SAVE FEEDBACK
  // Displays a short confirmation after a value is saved.
  // ======================================================
  void _showSaveFeedback(String fieldName) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$fieldName auto-saved'),
        duration: const Duration(milliseconds: 800),
        backgroundColor: const Color(0xff2b333d),
      ),
    );
  }

  // ======================================================
  // SAVE NAME
  // Saves the name after the user presses the check icon.
  // ======================================================
  Future<void> _saveName() async {
    final String cleanName = nameController.text.trim();

    if (cleanName.isEmpty) return;

    final SharedPreferences prefs =
        await SharedPreferences.getInstance();

    await prefs.setString('user_name', cleanName);

    if (!mounted) return;

    setState(() {
      _savedName = cleanName;
    });

    _showSaveFeedback('Name');
    FocusScope.of(context).unfocus();
  }

  // ======================================================
  // SAVE AGE
  // Saves the selected age.
  // ======================================================
  Future<void> _saveAge(int age) async {
    final SharedPreferences prefs =
        await SharedPreferences.getInstance();

    await prefs.setInt('user_age', age);

    if (!mounted) return;

    setState(() {
      _selectedAge = age;
    });
  }

  // ======================================================
  // SAVE HEIGHT
  // Saves the selected height in centimeters.
  // ======================================================
  Future<void> _saveHeight(int heightCm) async {
    final SharedPreferences prefs =
        await SharedPreferences.getInstance();

    await prefs.setInt('user_height', heightCm);

    if (!mounted) return;

    setState(() {
      _selectedHeight = heightCm;
    });
  }

  // ======================================================
  // SAVE WEIGHT
  // Saves the selected weight and updates weight history.
  // ======================================================
  Future<void> _saveWeight(int weightKg) async {
    final SharedPreferences prefs =
        await SharedPreferences.getInstance();

    await prefs.setInt('user_bodyweight', weightKg);
    await StatsEngine.logBodyweightHistory(weightKg);

    if (!mounted) return;

    setState(() {
      _selectedWeight = weightKg;
    });
  }

  // ======================================================
  // SAVE FITNESS GOAL
  // Saves the selected fitness goal.
  // ======================================================
  Future<void> _saveGoal(String newGoal) async {
    final SharedPreferences prefs =
        await SharedPreferences.getInstance();

    await prefs.setString('user_goal', newGoal);

    if (!mounted) return;

    setState(() {
      goal = newGoal;
    });

    _showSaveFeedback('Fitness Goal');
  }

  // ======================================================
  // PICK AND STORE PROFILE PHOTO
  // Copies the selected image into the app documents folder.
  // This prevents the image from disappearing after navigation.
  // ======================================================
  Future<void> _pickProfileImage(ImageSource source) async {
    final XFile? pickedImage = await _imagePicker.pickImage(
      source: source,
      imageQuality: 85,
      maxWidth: 1200,
    );

    if (pickedImage == null) return;

    final Directory appDirectory =
        await getApplicationDocumentsDirectory();

    final String extension =
        pickedImage.path.toLowerCase().endsWith('.png') ? 'png' : 'jpg';

    final String permanentPath =
        '${appDirectory.path}/profile_photo.$extension';

    // Remove an older profile image with another extension.
    final File oldJpg =
        File('${appDirectory.path}/profile_photo.jpg');
    final File oldPng =
        File('${appDirectory.path}/profile_photo.png');

    if (await oldJpg.exists() && oldJpg.path != permanentPath) {
      await oldJpg.delete();
    }

    if (await oldPng.exists() && oldPng.path != permanentPath) {
      await oldPng.delete();
    }

    final File targetFile = File(permanentPath);

    // Delete the target first so Flutter does not show a cached old image.
    if (await targetFile.exists()) {
      await targetFile.delete();
    }

    final File savedImage =
        await File(pickedImage.path).copy(permanentPath);

    final SharedPreferences prefs =
        await SharedPreferences.getInstance();

    await prefs.setString(
      'user_profile_image_path',
      savedImage.path,
    );

    if (!mounted) return;

    setState(() {
      _profileImagePath = savedImage.path;
    });

    // Clears the old cached image when replacing the photo.
    await FileImage(savedImage).evict();

    _showSaveFeedback('Profile photo');
  }

  // ======================================================
  // REMOVE PROFILE PHOTO
  // Deletes the saved image file and removes its saved path.
  // ======================================================
  Future<void> _removeProfileImage() async {
    final String? currentPath = _profileImagePath;

    if (currentPath != null && currentPath.isNotEmpty) {
      final File imageFile = File(currentPath);

      if (await imageFile.exists()) {
        await imageFile.delete();
      }
    }

    final SharedPreferences prefs =
        await SharedPreferences.getInstance();

    await prefs.remove('user_profile_image_path');

    if (!mounted) return;

    setState(() {
      _profileImagePath = null;
    });

    _showSaveFeedback('Profile photo removed');
  }

  // ======================================================
  // PROFILE PHOTO OPTIONS
  // Shows Gallery, Camera and Remove Photo actions.
  // ======================================================
  void _showPhotoOptions() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xff2b333d),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      builder: (BuildContext sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Profile Photo',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                ListTile(
                  leading: const Icon(
                    Icons.photo_library_rounded,
                    color: Colors.white,
                  ),
                  title: const Text(
                    'Choose from Gallery',
                    style: TextStyle(color: Colors.white),
                  ),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _pickProfileImage(ImageSource.gallery);
                  },
                ),
                ListTile(
                  leading: const Icon(
                    Icons.camera_alt_rounded,
                    color: Colors.white,
                  ),
                  title: const Text(
                    'Take Photo',
                    style: TextStyle(color: Colors.white),
                  ),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _pickProfileImage(ImageSource.camera);
                  },
                ),
                if (_profileImagePath != null)
                  ListTile(
                    leading: const Icon(
                      Icons.delete_outline_rounded,
                      color: Colors.redAccent,
                    ),
                    title: const Text(
                      'Remove Photo',
                      style: TextStyle(color: Colors.redAccent),
                    ),
                    onTap: () {
                      Navigator.pop(sheetContext);
                      _removeProfileImage();
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ======================================================
  // iOS WHEEL PICKER
  // Reusable bottom sheet for age, height and weight.
  // ======================================================
  void _showWheelPicker({
    required String title,
    required int initialIndex,
    required List<Widget> children,
    required ValueChanged<int> onSelectedItemChanged,
    required VoidCallback onDismiss,
  }) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xff2b333d),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      builder: (BuildContext sheetContext) {
        return SizedBox(
          height: 300,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Row(
                  mainAxisAlignment:
                      MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        onDismiss();
                        Navigator.pop(sheetContext);
                      },
                      child: const Text(
                        'Done',
                        style: TextStyle(
                          color: Color(0xff94a3b7),
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(
                color: Colors.white12,
                height: 1,
              ),
              Expanded(
                child: CupertinoPicker(
                  scrollController:
                      FixedExtentScrollController(
                    initialItem: initialIndex,
                  ),
                  itemExtent: 40,
                  onSelectedItemChanged:
                      onSelectedItemChanged,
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

  // ======================================================
  // METRIC TILE
  // Clickable row used for age, height and weight.
  // ======================================================
  Widget metricTile(
    String displayValue,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: 14,
          horizontal: 4,
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                displayValue,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.normal,
                ),
              ),
            ),
            const SizedBox(width: 8),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              color: Colors.white30,
              size: 14,
            ),
          ],
        ),
      ),
    );
  }

  // ======================================================
  // PROFILE AVATAR
  // Shows the saved photo or the default person icon.
  // ======================================================
  Widget profileAvatar() {
    final bool hasImage = _profileImagePath != null &&
        _profileImagePath!.isNotEmpty &&
        File(_profileImagePath!).existsSync();

    return GestureDetector(
      onTap: _showPhotoOptions,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          CircleAvatar(
            radius: 45,
            backgroundColor: const Color(0xff94a3b7),
            backgroundImage: hasImage
                ? FileImage(
                    File(_profileImagePath!),
                  )
                : null,
            child: hasImage
                ? null
                : const Icon(
                    Icons.person,
                    size: 50,
                    color: Colors.black,
                  ),
          ),
          Positioned(
            right: -3,
            bottom: -3,
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: const Color(0xff1a1e24),
                shape: BoxShape.circle,
                border: Border.all(
                  color: const Color(0xff353e4a),
                  width: 3,
                ),
              ),
              child: const Icon(
                Icons.camera_alt_rounded,
                color: Color(0xff94a3b7),
                size: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ======================================================
  // BUILD UI
  // Creates the complete profile screen layout.
  // ======================================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff1a1e24),
      appBar: AppBar(
        title: const Text(
          'Profile',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 26,
          ),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xff1a1e24),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xff353e4a),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            children: [
              profileAvatar(),
              const SizedBox(height: 18),

              // Name input field.
              TextField(
                controller: nameController,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                ),
                onChanged: (_) {
                  setState(() {});
                },
                onSubmitted: (_) {
                  _saveName();
                },
                decoration: InputDecoration(
                  labelText: 'Name',
                  labelStyle: const TextStyle(
                    color: Colors.white70,
                  ),
                  enabledBorder:
                      const UnderlineInputBorder(
                    borderSide: BorderSide(
                      color: Colors.white38,
                    ),
                  ),
                  focusedBorder:
                      const UnderlineInputBorder(
                    borderSide: BorderSide(
                      color: Color(0xff94a3b7),
                    ),
                  ),
                  suffixIcon:
                      nameController.text.trim() != _savedName
                          ? IconButton(
                              icon: const Icon(
                                Icons.done_rounded,
                                color: Color(0xff94a3b7),
                                size: 21,
                              ),
                              onPressed: _saveName,
                            )
                          : null,
                ),
              ),

              const SizedBox(height: 10),

              // Age picker row.
              metricTile('$_selectedAge y.o.', () {
                _showWheelPicker(
                  title: 'Select Age',
                  initialIndex:
                      (_selectedAge - 1).clamp(0, 119),
                  children: List<Widget>.generate(
                    120,
                    (int index) => Center(
                      child: Text(
                        '${index + 1}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                        ),
                      ),
                    ),
                  ),
                  onSelectedItemChanged: (int index) {
                    _saveAge(index + 1);
                  },
                  onDismiss: () {
                    _showSaveFeedback('Age');
                  },
                );
              }),

              const Divider(
                color: Colors.white12,
                height: 1,
              ),

              // Height picker row.
              metricTile('$_selectedHeight cm', () {
                _showWheelPicker(
                  title: 'Select Height',
                  initialIndex:
                      (_selectedHeight - 100).clamp(0, 150),
                  children: List<Widget>.generate(
                    151,
                    (int index) => Center(
                      child: Text(
                        '${index + 100} cm',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                        ),
                      ),
                    ),
                  ),
                  onSelectedItemChanged: (int index) {
                    _saveHeight(index + 100);
                  },
                  onDismiss: () {
                    _showSaveFeedback('Height');
                  },
                );
              }),

              const Divider(
                color: Colors.white12,
                height: 1,
              ),

              // Weight picker row.
              metricTile('$_selectedWeight kg', () {
                _showWheelPicker(
                  title: 'Select Weight',
                  initialIndex:
                      (_selectedWeight - 30).clamp(0, 220),
                  children: List<Widget>.generate(
                    221,
                    (int index) {
                      final int weight = 30 + index;

                      return Center(
                        child: Text(
                          '$weight kg',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                          ),
                        ),
                      );
                    },
                  ),
                  onSelectedItemChanged: (int index) {
                    _saveWeight(30 + index);
                  },
                  onDismiss: () {
                    _showSaveFeedback('Weight');
                  },
                );
              }),

              const SizedBox(height: 20),

              // Fitness goal dropdown.
              DropdownButtonFormField<String>(
                initialValue: goal,
                dropdownColor: const Color(0xff353e4a),
                iconEnabledColor: Colors.white38,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w400,
                ),
                decoration: const InputDecoration(
                  labelText: 'Fitness Goal',
                  labelStyle: TextStyle(
                    color: Colors.white70,
                    fontSize: 15,
                  ),
                  enabledBorder:
                      UnderlineInputBorder(
                    borderSide: BorderSide(
                      color: Colors.white38,
                    ),
                  ),
                  focusedBorder:
                      UnderlineInputBorder(
                    borderSide: BorderSide(
                      color: Color(0xff94a3b7),
                    ),
                  ),
                ),
                items: const <DropdownMenuItem<String>>[
                  DropdownMenuItem<String>(
                    value: 'Build muscle',
                    child: Text('Build muscle'),
                  ),
                  DropdownMenuItem<String>(
                    value: 'Lose weight',
                    child: Text('Lose weight'),
                  ),
                  DropdownMenuItem<String>(
                    value: 'Stay healthy',
                    child: Text('Stay healthy'),
                  ),
                ],
                onChanged: (String? value) {
                  if (value == null) return;
                  _saveGoal(value);
                },
              ),

              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }
}
