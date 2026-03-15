import 'package:flutter/material.dart';
import 'theme.dart';
import 'screens/top_screen.dart';

void main() {
  runApp(const LittleMonstersApp());
}

class LittleMonstersApp extends StatelessWidget {
  const LittleMonstersApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'プロンプトマスター',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const TopScreen(),
    );
  }
}
