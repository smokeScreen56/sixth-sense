import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'screens/setup_screen.dart';

void main() {
  runApp(const SixthSenseApp());
}

class SixthSenseApp extends StatelessWidget {
  const SixthSenseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sixth Sense',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: .fromSeed(seedColor: Colors.blue)
      ),
      home: const SetupScreen(),
    );
  }
}