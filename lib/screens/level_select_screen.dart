import 'package:flutter/material.dart';
import '../theme.dart';
import 'play_screen.dart';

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
      label: 'レベル 1',
      subtitle: 'かんたん',
      description: 'シンプルなプロダクトを作ってみよう',
      color: AppTheme.levelEasy,
      icon: Icons.sentiment_satisfied_alt,
      stars: 1,
    ),
    _LevelInfo(
      level: 2,
      label: 'レベル 2',
      subtitle: 'ふつう',
      description: '少し複雑なプロダクトに挑戦',
      color: AppTheme.levelNormal,
      icon: Icons.sentiment_neutral,
      stars: 2,
    ),
    _LevelInfo(
      level: 3,
      label: 'レベル 3',
      subtitle: 'むずかしい',
      description: '複雑なプロダクトを作れるか？',
      color: AppTheme.levelHard,
      icon: Icons.local_fire_department,
      stars: 3,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('レベル選択'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          children: [
            const SizedBox(height: 16),
            // ── 説明テキスト ──
            Text(
              '挑戦するレベルを選んでください',
              style: TextStyle(
                fontSize: 15,
                color: AppTheme.textMedium,
              ),
            ),
            const SizedBox(height: 24),
            // ── レベルカード一覧 ──
            Expanded(
              child: ListView.separated(
                itemCount: _levels.length,
                separatorBuilder: (_, __) => const SizedBox(height: 16),
                itemBuilder: (context, index) {
                  final info = _levels[index];
                  final isSelected = _selectedLevel == info.level;
                  return _LevelCard(
                    info: info,
                    isSelected: isSelected,
                    onTap: () {
                      setState(() => _selectedLevel = info.level);
                    },
                  );
                },
              ),
            ),
            // ── スタートボタン ──
            Padding(
              padding: const EdgeInsets.only(bottom: 32, top: 16),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _selectedLevel != null
                      ? () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  PlayScreen(level: _selectedLevel!),
                            ),
                          );
                        }
                      : null,
                  style: ElevatedButton.styleFrom(
                    disabledBackgroundColor: Colors.grey.shade300,
                    disabledForegroundColor: Colors.grey.shade500,
                  ),
                  child: const Text(
                    'スタート',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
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
  final String label;
  final String subtitle;
  final String description;
  final Color color;
  final IconData icon;
  final int stars;

  const _LevelInfo({
    required this.level,
    required this.label,
    required this.subtitle,
    required this.description,
    required this.color,
    required this.icon,
    required this.stars,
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
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(20),
        decoration: AppTheme.levelCardDecoration(info.color, selected: isSelected),
        child: Row(
          children: [
            // アイコン
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: info.color.withValues(alpha: isSelected ? 0.2 : 0.1),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                info.icon,
                size: 30,
                color: info.color,
              ),
            ),
            const SizedBox(width: 16),
            // テキスト情報
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        info.label,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: isSelected ? info.color : AppTheme.textDark,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: info.color.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          info.subtitle,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: info.color,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    info.description,
                    style: TextStyle(
                      fontSize: 13,
                      color: AppTheme.textMedium,
                    ),
                  ),
                  const SizedBox(height: 6),
                  // 星レーティング
                  Row(
                    children: List.generate(3, (i) {
                      return Icon(
                        i < info.stars ? Icons.star_rounded : Icons.star_outline_rounded,
                        size: 20,
                        color: i < info.stars ? Colors.amber : Colors.grey.shade300,
                      );
                    }),
                  ),
                ],
              ),
            ),
            // 選択インジケーター
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? info.color : Colors.transparent,
                border: Border.all(
                  color: isSelected ? info.color : Colors.grey.shade300,
                  width: 2,
                ),
              ),
              child: isSelected
                  ? const Icon(Icons.check, size: 18, color: Colors.white)
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
