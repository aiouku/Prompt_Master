import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme.dart';
import 'play_screen.dart';
import 'rules_screen.dart';

const _cardBg = Color(0xFF0F0F2A);
const _colorNormal = Color(0xFF00BFFF);

class LevelSelectScreen extends StatefulWidget {
  const LevelSelectScreen({super.key});

  @override
  State<LevelSelectScreen> createState() => _LevelSelectScreenState();
}

class _LevelSelectScreenState extends State<LevelSelectScreen>
    with SingleTickerProviderStateMixin {
  int? _selectedLevel;
  late final AnimationController _animController;
  late final List<Animation<double>> _fadeAnims;
  late final List<Animation<Offset>> _slideAnims;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _fadeAnims = List.generate(3, (i) {
      final start = i * 0.2;
      final end = (start + 0.5).clamp(0.0, 1.0);
      return Tween<double>(begin: 0, end: 1).animate(
        CurvedAnimation(
          parent: _animController,
          curve: Interval(start, end, curve: Curves.easeOut),
        ),
      );
    });
    _slideAnims = List.generate(3, (i) {
      final start = i * 0.2;
      final end = (start + 0.5).clamp(0.0, 1.0);
      return Tween<Offset>(
        begin: const Offset(-0.4, 0),
        end: Offset.zero,
      ).animate(
        CurvedAnimation(
          parent: _animController,
          curve: Interval(start, end, curve: Curves.easeOut),
        ),
      );
    });
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  static const _levels = [
    _LevelInfo(
      level: 1,
      number: '01',
      label: 'カンタン',
      description: 'シンプルなプロダクトを再現セヨ！',
      color: AppTheme.accentEasy,
    ),
    _LevelInfo(
      level: 2,
      number: '02',
      label: 'フツウ',
      description: '少し複雑なプロダクトを再現セヨ！',
      color: AppTheme.accentNormal,
    ),
    _LevelInfo(
      level: 3,
      number: '03',
      label: 'ムズカシイ',
      description: '高度なプロダクトに挑戦セヨ！',
      color: AppTheme.accentHard,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.darkBg,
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
                        border: Border.all(
                          color: AppTheme.accentNormal,
                          width: 1.5,
                        ),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Icon(
                        Icons.arrow_back,
                        color: AppTheme.accentNormal,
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
                            child: FadeTransition(
                              opacity: _fadeAnims[index],
                              child: SlideTransition(
                                position: _slideAnims[index],
                                child: _LevelCard(
                                  info: info,
                                  isSelected: isSelected,
                                  onTap: () => setState(
                                    () => _selectedLevel = info.level,
                                  ),
                                ),
                              ),
                            ),
                          );
                        }),
                        const SizedBox(height: 8),
                        // ── ルールリンク ──
                        _RulesButton(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const RulesScreen(),
                            ),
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
                          ? () =>
                                _showStartConfirmation(context, _selectedLevel!)
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.accentPurple,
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

  void _showStartConfirmation(BuildContext context, int level) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          width: 400,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: _cardBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppTheme.accentPurple, width: 2),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'チュウイジコウ',
                style: GoogleFonts.dotGothic16(
                  fontSize: 20,
                  color: AppTheme.accentPurple,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              const Divider(color: Colors.white12, thickness: 1),
              const SizedBox(height: 16),
              _buildPrecautionItem('ヒントを使うと5点ずつ減点になるゾ'),
              _buildPrecautionItem('1回目プロダクト生成後にフィードバックがあり、それを受けて再度挑戦できるヨ'),
              _buildPrecautionItem('1回目は120秒の時間制限あり、2回目は時間制限なしダヨ'),
              _buildPrecautionItem('まずは目標プロダクトを自分で触ってみてどんなプロダクトなのか確認セヨ！'),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.white24),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: Text(
                        'モドル',
                        style: GoogleFonts.dotGothic16(
                          color: Colors.white54,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => PlayScreen(level: level),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.accentPurple,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        elevation: 0,
                      ),
                      child: Text(
                        'カイシ',
                        style: GoogleFonts.dotGothic16(
                          color: Colors.white,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPrecautionItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 6),
            width: 6,
            height: 6,
            decoration: const BoxDecoration(
              color: AppTheme.accentPurple,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.dotGothic16(
                color: Colors.white,
                fontSize: 13,
                height: 1.5,
              ),
            ),
          ),
        ],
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
            padding: const EdgeInsets.fromLTRB(numberInsideCard, 20, 16, 20),
            decoration: BoxDecoration(
              color: isSelected ? info.color.withValues(alpha: 0.08) : _cardBg,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: isSelected
                    ? info.color
                    : info.color.withValues(alpha: 0.5),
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
