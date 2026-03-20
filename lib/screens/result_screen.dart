import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme.dart';
import '../services/game_history_service.dart';
import '../widgets/html_preview.dart';
import 'play_screen.dart';

const _fbBg = Color(0xFF0A0A1A);
const _fbPanelBg = Color(0xFF080818);
const _fbCyan = Color(0xFF00BFFF);
const _fbPurple = Color(0xFFAA44FF);

class ResultScreen extends StatefulWidget {
  final int level;
  final String prompt;
  final int attempt;
  final int score;
  final String feedback;
  final List<String> goodPoints;
  final List<String> improvementPoints;
  final int hintsUsed;
  final String targetHtml;
  final String generatedHtml;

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
    this.targetHtml = '',
    this.generatedHtml = '',
  });

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _scoreAnimController;
  late Animation<double> _scoreAnimation;

  int get _score => widget.score;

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
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) _scoreAnimController.forward();
    });
  }

  @override
  void dispose() {
    _scoreAnimController.dispose();
    super.dispose();
  }

  Color get _scoreColor {
    if (_score >= 80) return AppTheme.levelEasy;
    if (_score >= 50) return AppTheme.levelNormal;
    return AppTheme.levelHard;
  }

  String get _scoreLabel {
    if (_score >= 90) return 'すばらしい！';
    if (_score >= 80) return 'とても良い！';
    if (_score >= 60) return 'いい感じ！';
    if (_score >= 40) return 'もう少し！';
    return 'がんばろう！';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _fbBg,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            const Divider(color: Color(0xFF2A2A4A), height: 1, thickness: 1),
            _buildScoreStrip(),
            const Divider(color: Color(0xFF2A2A4A), height: 1, thickness: 1),
            Expanded(child: _buildMainContent()),
            const Divider(color: Color(0xFF2A2A4A), height: 1, thickness: 1),
            _buildBottomButtons(),
          ],
        ),
      ),
    );
  }

  // ── ヘッダー ──
  Widget _buildHeader() {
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
            'FB結果 − ${widget.attempt}回目',
            style: GoogleFonts.dotGothic16(fontSize: 18, color: _fbCyan),
          ),
          const Spacer(),
          Text(
            _scoreLabel,
            style: GoogleFonts.dotGothic16(fontSize: 12, color: _scoreColor),
          ),
        ],
      ),
    );
  }

  // ── スコアストリップ ──
  Widget _buildScoreStrip() {
    return AnimatedBuilder(
      animation: _scoreAnimation,
      builder: (context, _) {
        final value = _scoreAnimation.value;
        return Container(
          color: _fbPanelBg,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Row(
            children: [
              SizedBox(
                width: 64,
                height: 64,
                child: CustomPaint(
                  painter: _ScoreGaugePainter(score: value / 100, color: _scoreColor),
                  child: Center(
                    child: Text(
                      '${value.toInt()}',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: _scoreColor,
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
                      style: GoogleFonts.dotGothic16(fontSize: 10, color: Colors.white38),
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(2),
                      child: LinearProgressIndicator(
                        value: value / 100,
                        backgroundColor: const Color(0xFF2A2A4A),
                        color: _scoreColor,
                        minHeight: 6,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Text(
                _scoreLabel,
                style: GoogleFonts.dotGothic16(
                  fontSize: 13,
                  color: _scoreColor,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ── メインコンテンツ（4パネル） ──
  Widget _buildMainContent() {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth > 700) {
          return _buildWideLayout(constraints);
        } else {
          return _buildNarrowLayout();
        }
      },
    );
  }

  // ── 広い画面: 左右2列 ──
  Widget _buildWideLayout(BoxConstraints constraints) {
    final leftWidth = constraints.maxWidth * 0.42;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 左: HTML プレビュー2枚
        SizedBox(
          width: leftWidth,
          child: Column(
            children: [
              Expanded(
                child: _buildPreviewPanel(
                  title: 'あなたのプロダクト',
                  color: _fbPurple,
                  html: widget.generatedHtml,
                  viewId: 'result_gen_${widget.level}',
                ),
              ),
              Container(height: 1, color: const Color(0xFF2A2A4A)),
              Expanded(
                child: _buildPreviewPanel(
                  title: '目標プロダクト',
                  color: _fbCyan,
                  html: widget.targetHtml,
                  viewId: 'result_tgt_${widget.level}',
                ),
              ),
            ],
          ),
        ),
        Container(width: 1, color: const Color(0xFF2A2A4A)),
        // 右: プロンプト + フィードバック
        Expanded(
          child: Column(
            children: [
              Expanded(child: _buildPromptPanel()),
              Container(height: 1, color: const Color(0xFF2A2A4A)),
              Expanded(child: _buildFeedbackPanel()),
            ],
          ),
        ),
      ],
    );
  }

  // ── 狭い画面: 縦スクロール ──
  Widget _buildNarrowLayout() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          AspectRatio(
            aspectRatio: 500 / 600,
            child: _buildPreviewPanel(
              title: 'あなたのプロダクト',
              color: _fbPurple,
              html: widget.generatedHtml,
              viewId: 'result_gen_m_${widget.level}',
            ),
          ),
          const SizedBox(height: 8),
          AspectRatio(
            aspectRatio: 500 / 600,
            child: _buildPreviewPanel(
              title: '目標プロダクト',
              color: _fbCyan,
              html: widget.targetHtml,
              viewId: 'result_tgt_m_${widget.level}',
            ),
          ),
          const SizedBox(height: 8),
          _buildPromptCard(),
          const SizedBox(height: 8),
          _buildFeedbackCard(),
        ],
      ),
    );
  }

  // ── HTML プレビューパネル ──
  Widget _buildPreviewPanel({
    required String title,
    required Color color,
    required String html,
    required String viewId,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: _fbPanelBg,
        border: Border.all(color: color.withValues(alpha: 0.35), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: Text(title, style: GoogleFonts.dotGothic16(fontSize: 10, color: color)),
          ),
          Expanded(
            child: ClipRect(
              child: html.isEmpty
                  ? Center(
                      child: Text(
                        'データなし',
                        style: GoogleFonts.dotGothic16(fontSize: 12, color: Colors.white30),
                      ),
                    )
                  : HtmlPreview(
                      htmlContent: html,
                      viewId: viewId,
                      interactive: false,
                    ),
            ),
          ),
        ],
      ),
    );
  }

  // ── プロンプトパネル（Expanded用） ──
  Widget _buildPromptPanel() {
    return Container(
      color: _fbPanelBg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Text(
              'あなたのプロンプト',
              style: GoogleFonts.dotGothic16(fontSize: 10, color: _fbPurple),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _fbPurple.withValues(alpha: 0.06),
                  border: Border.all(color: _fbPurple.withValues(alpha: 0.2)),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  widget.prompt,
                  style: GoogleFonts.dotGothic16(
                    fontSize: 13,
                    color: Colors.white,
                    height: 1.6,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── フィードバックパネル（Expanded用） ──
  Widget _buildFeedbackPanel() {
    return Container(
      color: _fbPanelBg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                Text('Good ✅', style: GoogleFonts.dotGothic16(fontSize: 10, color: AppTheme.levelEasy)),
                const SizedBox(width: 16),
                Text('More 💡', style: GoogleFonts.dotGothic16(fontSize: 10, color: Colors.orange)),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (widget.goodPoints.isNotEmpty) ...[
                    _buildPointsSection('Good ✅', AppTheme.levelEasy, widget.goodPoints),
                    const SizedBox(height: 8),
                  ],
                  if (widget.improvementPoints.isNotEmpty)
                    _buildPointsSection('More 💡', Colors.orange, widget.improvementPoints),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── プロンプトカード（モバイル用） ──
  Widget _buildPromptCard() {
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
          Text('あなたのプロンプト', style: GoogleFonts.dotGothic16(fontSize: 10, color: _fbPurple)),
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
              widget.prompt,
              style: GoogleFonts.dotGothic16(fontSize: 13, color: Colors.white, height: 1.6),
            ),
          ),
        ],
      ),
    );
  }

  // ── フィードバックカード（モバイル用） ──
  Widget _buildFeedbackCard() {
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
          if (widget.goodPoints.isNotEmpty) ...[
            _buildPointsSection('Good ✅', AppTheme.levelEasy, widget.goodPoints),
            const SizedBox(height: 8),
          ],
          if (widget.improvementPoints.isNotEmpty)
            _buildPointsSection('More 💡', Colors.orange, widget.improvementPoints),
        ],
      ),
    );
  }

  // ── ポイントリスト共通 ──
  Widget _buildPointsSection(String label, Color color, List<String> points) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: GoogleFonts.dotGothic16(fontSize: 11, color: color)),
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
                          Text('• ', style: GoogleFonts.dotGothic16(fontSize: 11, color: color)),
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

  // ── ボトムボタン ──
  Widget _buildBottomButtons() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
      child: Row(
        children: [
          Expanded(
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
              icon: const Icon(Icons.home_rounded, size: 16),
              label: Text('ホーム', style: GoogleFonts.dotGothic16(fontSize: 13)),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white54,
                side: const BorderSide(color: Color(0xFF2A2A4A)),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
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
              icon: const Icon(Icons.refresh_rounded, size: 16),
              label: Text('もう一度挑戦', style: GoogleFonts.dotGothic16(fontSize: 13)),
              style: ElevatedButton.styleFrom(
                backgroundColor: _fbPurple,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── スコアゲージ描画 ──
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
