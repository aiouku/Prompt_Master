import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme.dart';
import '../services/game_history_service.dart';

const _fbBg = Color(0xFF0A0A1A);
const _fbPanelBg = Color(0xFF080818);
const _fbCyan = Color(0xFF00BFFF);
const _fbPurple = Color(0xFFAA44FF);

class HistoryDetailScreen extends StatelessWidget {
  final GameHistoryData data;

  const HistoryDetailScreen({super.key, required this.data});

  Color _scoreColor(int score) {
    if (score >= 80) return AppTheme.levelEasy;
    if (score >= 50) return AppTheme.levelNormal;
    return AppTheme.levelHard;
  }

  String _scoreLabel(int score) {
    if (score >= 90) return 'すばらしい！';
    if (score >= 80) return 'とても良い！';
    if (score >= 60) return 'いい感じ！';
    if (score >= 40) return 'もう少し！';
    return 'がんばろう！';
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
      backgroundColor: _fbBg,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),
            const Divider(
                color: Color(0xFF2A2A4A), height: 1, thickness: 1),
            if (isTwoAttempts)
              _buildScoreComparisonStrip()
            else
              _buildScoreStrip(data.firstScore),
            const Divider(
                color: Color(0xFF2A2A4A), height: 1, thickness: 1),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    _buildInfoChips(),
                    if (isTwoAttempts) ...[
                      const SizedBox(height: 12),
                      _buildImprovementBanner(),
                    ],
                    const SizedBox(height: 12),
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
                      const SizedBox(height: 12),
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
            ),
          ],
        ),
      ),
    );
  }

  // ── ヘッダー (result_screen style) ──
  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: const Icon(Icons.close, size: 20, color: Colors.white54),
          ),
          const SizedBox(width: 12),
          Text(
            _levelName(data.level),
            style: GoogleFonts.dotGothic16(fontSize: 18, color: _fbCyan),
          ),
          const Spacer(),
        ],
      ),
    );
  }

  // ── スコアストリップ (single) ──
  Widget _buildScoreStrip(int score) {
    return Container(
      color: _fbPanelBg,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        children: [
          SizedBox(
            width: 64,
            height: 64,
            child: CustomPaint(
              painter: _ScoreGaugePainter(
                  score: score / 100, color: _scoreColor(score)),
              child: Center(
                child: Text(
                  '$score',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: _scoreColor(score),
                    fontFamily: 'monospace',
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '/ 100点',
                  style: GoogleFonts.dotGothic16(
                      fontSize: 10, color: Colors.white38),
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(2),
                  child: LinearProgressIndicator(
                    value: score / 100,
                    backgroundColor: const Color(0xFF2A2A4A),
                    color: _scoreColor(score),
                    minHeight: 6,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Text(
            _scoreLabel(score),
            style: GoogleFonts.dotGothic16(
              fontSize: 13,
              color: _scoreColor(score),
            ),
          ),
        ],
      ),
    );
  }

  // ── スコアストリップ (comparison for 2 attempts) ──
  Widget _buildScoreComparisonStrip() {
    return Container(
      color: _fbPanelBg,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        children: [
          // 1回目ゲージ
          _buildMiniGaugeStrip('1回目', data.firstScore),
          const SizedBox(width: 12),
          Column(
            children: [
              Icon(Icons.arrow_forward_rounded,
                  size: 20, color: _fbPurple),
              const SizedBox(height: 2),
              Text(
                data.secondScore! >= data.firstScore ? 'UP!' : 'DOWN',
                style: GoogleFonts.dotGothic16(
                  fontSize: 10,
                  color: data.secondScore! >= data.firstScore
                      ? AppTheme.levelEasy
                      : AppTheme.levelHard,
                ),
              ),
            ],
          ),
          const SizedBox(width: 12),
          // 2回目ゲージ
          _buildMiniGaugeStrip('2回目', data.secondScore!),
        ],
      ),
    );
  }

  Widget _buildMiniGaugeStrip(String label, int score) {
    return Expanded(
      child: Row(
        children: [
          SizedBox(
            width: 48,
            height: 48,
            child: CustomPaint(
              painter: _ScoreGaugePainter(
                  score: score / 100, color: _scoreColor(score)),
              child: Center(
                child: Text(
                  '$score',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: _scoreColor(score),
                    fontFamily: 'monospace',
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: GoogleFonts.dotGothic16(
                      fontSize: 10, color: Colors.white38),
                ),
                const SizedBox(height: 4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(2),
                  child: LinearProgressIndicator(
                    value: score / 100,
                    backgroundColor: const Color(0xFF2A2A4A),
                    color: _scoreColor(score),
                    minHeight: 4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── 改善バナー ──
  Widget _buildImprovementBanner() {
    final diff = data.scoreDelta ?? (data.secondScore! - data.firstScore);
    final isImproved = diff > 0;
    final color = isImproved ? AppTheme.levelEasy : AppTheme.levelHard;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(4),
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
            style: GoogleFonts.dotGothic16(
              fontSize: 16,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  // ── 情報チップ ──
  Widget _buildInfoChips() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildInfoChip(Icons.lightbulb_outline, 'ヒント: ${data.hintsUsed}回'),
          const SizedBox(width: 12),
          _buildInfoChip(Icons.replay, '挑戦: ${data.attempts}回'),
        ],
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: _fbPurple.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: _fbPurple),
          const SizedBox(width: 6),
          Text(
            label,
            style: GoogleFonts.dotGothic16(
              fontSize: 13,
              color: _fbPurple,
            ),
          ),
        ],
      ),
    );
  }

  // ── 各回のセクション ──
  Widget _buildAttemptSection({
    required String label,
    required String prompt,
    required int score,
    required List<String> goodPoints,
    required List<String> improvementPoints,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ラベル
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(
            '$label ($score点)',
            style: GoogleFonts.dotGothic16(
              fontSize: 13,
              color: _scoreColor(score),
            ),
          ),
        ),
        // プロンプトカード
        _buildPromptCard(prompt),
        if (goodPoints.isNotEmpty || improvementPoints.isNotEmpty) ...[
          const SizedBox(height: 8),
          _buildFeedbackCard(goodPoints, improvementPoints),
        ],
      ],
    );
  }

  // ── プロンプトカード (result_screen style) ──
  Widget _buildPromptCard(String prompt) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _fbPanelBg,
        border: Border.all(color: _fbPurple.withValues(alpha: 0.35)),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('あなたのプロンプト',
              style:
                  GoogleFonts.dotGothic16(fontSize: 10, color: _fbPurple)),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: _fbPurple.withValues(alpha: 0.06),
              border: Border.all(color: _fbPurple.withValues(alpha: 0.2)),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              prompt,
              style: GoogleFonts.dotGothic16(
                fontSize: 13,
                color: Colors.white,
                height: 1.6,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── フィードバックカード (result_screen style) ──
  Widget _buildFeedbackCard(
      List<String> goodPoints, List<String> improvementPoints) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _fbPanelBg,
        border: Border.all(color: const Color(0xFF2A2A4A)),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (goodPoints.isNotEmpty) ...[
            _buildPointsSection(
                'Good ✅', AppTheme.levelEasy, goodPoints),
            const SizedBox(height: 8),
          ],
          if (improvementPoints.isNotEmpty)
            _buildPointsSection(
                'More 💡', Colors.orange, improvementPoints),
        ],
      ),
    );
  }

  // ── ポイントリスト (result_screen style) ──
  Widget _buildPointsSection(
      String label, Color color, List<String> points) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: GoogleFonts.dotGothic16(fontSize: 11, color: color)),
        const SizedBox(height: 4),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.05),
            border: Border.all(color: color.withValues(alpha: 0.2)),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: points
                .map((p) => Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('• ',
                              style: GoogleFonts.dotGothic16(
                                  fontSize: 11, color: color)),
                          Expanded(
                            child: Text(
                              p,
                              style: GoogleFonts.dotGothic16(
                                fontSize: 11,
                                color: Colors.white70,
                                height: 1.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ))
                .toList(),
          ),
        ),
      ],
    );
  }
}

// ── スコアゲージ描画 (result_screen style) ──
class _ScoreGaugePainter extends CustomPainter {
  final double score;
  final Color color;

  _ScoreGaugePainter({required this.score, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 6;
    const strokeWidth = 6.0;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -pi / 2,
      2 * pi,
      false,
      Paint()
        ..color = const Color(0xFF2A2A4A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -pi / 2,
      2 * pi * score,
      false,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _ScoreGaugePainter old) =>
      old.score != score || old.color != color;
}
