import 'package:flutter/material.dart';
import '../theme.dart';
import '../services/auth_service.dart';
import 'level_select_screen.dart';
import 'ranking_screen.dart';
import 'rules_screen.dart';
import 'history_screen.dart';

class TopScreen extends StatelessWidget {
  const TopScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    const SizedBox(height: 48),
                    // ── タイトル ──
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: [
                            AppTheme.primaryPurple.withValues(alpha: 0.15),
                            AppTheme.primaryPurple.withValues(alpha: 0.05),
                          ],
                        ),
                      ),
                      child: const Icon(
                        Icons.psychology_alt,
                        size: 64,
                        color: AppTheme.primaryPurple,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'プロンプトマスター',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textDark,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'プロンプトを書いてプロダクトを作ろう！',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppTheme.textMedium,
                      ),
                    ),
                    const SizedBox(height: 32),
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
                          label: const Text('学習きろく'),
                          style: TextButton.styleFrom(
                            foregroundColor: AppTheme.textMedium,
                          ),
                        ),
                        TextButton.icon(
                          onPressed: () => AuthService().logout(),
                          icon: const Icon(Icons.logout, size: 18),
                          label: const Text('ログアウト'),
                          style: TextButton.styleFrom(
                            foregroundColor: AppTheme.textMedium,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // ── 2×2 メニューグリッド ──
                    GridView.count(
                      crossAxisCount: 2,
                      mainAxisSpacing: 16,
                      crossAxisSpacing: 16,
                      childAspectRatio: 1.05,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      children: [
                        _MenuCard(
                          icon: Icons.person,
                          label: 'ソロモード',
                          color: AppTheme.soloColor,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const LevelSelectScreen(),
                              ),
                            );
                          },
                        ),
                        _MenuCard(
                          icon: Icons.people,
                          label: '対戦モード',
                          color: AppTheme.battleColor,
                          onTap: () {
                            // TODO: 対戦モード画面へ
                          },
                        ),
                        _MenuCard(
                          icon: Icons.emoji_events,
                          label: 'ランキング',
                          color: AppTheme.rankingColor,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const RankingScreen(),
                              ),
                            );
                          },
                        ),
                        _MenuCard(
                          icon: Icons.menu_book,
                          label: 'ルール',
                          color: AppTheme.ruleColor,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const RulesScreen(),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ── メニューカードWidget ──
class _MenuCard extends StatefulWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _MenuCard({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  State<_MenuCard> createState() => _MenuCardState();
}

class _MenuCardState extends State<_MenuCard> {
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
          decoration: AppTheme.menuCardDecoration(widget.color),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: widget.color.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  widget.icon,
                  size: 36,
                  color: widget.color,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                widget.label,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: widget.color.withValues(alpha: 0.9),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
