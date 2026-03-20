import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'play_screen.dart';
import 'rules_screen.dart';

// ── カラー定数 ──
const _bgColor = Color(0xFF0A0A1A);
const _cardBg = Color(0xFF0F0F2A);
const _colorEasy = Color(0xFF00FF9F);
const _colorNormal = Color(0xFF00BFFF);
const _colorHard = Color(0xFFFF4444);
const _colorPurple = Color(0xFFAA44FF);

class LevelSelectScreen extends StatefulWidget {
  const LevelSelectScreen({super.key});

  @override
  State<LevelSelectScreen> createState() => _LevelSelectScreenState();
}

class _LevelSelectScreenState extends State<LevelSelectScreen> {
  int? _selectedLevel;

  static const _levels = [
    _LevelInfo(
      level: 1,
      number: '01',
      label: 'カンタン',
      description: 'シンプルなプロンプトを推測セヨ！',
      color: _colorEasy,
    ),
    _LevelInfo(
      level: 2,
      number: '02',
      label: 'フツウ',
      description: '少し複雑な指示を推測セヨ！',
      color: _colorNormal,
    ),
    _LevelInfo(
      level: 3,
      number: '03',
      label: 'ムズカシイ',
      description: '高度なプロンプトを完全解読セヨ！',
      color: _colorHard,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── ヘッダー ──
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        border: Border.all(color: _colorNormal, width: 1.5),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Icon(
                        Icons.arrow_back,
                        color: _colorNormal,
                        size: 20,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Text(
                    'レベルを選択',
                    style: GoogleFonts.dotGothic16(
                      fontSize: 20,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            const Divider(color: Color(0xFF2A2A4A), thickness: 1),
            // ── レベルカード ──
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 600),
                  child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ...List.generate(_levels.length, (index) {
                      final info = _levels[index];
                      final isSelected = _selectedLevel == info.level;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: _LevelCard(
                          info: info,
                          isSelected: isSelected,
                          onTap: () => setState(() => _selectedLevel = info.level),
                        ),
                      );
                    }),
                    const SizedBox(height: 8),
                    // ── ルールリンク ──
                    _RulesButton(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const RulesScreen()),
                      ),
                    ),
                  ],
                ),
                  ),
                ),
              ),
            ),
            // ── スタートボタン ──
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _selectedLevel != null
                      ? () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => PlayScreen(level: _selectedLevel!),
                            ),
                          )
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _colorPurple,
                    disabledBackgroundColor: const Color(0xFF2A2A4A),
                    disabledForegroundColor: Colors.white24,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    'スタート',
                    style: GoogleFonts.dotGothic16(
                      fontSize: 18,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── レベル情報 ──
class _LevelInfo {
  final int level;
  final String number;
  final String label;
  final String description;
  final Color color;

  const _LevelInfo({
    required this.level,
    required this.number,
    required this.label,
    required this.description,
    required this.color,
  });
}

// ── レベルカードWidget ──
class _LevelCard extends StatelessWidget {
  final _LevelInfo info;
  final bool isSelected;
  final VoidCallback onTap;

  const _LevelCard({
    required this.info,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // 数字がカード左からはみ出す量・カード内に入り込む量
    const double overflowLeft = 16.0;
    const double numberInsideCard = 80.0;
    const double numberFontSize = 80.0;

    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // カード本体
          AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            margin: const EdgeInsets.only(left: overflowLeft),
            padding: const EdgeInsets.fromLTRB(
                numberInsideCard, 20, 16, 20),
            decoration: BoxDecoration(
              color: isSelected
                  ? info.color.withValues(alpha: 0.08)
                  : _cardBg,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: isSelected ? info.color : info.color.withValues(alpha: 0.5),
                width: isSelected ? 1.5 : 1,
              ),
            ),
            child: Row(
              children: [
                // テキスト
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        info.label,
                        style: GoogleFonts.dotGothic16(
                          fontSize: 18,
                          color: info.color,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        info.description,
                        style: GoogleFonts.dotGothic16(
                          fontSize: 11,
                          color: Colors.white54,
                        ),
                      ),
                    ],
                  ),
                ),
                // 矢印
                Icon(
                  Icons.arrow_forward,
                  color: info.color.withValues(alpha: isSelected ? 1.0 : 0.6),
                  size: 20,
                ),
              ],
            ),
          ),
          // 枠からはみ出す数字（上下左にオーバーフロー）
          Positioned(
            left: -overflowLeft,
            top: -8,
            bottom: -8,
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                info.number,
                style: GoogleFonts.dotGothic16(
                  fontSize: numberFontSize,
                  color: info.color.withValues(alpha: isSelected ? 1.0 : 0.7),
                  height: 1,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── ルールボタン ──
class _RulesButton extends StatefulWidget {
  final VoidCallback onTap;
  const _RulesButton({required this.onTap});

  @override
  State<_RulesButton> createState() => _RulesButtonState();
}

class _RulesButtonState extends State<_RulesButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 100),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          decoration: BoxDecoration(
            color: _isHovered
                ? _colorNormal.withValues(alpha: 0.1)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: _isHovered
                  ? _colorNormal.withValues(alpha: 0.6)
                  : Colors.transparent,
              width: 1,
            ),
          ),
          child: Text(
            'ルールヲミル →',
            style: GoogleFonts.dotGothic16(
              fontSize: 16,
              color: _isHovered ? _colorNormal : Colors.white54,
            ),
          ),
        ),
      ),
    );
  }
}
