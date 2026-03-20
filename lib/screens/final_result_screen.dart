import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme.dart';
import '../services/firestore_service.dart';
import '../services/game_history_service.dart';
import '../widgets/html_preview.dart';

const _fbBg = Color(0xFF0A0A1A);
const _fbPanelBg = Color(0xFF080818);
const _fbCyan = Color(0xFF00BFFF);
const _fbPurple = Color(0xFFAA44FF);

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
  final String targetHtml;
  final String generatedHtml;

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
    this.targetHtml = '',
    this.generatedHtml = '',
  });

  @override
  State<FinalResultScreen> createState() => _FinalResultScreenState();
}

class _FinalResultScreenState extends State<FinalResultScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _scoreAnimController;
  late Animation<double> _score1Animation;
  late Animation<double> _score2Animation;
  bool _rankingRegistered = false;
  final _firestoreService = FirestoreService();

  late final int _firstScore;
  late final int _secondScore;

  @override
  void initState() {
    super.initState();
    _firstScore = widget.firstScore;
    _secondScore = widget.secondScore;

    // ゲーム履歴保存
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
    _score1Animation = Tween<double>(begin: 0, end: _firstScore.toDouble()).animate(
      CurvedAnimation(
        parent: _scoreAnimController,
        curve: const Interval(0.0, 0.5, curve: Curves.easeOutCubic),
      ),
    );
    _score2Animation = Tween<double>(begin: 0, end: _secondScore.toDouble()).animate(
      CurvedAnimation(
        parent: _scoreAnimController,
        curve: const Interval(0.4, 1.0, curve: Curves.easeOutCubic),
      ),
    );

    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) _scoreAnimController.forward();
    });
  }

  @override
  void dispose() {
    _scoreAnimController.dispose();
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
            '最終結果',
            style: GoogleFonts.dotGothic16(fontSize: 18, color: _fbCyan),
          ),
          const Spacer(),
        ],
      ),
    );
  }

  // ── スコアストリップ（1回目→2回目比較） ──
  Widget _buildScoreStrip() {
    return AnimatedBuilder(
      animation: _scoreAnimController,
      builder: (context, _) {
        final v1 = _score1Animation.value;
        final v2 = _score2Animation.value;
        final c1 = _colorForScore(_firstScore);
        final c2 = _colorForScore(_secondScore);
        return Container(
          color: _fbPanelBg,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Row(
            children: [
              _buildMiniGauge('1回目', v1, c1),
              const SizedBox(width: 12),
              Icon(
                Icons.arrow_forward_rounded,
                size: 20,
                color: Colors.white24,
              ),
              const SizedBox(width: 12),
              _buildMiniGauge('2回目', v2, c2),
              const Spacer(),
              _buildDiffBadge(),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMiniGauge(String label, double value, Color color) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 52,
          height: 52,
          child: CustomPaint(
            painter: _ScoreGaugePainter(score: value / 100, color: color),
            child: Center(
              child: Text(
                '${value.toInt()}',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: color,
                  fontFamily: 'monospace',
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 2),
        Text(label, style: GoogleFonts.dotGothic16(fontSize: 9, color: Colors.white38)),
      ],
    );
  }

  // ── 差分バッジ ──
  Widget _buildDiffBadge() {
    final diff = _secondScore - _firstScore;
    final isUp = diff > 0;
    final isFlat = diff == 0;
    final color = isUp ? AppTheme.levelEasy : (isFlat ? Colors.white38 : AppTheme.levelHard);
    final label = isUp ? '+$diff pt' : (isFlat ? '±0 pt' : '$diff pt');
    final icon = isUp ? Icons.arrow_upward_rounded : (isFlat ? Icons.remove_rounded : Icons.arrow_downward_rounded);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.6), width: 1.5),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(height: 4),
          Text(
            label,
            style: GoogleFonts.dotGothic16(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            '差分',
            style: GoogleFonts.dotGothic16(fontSize: 9, color: color.withValues(alpha: 0.7)),
          ),
        ],
      ),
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
                  title: 'あなたのプロダクト（2回目）',
                  color: _fbPurple,
                  html: widget.generatedHtml,
                  viewId: 'final_gen_${widget.level}',
                ),
              ),
              Container(height: 1, color: const Color(0xFF2A2A4A)),
              Expanded(
                child: _buildPreviewPanel(
                  title: '目標プロダクト',
                  color: _fbCyan,
                  html: widget.targetHtml,
                  viewId: 'final_tgt_${widget.level}',
                ),
              ),
            ],
          ),
        ),
        Container(width: 1, color: const Color(0xFF2A2A4A)),
        // 右: プロンプト + 改善レポート
        Expanded(
          child: Column(
            children: [
              Expanded(child: _buildPromptPanel()),
              Container(height: 1, color: const Color(0xFF2A2A4A)),
              Expanded(child: _buildReportPanel()),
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
              title: 'あなたのプロダクト（2回目）',
              color: _fbPurple,
              html: widget.generatedHtml,
              viewId: 'final_gen_m_${widget.level}',
            ),
          ),
          const SizedBox(height: 8),
          AspectRatio(
            aspectRatio: 500 / 600,
            child: _buildPreviewPanel(
              title: '目標プロダクト',
              color: _fbCyan,
              html: widget.targetHtml,
              viewId: 'final_tgt_m_${widget.level}',
            ),
          ),
          const SizedBox(height: 8),
          _buildPromptCard(),
          const SizedBox(height: 8),
          _buildReportCard(),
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
                    ),
            ),
          ),
        ],
      ),
    );
  }

  // ── プロンプトパネル（Expanded用）: 1回目と2回目を比較 ──
  Widget _buildPromptPanel() {
    return Container(
      color: _fbPanelBg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Text(
              'プロンプト比較',
              style: GoogleFonts.dotGothic16(fontSize: 12, color: _fbPurple),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildPromptBox('1回目', widget.firstPrompt, Colors.white38),
                  const SizedBox(height: 6),
                  _buildPromptBox('2回目', widget.secondPrompt, _fbPurple),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPromptBox(String label, String prompt, Color accentColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: GoogleFonts.dotGothic16(fontSize: 11, color: accentColor)),
        const SizedBox(height: 4),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: accentColor.withValues(alpha: 0.06),
            border: Border.all(color: accentColor.withValues(alpha: 0.2)),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            prompt,
            style: GoogleFonts.dotGothic16(
              fontSize: 14,
              color: Colors.white,
              height: 1.5,
            ),
          ),
        ),
      ],
    );
  }

  // ── 改善レポートパネル（Expanded用）: 2回目はdiff表示 ──
  Widget _buildReportPanel() {
    return Container(
      color: _fbPanelBg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Text(
              'プロンプト校正レポート',
              style: GoogleFonts.dotGothic16(fontSize: 12, color: _fbCyan),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: _buildReportContent(),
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
          Text('プロンプト比較', style: GoogleFonts.dotGothic16(fontSize: 10, color: _fbPurple)),
          const SizedBox(height: 8),
          _buildPromptBox('1回目', widget.firstPrompt, Colors.white38),
          const SizedBox(height: 6),
          _buildPromptBox('2回目', widget.secondPrompt, _fbPurple),
        ],
      ),
    );
  }

  // ── 改善レポートカード（モバイル用） ──
  Widget _buildReportCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _fbPanelBg,
        border: Border.all(color: _fbCyan.withValues(alpha: 0.35)),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'プロンプト校正レポート',
            style: GoogleFonts.dotGothic16(fontSize: 10, color: _fbCyan),
          ),
          const SizedBox(height: 8),
          _buildReportContent(),
        ],
      ),
    );
  }

  Widget _buildReportContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 改善版プロンプト diff
        if (widget.promptDiff.isNotEmpty) ...[
          _buildSectionLabel('改善版プロンプト ✨', _fbPurple),
          const SizedBox(height: 4),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: _fbPurple.withValues(alpha: 0.05),
              border: Border.all(color: _fbPurple.withValues(alpha: 0.2)),
              borderRadius: BorderRadius.circular(4),
            ),
            child: _buildDiffText(_parseDiff(widget.promptDiff)),
          ),
          const SizedBox(height: 10),
        ],
        // Good
        if (widget.secondGoodPoints.isNotEmpty) ...[
          _buildPointsSection('Good ✅', AppTheme.levelEasy, widget.secondGoodPoints),
          const SizedBox(height: 8),
        ],
        // More
        if (widget.secondImprovementPoints.isNotEmpty)
          _buildPointsSection('More 💡', Colors.orange, widget.secondImprovementPoints),
      ],
    );
  }

  Widget _buildSectionLabel(String label, Color color) {
    return Text(label, style: GoogleFonts.dotGothic16(fontSize: 13, color: color));
  }

  Widget _buildPointsSection(String label, Color color, List<String> points) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: GoogleFonts.dotGothic16(fontSize: 13, color: color)),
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
                          Text('• ', style: GoogleFonts.dotGothic16(fontSize: 13, color: color)),
                          Expanded(
                            child: Text(
                              p,
                              style: GoogleFonts.dotGothic16(
                                fontSize: 13,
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

  // ── インライン差分テキスト ──
  List<_DiffSegment> _parseDiff(String diff) {
    final segments = <_DiffSegment>[];
    final buffer = StringBuffer();
    int i = 0;
    while (i < diff.length) {
      if (i + 1 < diff.length && diff[i] == '[' && diff[i + 1] == '-') {
        if (buffer.isNotEmpty) {
          segments.add(_DiffSegment(_SegmentType.keep, buffer.toString()));
          buffer.clear();
        }
        final end = diff.indexOf('-]', i + 2);
        if (end != -1) {
          segments.add(_DiffSegment(_SegmentType.remove, diff.substring(i + 2, end)));
          i = end + 2;
        } else {
          buffer.write(diff[i]);
          i++;
        }
      } else if (i + 1 < diff.length && diff[i] == '{' && diff[i + 1] == '+') {
        if (buffer.isNotEmpty) {
          segments.add(_DiffSegment(_SegmentType.keep, buffer.toString()));
          buffer.clear();
        }
        final end = diff.indexOf('+}', i + 2);
        if (end != -1) {
          segments.add(_DiffSegment(_SegmentType.add, diff.substring(i + 2, end)));
          i = end + 2;
        } else {
          buffer.write(diff[i]);
          i++;
        }
      } else {
        buffer.write(diff[i]);
        i++;
      }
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
              return TextSpan(
                text: seg.text,
                style: GoogleFonts.dotGothic16(
                  fontSize: 12,
                  color: Colors.white,
                  height: 1.6,
                ),
              );
            case _SegmentType.remove:
              return TextSpan(
                text: seg.text,
                style: GoogleFonts.dotGothic16(
                  fontSize: 12,
                  color: Colors.white30,
                  height: 1.6,
                  decoration: TextDecoration.lineThrough,
                  decorationColor: Colors.white30,
                  decorationThickness: 2,
                ),
              );
            case _SegmentType.add:
              return TextSpan(
                text: seg.text,
                style: GoogleFonts.dotGothic16(
                  fontSize: 12,
                  color: Colors.redAccent,
                  height: 1.6,
                  fontWeight: FontWeight.bold,
                ),
              );
          }
        }).toList(),
      ),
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
            child: _rankingRegistered
                ? Container(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      color: AppTheme.levelEasy.withValues(alpha: 0.1),
                      border: Border.all(color: AppTheme.levelEasy.withValues(alpha: 0.3)),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.check_circle_outline, color: AppTheme.levelEasy, size: 16),
                        const SizedBox(width: 6),
                        Text(
                          'ランキング登録済み',
                          style: GoogleFonts.dotGothic16(fontSize: 12, color: AppTheme.levelEasy),
                        ),
                      ],
                    ),
                  )
                : ElevatedButton.icon(
                    onPressed: _showNameInputDialog,
                    icon: const Icon(Icons.emoji_events, size: 16),
                    label: Text('ランキングに登録', style: GoogleFonts.dotGothic16(fontSize: 13)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.rankingColor,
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
            setDialogState(() { isLoading = true; errorMessage = null; });
            try {
              await _firestoreService.addRanking(
                name: input,
                score: _secondScore,
                level: widget.level,
              );
              if (dialogContext.mounted) Navigator.pop(dialogContext, input);
            } catch (e) {
              setDialogState(() { isLoading = false; errorMessage = '登録に失敗しました\n$e'; });
            }
          }

          return AlertDialog(
            backgroundColor: const Color(0xFF0F0F2A),
            title: Text('名前を入力', style: GoogleFonts.dotGothic16(color: Colors.white)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: controller,
                  autofocus: true,
                  maxLength: 20,
                  enabled: !isLoading,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: 'ニックネーム',
                    hintStyle: const TextStyle(color: Colors.white38),
                    filled: true,
                    fillColor: const Color(0xFF0F0F2A),
                    counterStyle: const TextStyle(color: Colors.white38),
                    enabledBorder: const OutlineInputBorder(
                      borderSide: BorderSide(color: Color(0xFF2A2A4A)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: _fbCyan),
                    ),
                  ),
                  onSubmitted: (_) => onSubmit(),
                ),
                if (errorMessage != null) ...[
                  const SizedBox(height: 8),
                  Text(errorMessage!, style: const TextStyle(color: AppTheme.levelHard, fontSize: 13)),
                ],
              ],
            ),
            actions: [
              TextButton(
                onPressed: isLoading ? null : () => Navigator.pop(dialogContext),
                child: Text('キャンセル', style: GoogleFonts.dotGothic16(color: Colors.white54)),
              ),
              ElevatedButton(
                onPressed: isLoading ? null : onSubmit,
                style: ElevatedButton.styleFrom(backgroundColor: _fbPurple, foregroundColor: Colors.white),
                child: isLoading
                    ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : Text('登録', style: GoogleFonts.dotGothic16()),
              ),
            ],
          );
        },
      ),
    );

    if (name == null || !mounted) return;
    setState(() => _rankingRegistered = true);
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
    final radius = size.width / 2 - 5;
    const strokeWidth = 5.0;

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

// ── 差分セグメント ──
enum _SegmentType { keep, remove, add }

class _DiffSegment {
  final _SegmentType type;
  final String text;
  const _DiffSegment(this.type, this.text);
}
