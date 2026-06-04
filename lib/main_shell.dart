import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'screens/workout_log_screen.dart';
import 'screens/statistics_screen.dart';
import 'screens/profile_screen.dart';

class MainShellPage extends StatefulWidget {
  const MainShellPage({super.key});

  @override
  State<MainShellPage> createState() => _MainShellPageState();
}

class _MainShellPageState extends State<MainShellPage> {
  // Keeps track of which navigation item is highlighted
  int _currentIndex = 0; // Default to 1 so it opens up straight on your logging screen!

  // The array of screens your navigation bar can pull onto the frame
  final List<Widget> _pages = [
    const HomeScreen(),
    const WorkoutLogScreen(), // Your existing advanced logging widget code
    const StatisticsScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // The body updates dynamically to display whichever screen matches our active index
      body: _pages[_currentIndex],
      
      // THE BOTTOM NAVIGATION BAR (Material 3 standard)
      bottomNavigationBar: NavigationBarTheme(
        data: NavigationBarThemeData(
          indicatorColor: const Color(0xff94a3b7), // The pill background color around active icons
          labelTextStyle: WidgetStateProperty.all(
            const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.white),
          ),
        ),
        child: NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected: (int index) {
            setState(() {
              _currentIndex = index; // Updates state and repaints body canvas
            });
          },
          backgroundColor: const Color(0xff1a1e24), // Matches your app's deep background color
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined, color: Colors.white70),
              selectedIcon: Icon(Icons.home, color: Colors.black),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.fitness_center_outlined, color: Colors.white70),
              selectedIcon: Icon(Icons.fitness_center, color: Colors.black),
              label: 'Workout',
            ),
            NavigationDestination(
              icon: Icon(Icons.analytics_outlined, color: Colors.white70),
              selectedIcon: Icon(Icons.analytics, color: Colors.black),
              label: 'Statistics',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline, color: Colors.white70),
              selectedIcon: Icon(Icons.person, color: Colors.black),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}