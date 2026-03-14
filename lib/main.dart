import 'package:flutter/material.dart';
import 'screens/top_screen.dart';

void main() {
  runApp(const LittleMonstersApp());
}

class LittleMonstersApp extends StatelessWidget {
  const LittleMonstersApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Little Monsters',
      theme: ThemeData(
        primarySwatch: Colors.deepPurple,
        useMaterial3: true,
      ),
      home: const TopScreen(),
    );
  }
}
