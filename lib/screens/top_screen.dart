import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme.dart';
import '../services/auth_service.dart';
import 'level_select_screen.dart';
import 'ranking_screen.dart';
import 'history_screen.dart';

class TopScreen extends StatefulWidget {
  const TopScreen({super.key});

  @override
  State<TopScreen> createState() => _TopScreenState();
}

class _TopScreenState extends State<TopScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _floatController;
  late final Animation<double> _floatAnimation;

  @override
  void initState() {
    super.initState();
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    )..repeat();
    _floatAnimation = Tween<double>(begin: 0, end: 2 * pi).animate(_floatController);
  }

  @override
  void dispose() {
    _floatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.darkBg,
      body: SafeArea(
        child: Stack(
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // ── タイトルエリア (枠を削除) ──
                    Column(
                      children: [
                        // ── 脳みそアイコン（ネオンエフェクト） ──
                        Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: AppTheme.accentPurple.withValues(
                                  alpha: 0.3,
                                ),
                                blurRadius: 60,
                                spreadRadius: 20,
                              ),
                              BoxShadow(
                                color: AppTheme.accentPurple.withValues(
                                  alpha: 0.6,
                                ),
                                blurRadius: 30,
                                spreadRadius: 5,
                              ),
                            ],
                          ),
                          child: Image.asset(
                            'assets/images/brain.png',
                            width: 200,
                            height: 200,
                          ),
                        ),
                        const SizedBox(height: 32),
                        AnimatedBuilder(
                          animation: _floatAnimation,
                          builder: (context, _) {
                            const chars = ['プ', 'ロ', 'ン', 'プ', 'ト', 'マ', 'ス', 'タ', 'ー'];
                            const phaseStep = 0.7;
                            return Row(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: List.generate(chars.length, (i) {
                                final y = sin(_floatAnimation.value + i * phaseStep) * 4;
                                final isFirst = i == 0;
                                return Transform.translate(
                                  offset: Offset(0, y),
                                  child: Text(
                                    chars[i],
                                    style: GoogleFonts.dotGothic16(
                                      fontSize: isFirst ? 65 : 36,
                                      fontWeight: FontWeight.bold,
                                      color: isFirst ? AppTheme.accentPurple : Colors.white,
                                      letterSpacing: 2,
                                      shadows: isFirst
                                          ? [Shadow(color: AppTheme.accentPurple, blurRadius: 20)]
                                          : null,
                                    ),
                                  ),
                                );
                              }),
                            );
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 56),
                    // ── メニューエリア (3つ横並び) ──                      
                    Row(
                        children: [
                          // プレイ
                          Expanded(
                            child: _MenuButton(
                              label: 'プレイ',
                              icon: Icons.play_arrow_rounded,
                              color: AppTheme.accentNormal,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const LevelSelectScreen(),
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          // ランキング
                          Expanded(
                            child: _MenuButton(
                              label: 'ランキング',
                              icon: Icons.emoji_events_outlined,
                              color: Colors.yellow,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const RankingScreen(),
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          // キロク
                          Expanded(
                            child: _MenuButton(
                              label: 'キロク',
                              icon: Icons.history_edu,
                              color: AppTheme.ruleColor,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => HistoryScreen(),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
            ),
            // ── ログアウトボタン (右上) ──
            Positioned(
              top: 16,
              right: 16,
              child: TextButton.icon(
                onPressed: () => AuthService().logout(),
                icon: const Icon(Icons.logout, size: 18),
                label: Text('ログアウト', style: GoogleFonts.dotGothic16()),
                style: TextButton.styleFrom(
                  foregroundColor: Colors.white54,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── シンプルなメニューボタン ──
class _MenuButton extends StatefulWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _MenuButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  State<_MenuButton> createState() => _MenuButtonState();
}

class _MenuButtonState extends State<_MenuButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) {
        setState(() => _isPressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedScale(
        scale: _isPressed ? 0.95 : 1.0,
        duration: const Duration(milliseconds: 120),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 24),
          decoration: BoxDecoration(
            color: AppTheme.darkCardBg,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: widget.color.withValues(alpha: 0.5),
              width: 1,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(widget.icon, size: 40, color: widget.color),
              const SizedBox(height: 12),
              Text(
                widget.label,
                style: GoogleFonts.dotGothic16(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: widget.color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
