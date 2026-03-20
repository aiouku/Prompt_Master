import 'dart:math';
import 'package:flutter/material.dart';
import '../theme.dart';
import '../services/firestore_service.dart';
import '../services/game_history_service.dart';

class FinalResultScreen extends StatefulWidget {
  final int level;
  final String firstPrompt;
  final String secondPrompt;
  final int firstScore;
  final int secondScore;
  final String finalFeedback;
  final String firstFeedback;
  final List<String> firstGoodPoints;
  final List<String> firstImprovementPoints;
  final List<String> secondGoodPoints;
  final List<String> secondImprovementPoints;
  final int hintsUsed;
  final String promptDiff;

  const FinalResultScreen({
    super.key,
    required this.level,
    required this.firstPrompt,
    required this.secondPrompt,
    required this.firstScore,
    required this.secondScore,
    required this.finalFeedback,
    this.firstFeedback = '',
    this.firstGoodPoints = const [],
    this.firstImprovementPoints = const [],
    this.secondGoodPoints = const [],
    this.secondImprovementPoints = const [],
    this.hintsUsed = 0,
    this.promptDiff = '',
  });

  @override
  State<FinalResultScreen> createState() => _FinalResultScreenState();
}

class _FinalResultScreenState extends State<FinalResultScreen>
    with TickerProviderStateMixin {
  late AnimationController _scoreAnimController;
  late Animation<double> _score1Animation;
  late Animation<double> _score2Animation;
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  late final int _firstScore;
  late final int _secondScore;
  late final String _finalFeedback;
  bool _rankingRegistered = false;
  final _firestoreService = FirestoreService();

  @override
  void initState() {
    super.initState();
    _firstScore = widget.firstScore;
    _secondScore = widget.secondScore;
    _finalFeedback = widget.finalFeedback;

    // ゲーム履歴を保存（fire-and-forget）
    final bestScore = _secondScore >= _firstScore ? _secondScore : _firstScore;
    GameHistoryService().saveGameHistory(GameHistoryData(
      level: widget.level,
      attempts: 2,
      firstPrompt: widget.firstPrompt,
      firstScore: _firstScore,
      firstFeedback: widget.firstFeedback,
      firstGoodPoints: widget.firstGoodPoints,
      firstImprovementPoints: widget.firstImprovementPoints,
      secondPrompt: widget.secondPrompt,
      secondScore: _secondScore,
      secondFeedback: widget.finalFeedback,
      secondGoodPoints: widget.secondGoodPoints,
      secondImprovementPoints: widget.secondImprovementPoints,
      bestScore: bestScore,
      scoreDelta: _secondScore - _firstScore,
      hintsUsed: widget.hintsUsed,
    ));

    _scoreAnimController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _score1Animation =
        Tween<double>(begin: 0, end: _firstScore.toDouble()).animate(
      CurvedAnimation(
        parent: _scoreAnimController,
        curve: const Interval(0.0, 0.5, curve: Curves.easeOutCubic),
      ),
    );
    _score2Animation =
        Tween<double>(begin: 0, end: _secondScore.toDouble()).animate(
      CurvedAnimation(
        parent: _scoreAnimController,
        curve: const Interval(0.4, 1.0, curve: Curves.easeOutCubic),
      ),
    );

    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeIn,
    );

    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) _scoreAnimController.forward();
    });
    Future.delayed(const Duration(milliseconds: 1200), () {
      if (mounted) _fadeController.forward();
    });
  }

  @override
  void dispose() {
    _scoreAnimController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  Color _colorForScore(int score) {
    if (score >= 80) return AppTheme.levelEasy;
    if (score >= 50) return AppTheme.levelNormal;
    return AppTheme.levelHard;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('最終結果'),
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
        child: Column(
          children: [
            const SizedBox(height: 8),
            // ── スコア比較 ──
            _buildScoreComparison(),
            const SizedBox(height: 28),
            // ── 改善度表示 ──
            FadeTransition(
              opacity: _fadeAnimation,
              child: _buildImprovementBanner(),
            ),
            const SizedBox(height: 20),
            // ── 総合フィードバック ──
            FadeTransition(
              opacity: _fadeAnimation,
              child: _buildFinalFeedbackCard(),
            ),
            const SizedBox(height: 16),
            // ── プロンプト比較 ──
            FadeTransition(
              opacity: _fadeAnimation,
              child: _buildPromptComparison(),
            ),
            const SizedBox(height: 16),
            // ── プロンプト校正レポート ──
            FadeTransition(
              opacity: _fadeAnimation,
              child: _buildPromptReport(),
            ),
            const SizedBox(height: 16),
            // ── ランキング登録ボタン ──
            FadeTransition(
              opacity: _fadeAnimation,
              child: _buildRankingButton(),
            ),
            const SizedBox(height: 12),
            // ── ホームに戻るボタン ──
            FadeTransition(
              opacity: _fadeAnimation,
              child: _buildHomeButton(),
            ),
          ],
        ),
      ),
    );
  }

  // ── スコア比較: 2つのゲージを横並び ──
  Widget _buildScoreComparison() {
    return AnimatedBuilder(
      animation: _scoreAnimController,
      builder: (context, child) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildMiniGauge(
              label: '1回目',
              value: _score1Animation.value,
              maxValue: 100,
              color: _colorForScore(_firstScore),
            ),
            // 矢印
            Column(
              children: [
                Icon(Icons.arrow_forward_rounded,
                    size: 28, color: AppTheme.primaryPurple),
                const SizedBox(height: 4),
                Text(
                  _secondScore >= _firstScore ? 'UP!' : 'DOWN',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: _secondScore >= _firstScore
                        ? AppTheme.levelEasy
                        : AppTheme.levelHard,
                  ),
                ),
              ],
            ),
            _buildMiniGauge(
              label: '2回目',
              value: _score2Animation.value,
              maxValue: 100,
              color: _colorForScore(_secondScore),
            ),
          ],
        );
      },
    );
  }

  Widget _buildMiniGauge({
    required String label,
    required double value,
    required double maxValue,
    required Color color,
  }) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppTheme.textMedium,
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: 120,
          height: 120,
          child: CustomPaint(
            painter: _ScoreGaugePainter(
              score: value / maxValue,
              color: color,
            ),
            child: Center(
              child: Text(
                '${value.toInt()}',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ── 改善度バナー ──
  Widget _buildImprovementBanner() {
    final diff = _secondScore - _firstScore;
    final isImproved = diff > 0;
    final color = isImproved ? AppTheme.levelEasy : AppTheme.levelHard;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            color.withValues(alpha: 0.1),
            color.withValues(alpha: 0.04),
          ],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            isImproved
                ? Icons.trending_up_rounded
                : Icons.trending_down_rounded,
            size: 24,
            color: color,
          ),
          const SizedBox(width: 10),
          Text(
            isImproved ? '+$diff ポイント改善！' : '$diff ポイント',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  // ── 総合フィードバックカード ──
  Widget _buildFinalFeedbackCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.surfaceWhite,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.emoji_events_outlined,
                  size: 22, color: AppTheme.rankingColor),
              const SizedBox(width: 8),
              const Text(
                '総合フィードバック',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            _finalFeedback,
            style: const TextStyle(
              fontSize: 14,
              color: AppTheme.textMedium,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  // ── プロンプト比較 ──
  Widget _buildPromptComparison() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.primaryPurple.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(14),
        border:
            Border.all(color: AppTheme.primaryPurple.withValues(alpha: 0.12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.compare_arrows,
                  size: 18, color: AppTheme.primaryPurple),
              const SizedBox(width: 8),
              Text(
                'プロンプトの変化',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryPurple,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildPromptRow('1回目', widget.firstPrompt),
          const Divider(height: 20),
          _buildPromptRow('2回目', widget.secondPrompt),
        ],
      ),
    );
  }

  Widget _buildPromptRow(String label, String prompt) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppTheme.textLight,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          prompt,
          style: const TextStyle(
            fontSize: 13,
            color: AppTheme.textDark,
            height: 1.4,
          ),
        ),
      ],
    );
  }

  // ── ランキング登録ボタン ──
  Widget _buildRankingButton() {
    if (_rankingRegistered) {
      return Container(
        width: double.infinity,
        height: 56,
        decoration: BoxDecoration(
          color: AppTheme.levelEasy.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.levelEasy.withValues(alpha: 0.3)),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.check_circle_outline, color: AppTheme.levelEasy),
            SizedBox(width: 8),
            Text(
              'ランキングに登録しました！',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppTheme.levelEasy,
              ),
            ),
          ],
        ),
      );
    }
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton.icon(
        onPressed: () => _showNameInputDialog(),
        icon: const Icon(Icons.emoji_events),
        label: const Text(
          'ランキングに登録',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.rankingColor,
          foregroundColor: Colors.white,
          elevation: 4,
          shadowColor: AppTheme.rankingColor.withValues(alpha: 0.3),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }

  Future<void> _showNameInputDialog() async {
    final controller = TextEditingController();
    String? errorMessage;
    bool isLoading = false;

    final name = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) {
          Future<void> onSubmit() async {
            final input = controller.text.trim();
            if (input.isEmpty) return;
            setDialogState(() {
              isLoading = true;
              errorMessage = null;
            });
            try {
              await _firestoreService.addRanking(
                name: input,
                score: _secondScore,
                level: widget.level,
              );
              if (dialogContext.mounted) Navigator.pop(dialogContext, input);
            } catch (e) {
              setDialogState(() {
                isLoading = false;
                errorMessage = '登録に失敗しました\n$e';
              });
            }
          }

          return AlertDialog(
            title: const Text('名前を入力'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: controller,
                  autofocus: true,
                  maxLength: 20,
                  enabled: !isLoading,
                  decoration: const InputDecoration(hintText: 'ニックネーム'),
                  onSubmitted: (_) => onSubmit(),
                ),
                if (errorMessage != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    errorMessage!,
                    style: const TextStyle(
                      color: AppTheme.levelHard,
                      fontSize: 13,
                    ),
                  ),
                ],
              ],
            ),
            actions: [
              TextButton(
                onPressed: isLoading ? null : () => Navigator.pop(dialogContext),
                child: const Text('キャンセル'),
              ),
              ElevatedButton(
                onPressed: isLoading ? null : onSubmit,
                child: isLoading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text('登録'),
              ),
            ],
          );
        },
      ),
    );

    if (name == null || !mounted) return;
    setState(() => _rankingRegistered = true);
    _showRegisteredDialog(name);
  }

  void _showRegisteredDialog(String name) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppTheme.rankingColor.withValues(alpha: 0.12),
                ),
                child: const Icon(
                  Icons.emoji_events,
                  size: 44,
                  color: AppTheme.rankingColor,
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'ランキング登録完了！',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textDark,
                ),
              ),
              const SizedBox(height: 12),
              RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  style: const TextStyle(
                    fontSize: 15,
                    color: AppTheme.textMedium,
                    height: 1.6,
                  ),
                  children: [
                    TextSpan(
                      text: name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textDark,
                      ),
                    ),
                    const TextSpan(text: ' さんのスコア\n'),
                    TextSpan(
                      text: '$_secondScore pt',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.rankingColor,
                      ),
                    ),
                    const TextSpan(text: '\nを登録しました！'),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.rankingColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: const Text(
                    'とじる',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── プロンプト校正レポート ──
  Widget _buildPromptReport() {
    if (widget.secondGoodPoints.isEmpty && widget.secondImprovementPoints.isEmpty && widget.promptDiff.isEmpty) {
      return const SizedBox.shrink();
    }
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            decoration: BoxDecoration(
              color: AppTheme.primaryPurple.withValues(alpha: 0.07),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            ),
            child: Row(
              children: [
                Icon(Icons.rate_review_outlined, size: 20, color: AppTheme.primaryPurple),
                const SizedBox(width: 8),
                const Text(
                  'プロンプト校正レポート',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppTheme.primaryPurple),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (widget.secondGoodPoints.isNotEmpty)
                  _buildReportSection(
                    label: 'Good ✅',
                    labelColor: AppTheme.levelEasy,
                    backgroundColor: AppTheme.levelEasy.withValues(alpha: 0.05),
                    borderColor: AppTheme.levelEasy.withValues(alpha: 0.25),
                    icon: Icons.check_circle_outline,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: widget.secondGoodPoints.map((point) => Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('• ', style: TextStyle(color: AppTheme.levelEasy, fontSize: 13)),
                            Expanded(child: Text(point, style: const TextStyle(fontSize: 13, color: AppTheme.textMedium, height: 1.4))),
                          ],
                        ),
                      )).toList(),
                    ),
                  ),
                if (widget.secondImprovementPoints.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  _buildReportSection(
                    label: 'More 💡',
                    labelColor: Colors.orange.shade700,
                    backgroundColor: Colors.orange.withValues(alpha: 0.05),
                    borderColor: Colors.orange.withValues(alpha: 0.25),
                    icon: Icons.tips_and_updates_outlined,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: widget.secondImprovementPoints.map((point) => Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('• ', style: TextStyle(color: Colors.orange.shade700, fontSize: 13)),
                            Expanded(child: Text(point, style: const TextStyle(fontSize: 13, color: AppTheme.textMedium, height: 1.4))),
                          ],
                        ),
                      )).toList(),
                    ),
                  ),
                ],
                if (widget.promptDiff.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  _buildReportSection(
                    label: '改善版プロンプト ✨',
                    labelColor: AppTheme.primaryPurple,
                    backgroundColor: AppTheme.primaryPurple.withValues(alpha: 0.05),
                    borderColor: AppTheme.primaryPurple.withValues(alpha: 0.25),
                    icon: Icons.auto_fix_high_rounded,
                    child: _buildDiffText(_parseDiff(widget.promptDiff)),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReportSection({
    required String label,
    required Color labelColor,
    required Color backgroundColor,
    required Color borderColor,
    required IconData icon,
    required Widget child,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 15, color: labelColor),
            const SizedBox(width: 5),
            Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: labelColor)),
          ],
        ),
        const SizedBox(height: 6),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: borderColor),
          ),
          child: child,
        ),
      ],
    );
  }

  List<_DiffSegment> _parseDiff(String diff) {
    final segments = <_DiffSegment>[];
    final buffer = StringBuffer();
    int i = 0;
    while (i < diff.length) {
      if (i + 1 < diff.length && diff[i] == '[' && diff[i + 1] == '-') {
        if (buffer.isNotEmpty) { segments.add(_DiffSegment(_SegmentType.keep, buffer.toString())); buffer.clear(); }
        final end = diff.indexOf('-]', i + 2);
        if (end != -1) { segments.add(_DiffSegment(_SegmentType.remove, diff.substring(i + 2, end))); i = end + 2; }
        else { buffer.write(diff[i]); i++; }
      } else if (i + 1 < diff.length && diff[i] == '{' && diff[i + 1] == '+') {
        if (buffer.isNotEmpty) { segments.add(_DiffSegment(_SegmentType.keep, buffer.toString())); buffer.clear(); }
        final end = diff.indexOf('+}', i + 2);
        if (end != -1) { segments.add(_DiffSegment(_SegmentType.add, diff.substring(i + 2, end))); i = end + 2; }
        else { buffer.write(diff[i]); i++; }
      } else { buffer.write(diff[i]); i++; }
    }
    if (buffer.isNotEmpty) segments.add(_DiffSegment(_SegmentType.keep, buffer.toString()));
    return segments;
  }

  Widget _buildDiffText(List<_DiffSegment> segments) {
    return RichText(
      text: TextSpan(
        children: segments.map((seg) {
          switch (seg.type) {
            case _SegmentType.keep:
              return TextSpan(text: seg.text, style: const TextStyle(fontSize: 13, color: AppTheme.textDark, height: 1.6));
            case _SegmentType.remove:
              return TextSpan(text: seg.text, style: TextStyle(fontSize: 13, color: Colors.grey.shade400, height: 1.6, decoration: TextDecoration.lineThrough, decorationColor: Colors.grey.shade400, decorationThickness: 2));
            case _SegmentType.add:
              return TextSpan(text: seg.text, style: const TextStyle(fontSize: 13, color: Colors.red, height: 1.6, fontWeight: FontWeight.w600));
          }
        }).toList(),
      ),
    );
  }

  // ── ホームに戻るボタン ──
  Widget _buildHomeButton() {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton.icon(
        onPressed: () {
          // TopScreenまで全画面をpop
          Navigator.of(context).popUntil((route) => route.isFirst);
        },
        icon: const Icon(Icons.home_rounded),
        label: const Text(
          'ホームに戻る',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.primaryPurple,
          foregroundColor: Colors.white,
          elevation: 4,
          shadowColor: AppTheme.primaryPurple.withValues(alpha: 0.3),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }
}

// ── スコアゲージの描画 ──
class _ScoreGaugePainter extends CustomPainter {
  final double score;
  final Color color;

  _ScoreGaugePainter({required this.score, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 10;
    const strokeWidth = 10.0;

    final bgPaint = Paint()
      ..color = Colors.grey.shade200
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -pi / 2,
      2 * pi,
      false,
      bgPaint,
    );

    final scorePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -pi / 2,
      2 * pi * score,
      false,
      scorePaint,
    );
  }

  @override
  bool shouldRepaint(covariant _ScoreGaugePainter oldDelegate) {
    return oldDelegate.score != score || oldDelegate.color != color;
  }
}

// ── 差分セグメント ──
enum _SegmentType { keep, remove, add }

class _DiffSegment {
  final _SegmentType type;
  final String text;
  const _DiffSegment(this.type, this.text);
}
