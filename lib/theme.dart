import 'package:flutter/material.dart';

class AppTheme {
  // ── カラーパレット ──
  static const Color primaryPurple = Color(0xFF6C63FF);
  static const Color primaryPurpleLight = Color(0xFF8B83FF);
  static const Color backgroundLight = Color(0xFFF8F9FC);
  static const Color surfaceWhite = Color(0xFFFFFFFF);
  static const Color textDark = Color(0xFF2D2D3A);
  static const Color textMedium = Color(0xFF6B7280);
  static const Color textLight = Color(0xFF9CA3AF);

  // ── ダークテーマ用カラー (LevelSelectScreenから移植) ──
  static const Color darkBg = Color(0xFF0A0A1A);
  static const Color darkCardBg = Color(0xFF0F0F2A);
  static const Color accentEasy = Color(0xFF00FF9F);
  static const Color accentNormal = Color(0xFF00BFFF);
  static const Color accentHard = Color(0xFFFF4444);
  static const Color accentPurple = Color(0xFFAA44FF);

  // メニューボタンカラー
  static const Color soloColor = Color(0xFF7C6FFF);      // パープル
  static const Color battleColor = Color(0xFF4DA6FF);     // ブルー
  static const Color rankingColor = Color(0xFFFFA94D);    // オレンジ
  static const Color ruleColor = Color(0xFF51CF66);       // グリーン

  // レベルカラー
  static const Color levelEasy = Color(0xFF51CF66);
  static const Color levelNormal = Color(0xFF4DA6FF);
  static const Color levelHard = Color(0xFFFF6B6B);

  // ── テーマデータ ──
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: backgroundLight,
      colorScheme: ColorScheme.light(
        primary: primaryPurple,
        onPrimary: Colors.white,
        surface: surfaceWhite,
        onSurface: textDark,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: surfaceWhite,
        foregroundColor: textDark,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: textDark,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryPurple,
          foregroundColor: Colors.white,
          elevation: 2,
          shadowColor: primaryPurple.withValues(alpha: 0.3),
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      cardTheme: CardThemeData(
        color: surfaceWhite,
        elevation: 2,
        shadowColor: Colors.black.withValues(alpha: 0.08),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceWhite,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: primaryPurple, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }

  // ── ユーティリティ ──
  static BoxDecoration menuCardDecoration(Color color) {
    return BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          color.withValues(alpha: 0.15),
          color.withValues(alpha: 0.05),
        ],
      ),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(
        color: color.withValues(alpha: 0.2),
        width: 1.5,
      ),
      boxShadow: [
        BoxShadow(
          color: color.withValues(alpha: 0.1),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }

  static BoxDecoration levelCardDecoration(Color color, {bool selected = false}) {
    return BoxDecoration(
      color: selected ? color.withValues(alpha: 0.15) : surfaceWhite,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(
        color: selected ? color : Colors.grey.shade200,
        width: selected ? 2.5 : 1.5,
      ),
      boxShadow: [
        BoxShadow(
          color: selected
              ? color.withValues(alpha: 0.15)
              : Colors.black.withValues(alpha: 0.05),
          blurRadius: selected ? 12 : 8,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }
}
