import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme.dart';
import '../services/auth_service.dart';
import 'level_select_screen.dart';
import 'ranking_screen.dart';
import 'history_screen.dart';

class TopScreen extends StatelessWidget {
  const TopScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.darkBg,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600), // 横幅を広く
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // ── タイトルエリア ──
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 48),
                    decoration: BoxDecoration(
                      color: AppTheme.darkCardBg,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: AppTheme.accentPurple.withValues(alpha: 0.5),
                        width: 1,
                      ),
                    ),
                    child: Column(
                      children: [
                        // ── 脳みそアイコン（2倍の大きさに変更 & ネオンエフェクト調整） ──
                        Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [
                              // ネオンの外側の光
                              BoxShadow(
                                color: AppTheme.accentPurple.withValues(
                                  alpha: 0.3,
                                ),
                                blurRadius: 60,
                                spreadRadius: 20,
                              ),
                              // ネオンの内側の強い光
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
                        RichText(
                          text: TextSpan(
                            style: GoogleFonts.dotGothic16(
                              color: Colors.white,
                              letterSpacing: 2,
                            ),
                            children: [
                              TextSpan(
                                text: 'プ',
                                style: TextStyle(
                                  fontSize: 56,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.accentPurple,
                                  shadows: [
                                    Shadow(
                                      color: AppTheme.accentPurple,
                                      blurRadius: 20,
                                    ),
                                  ],
                                ),
                              ),
                              const TextSpan(
                                text: 'ロンプトマスター',
                                style: TextStyle(
                                  fontSize: 36,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  // ── ログアウト & 学習きろくボタン ──
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => HistoryScreen(),
                            ),
                          );
                        },
                        icon: const Icon(Icons.history, size: 18),
                        label: const Text('キロク'),
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.white54,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () => AuthService().logout(),
                        icon: const Icon(Icons.logout, size: 18),
                        label: const Text('ログアウト'),
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.white54,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // ── メニューエリア (横並び) ──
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
                      const SizedBox(width: 16),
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
                    ],
                  ),
                  const SizedBox(height: 32),
                  // ── ルール ──
                  // GestureDetector(
                  //   onTap: () => Navigator.push(
                  //     context,
                  //     MaterialPageRoute(builder: (_) => const RulesScreen()),
                  //   ),
                  //   child: Text(
                  //     'ルールヲミル →',
                  //     style: GoogleFonts.dotGothic16(
                  //       fontSize: 14,
                  //       color: Colors.white54,
                  //     ),
                  //   ),
                  // ),
                ],
              ),
            ),
          ),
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
              Icon(widget.icon, size: 60, color: widget.color), // アイコンも少し大きく
              const SizedBox(height: 12),
              Text(
                widget.label,
                style: GoogleFonts.dotGothic16(
                  fontSize: 20, // テキストも少し大きく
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
