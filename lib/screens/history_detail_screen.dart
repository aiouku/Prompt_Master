import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme.dart';
import '../services/game_history_service.dart';

class HistoryDetailScreen extends StatelessWidget {
  final GameHistoryData data;

  const HistoryDetailScreen({super.key, required this.data});

  Color _scoreColor(int score) {
    if (score >= 80) return AppTheme.levelEasy;
    if (score >= 50) return AppTheme.levelNormal;
    return AppTheme.levelHard;
  }

  String _levelName(int level) {
    switch (level) {
      case 1:
        return 'レベル1 (かんたん)';
      case 2:
        return 'レベル2 (ふつう)';
      case 3:
        return 'レベル3 (むずかしい)';
      default:
        return 'レベル$level';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isTwoAttempts = data.attempts >= 2 && data.secondPrompt != null;

    return Scaffold(
      backgroundColor: AppTheme.darkBg,
      appBar: AppBar(
        backgroundColor: AppTheme.darkBg,
        foregroundColor: Colors.white,
        title: Text(
          _levelName(data.level),
          style: GoogleFonts.dotGothic16(color: Colors.white),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
        child: Column(
          children: [
            const SizedBox(height: 8),
            if (isTwoAttempts) _buildScoreComparison() else _buildSingleScore(),
            if (isTwoAttempts) ...[
              const SizedBox(height: 20),
              _buildImprovementBanner(),
            ],
            const SizedBox(height: 24),
            _buildInfoRow(),
            const SizedBox(height: 20),
            // 1回目
            _buildAttemptSection(
              label: isTwoAttempts ? '1回目' : 'プレイ結果',
              prompt: data.firstPrompt,
              score: data.firstScore,
              goodPoints: data.firstGoodPoints,
              improvementPoints: data.firstImprovementPoints,
            ),
            // 2回目
            if (isTwoAttempts) ...[
              const SizedBox(height: 16),
              _buildAttemptSection(
                label: '2回目',
                prompt: data.secondPrompt!,
                score: data.secondScore!,
                goodPoints: data.secondGoodPoints ?? [],
                improvementPoints: data.secondImprovementPoints ?? [],
              ),
            ],
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildSingleScore() {
    return Column(
      children: [
        SizedBox(
          width: 160,
          height: 160,
          child: CustomPaint(
            painter: _ScoreGaugePainter(
              score: data.firstScore / 100,
              color: _scoreColor(data.firstScore),
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${data.firstScore}',
                    style: TextStyle(
                      fontSize: 42,
                      fontWeight: FontWeight.bold,
                      color: _scoreColor(data.firstScore),
                    ),
                  ),
                  Text(
                    '/ 100',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.white38,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildScoreComparison() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildMiniGauge('1回目', data.firstScore),
        Column(
          children: [
            Icon(Icons.arrow_forward_rounded,
                size: 28, color: AppTheme.accentPurple),
            const SizedBox(height: 4),
            Text(
              data.secondScore! >= data.firstScore ? 'UP!' : 'DOWN',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: data.secondScore! >= data.firstScore
                    ? AppTheme.levelEasy
                    : AppTheme.levelHard,
              ),
            ),
          ],
        ),
        _buildMiniGauge('2回目', data.secondScore!),
      ],
    );
  }

  Widget _buildMiniGauge(String label, int score) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Colors.white54,
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: 110,
          height: 110,
          child: CustomPaint(
            painter: _ScoreGaugePainter(
              score: score / 100,
              color: _scoreColor(score),
            ),
            child: Center(
              child: Text(
                '$score',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: _scoreColor(score),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildImprovementBanner() {
    final diff = data.scoreDelta ?? (data.secondScore! - data.firstScore);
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

  Widget _buildInfoRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildInfoChip(Icons.lightbulb_outline, 'ヒント: ${data.hintsUsed}回'),
        const SizedBox(width: 12),
        _buildInfoChip(Icons.replay, '挑戦: ${data.attempts}回'),
      ],
    );
  }

  Widget _buildInfoChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.accentPurple.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppTheme.accentPurple),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppTheme.accentPurple,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAttemptSection({
    required String label,
    required String prompt,
    required int score,
    required List<String> goodPoints,
    required List<String> improvementPoints,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.darkCardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.accentPurple.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ヘッダー
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: _scoreColor(score).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '$label ($score点)',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: _scoreColor(score),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // プロンプト
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.darkBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.edit_note,
                        size: 16, color: AppTheme.accentPurple),
                    const SizedBox(width: 6),
                    Text(
                      'プロンプト',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.accentPurple,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  prompt,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.white70,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
          if (goodPoints.isNotEmpty) ...[
            const SizedBox(height: 12),
            _buildPointsList(
              title: '良かった点',
              icon: Icons.check_circle_outline,
              color: AppTheme.levelEasy,
              points: goodPoints,
            ),
          ],
          if (improvementPoints.isNotEmpty) ...[
            const SizedBox(height: 10),
            _buildPointsList(
              title: '改善ポイント',
              icon: Icons.tips_and_updates_outlined,
              color: AppTheme.rankingColor,
              points: improvementPoints,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPointsList({
    required String title,
    required IconData icon,
    required Color color,
    required List<String> points,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 6),
            Text(
              title,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ...points.map((point) => Padding(
              padding: const EdgeInsets.only(bottom: 4, left: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('• ', style: TextStyle(fontSize: 13, color: color)),
                  Expanded(
                    child: Text(
                      point,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.white60,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            )),
      ],
    );
  }
}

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
      ..color = Colors.white.withValues(alpha: 0.1)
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
