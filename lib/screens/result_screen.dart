import 'dart:math';
import 'package:flutter/material.dart';
import '../theme.dart';
import '../services/game_history_service.dart';
import 'play_screen.dart';

class ResultScreen extends StatefulWidget {
  final int level;
  final String prompt;
  final int attempt;
  final int score;
  final String feedback;
  final List<String> goodPoints;
  final List<String> improvementPoints;
  final int hintsUsed;

  const ResultScreen({
    super.key,
    required this.level,
    required this.prompt,
    this.attempt = 1,
    required this.score,
    required this.feedback,
    required this.goodPoints,
    required this.improvementPoints,
    this.hintsUsed = 0,
  });

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen>
    with TickerProviderStateMixin {
  late AnimationController _scoreAnimController;
  late Animation<double> _scoreAnimation;
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  int get _score => widget.score;
  String get _feedback => widget.feedback;
  List<String> get _goodPoints => widget.goodPoints;
  List<String> get _improvementPoints => widget.improvementPoints;

  @override
  void initState() {
    super.initState();

    _scoreAnimController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    _scoreAnimation = Tween<double>(begin: 0, end: _score.toDouble())
        .animate(CurvedAnimation(
      parent: _scoreAnimController,
      curve: Curves.easeOutCubic,
    ));

    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeIn,
    );

    // スコアアニメーション開始
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) _scoreAnimController.forward();
    });
    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted) _fadeController.forward();
    });
  }

  @override
  void dispose() {
    _scoreAnimController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  Color get _scoreColor {
    if (_score >= 80) return AppTheme.levelEasy;
    if (_score >= 50) return AppTheme.levelNormal;
    return AppTheme.levelHard;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('結果 − ${widget.attempt}回目'),
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
        child: Column(
          children: [
            // ── スコアゲージ ──
            _buildScoreGauge(),
            const SizedBox(height: 20),
            // ── フィードバック概要 ──
            FadeTransition(
              opacity: _fadeAnimation,
              child: _buildFeedbackCard(),
            ),
            const SizedBox(height: 20),
            // ── プロンプトレポート ──
            FadeTransition(
              opacity: _fadeAnimation,
              child: _buildPromptReport(),
            ),
            const SizedBox(height: 32),
            // ── もう一度挑戦ボタン ──
            FadeTransition(
              opacity: _fadeAnimation,
              child: _buildRetryButton(),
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

  // ── スコアゲージ ──
  Widget _buildScoreGauge() {
    return AnimatedBuilder(
      animation: _scoreAnimation,
      builder: (context, child) {
        final value = _scoreAnimation.value;
        return Column(
          children: [
            const SizedBox(height: 8),
            SizedBox(
              width: 180,
              height: 180,
              child: CustomPaint(
                painter: _ScoreGaugePainter(
                  score: value / 100,
                  color: _scoreColor,
                ),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${value.toInt()}',
                        style: TextStyle(
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                          color: _scoreColor,
                        ),
                      ),
                      Text(
                        '/ 100',
                        style: TextStyle(
                          fontSize: 14,
                          color: AppTheme.textLight,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: _scoreColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                _getScoreLabel(),
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: _scoreColor,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  String _getScoreLabel() {
    if (_score >= 90) return 'すばらしい！🎉';
    if (_score >= 80) return 'とても良い！✨';
    if (_score >= 60) return 'いい感じ！👍';
    if (_score >= 40) return 'もう少し！💪';
    return 'がんばろう！🔥';
  }

  // ── フィードバックカード ──
  Widget _buildFeedbackCard() {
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
              Icon(Icons.chat_bubble_outline,
                  size: 20, color: AppTheme.primaryPurple),
              const SizedBox(width: 8),
              const Text(
                'フィードバック',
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
            _feedback,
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

  // ── プロンプトレポート（元プロンプト・Good・More・改善版） ──
  Widget _buildPromptReport() {
    return Container(
      width: double.infinity,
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
          // ヘッダー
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
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryPurple,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 元のプロンプト
                _buildReportSection(
                  label: '元のプロンプト',
                  labelColor: AppTheme.textMedium,
                  backgroundColor: Colors.grey.shade50,
                  borderColor: Colors.grey.shade300,
                  icon: Icons.edit_note_rounded,
                  child: Text(
                    widget.prompt,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppTheme.textDark,
                      height: 1.6,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                // Good
                _buildReportSection(
                  label: 'Good ✅',
                  labelColor: AppTheme.levelEasy,
                  backgroundColor: AppTheme.levelEasy.withValues(alpha: 0.05),
                  borderColor: AppTheme.levelEasy.withValues(alpha: 0.25),
                  icon: Icons.check_circle_outline,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: _goodPoints.map((point) => Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('• ', style: TextStyle(color: AppTheme.levelEasy, fontSize: 13)),
                          Expanded(
                            child: Text(point, style: const TextStyle(fontSize: 13, color: AppTheme.textMedium, height: 1.4)),
                          ),
                        ],
                      ),
                    )).toList(),
                  ),
                ),
                const SizedBox(height: 12),
                // More
                _buildReportSection(
                  label: 'More 💡',
                  labelColor: Colors.orange.shade700,
                  backgroundColor: Colors.orange.withValues(alpha: 0.05),
                  borderColor: Colors.orange.withValues(alpha: 0.25),
                  icon: Icons.tips_and_updates_outlined,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: _improvementPoints.map((point) => Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('• ', style: TextStyle(color: Colors.orange.shade700, fontSize: 13)),
                          Expanded(
                            child: Text(point, style: const TextStyle(fontSize: 13, color: AppTheme.textMedium, height: 1.4)),
                          ),
                        ],
                      ),
                    )).toList(),
                  ),
                ),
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
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: labelColor,
              ),
            ),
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

  // ── もう一度挑戦ボタン ──
  Widget _buildRetryButton() {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton.icon(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => PlayScreen(
                level: widget.level,
                attempt: 2,
                firstPrompt: widget.prompt,
                firstScore: widget.score,
                firstFeedback: widget.feedback,
                firstGoodPoints: widget.goodPoints,
                firstImprovementPoints: widget.improvementPoints,
                firstHintsUsed: widget.hintsUsed,
              ),
            ),
          );
        },
        icon: const Icon(Icons.refresh_rounded),
        label: const Text(
          'もう一度挑戦する',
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

  // ── ホームに戻るボタン ──
  Widget _buildHomeButton() {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: OutlinedButton.icon(
        onPressed: () {
          GameHistoryService().saveGameHistory(GameHistoryData(
            level: widget.level,
            attempts: 1,
            firstPrompt: widget.prompt,
            firstScore: widget.score,
            firstFeedback: widget.feedback,
            firstGoodPoints: widget.goodPoints,
            firstImprovementPoints: widget.improvementPoints,
            bestScore: widget.score,
            hintsUsed: widget.hintsUsed,
          ));
          Navigator.of(context).popUntil((route) => route.isFirst);
        },
        icon: const Icon(Icons.home_rounded),
        label: const Text(
          'ホームに戻る',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
        style: OutlinedButton.styleFrom(
          foregroundColor: AppTheme.textMedium,
          side: BorderSide(color: Colors.grey.shade300, width: 1.5),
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
  final double score; // 0.0 〜 1.0
  final Color color;

  _ScoreGaugePainter({required this.score, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 12;
    const strokeWidth = 12.0;

    // 背景リング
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

    // スコアリング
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

