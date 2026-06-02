import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'screens/workout_log_screen.dart';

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
        colorScheme: ColorScheme.fromSeed(seedColor: Color(0xff1a1e24)),
        useMaterial3: true,

        textTheme: GoogleFonts.interTextTheme(
          Theme.of(context).textTheme.copyWith(
            bodyLarge: const TextStyle(color: Colors.white),
            bodyMedium: const TextStyle(color: Colors.white),
            titleLarge: const TextStyle(color: Colors.white),
          ),
        ),
      ),
      home: MainShellPage(),
    );
  }
}
