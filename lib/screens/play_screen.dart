import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../theme.dart';

class PlayScreen extends StatefulWidget {
  final int level;

  const PlayScreen({super.key, required this.level});

  @override
  State<PlayScreen> createState() => _PlayScreenState();
}

class _PlayScreenState extends State<PlayScreen> {
  final TextEditingController _promptController = TextEditingController();
  // int _currentRound = 1;
  // final int _totalRounds = 5;
  int _hintsUsed = 0;
  final int _maxHints = 3;
  bool _showHint = false;
  bool _hasSubmitted = false;
  bool _isLoading = false;
  String _geminiResponse = '';

  // ── ヒントテキスト（後で内容を入れ替えるだけでOK） ──
  final List<String> _hintTexts = [
    'ヒント1: ここにヒントの内容が入ります',
    'ヒント2: ここにヒントの内容が入ります',
    'ヒント3: ここにヒントの内容が入ります',
  ];

  String get _levelLabel {
    switch (widget.level) {
      case 1:
        return 'かんたん';
      case 2:
        return 'ふつう';
      case 3:
        return 'むずかしい';
      default:
        return '';
    }
  }

  Color get _levelColor {
    switch (widget.level) {
      case 1:
        return AppTheme.levelEasy;
      case 2:
        return AppTheme.levelNormal;
      case 3:
        return AppTheme.levelHard;
      default:
        return AppTheme.primaryPurple;
    }
  }

  @override
  void dispose() {
    _promptController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('レベル ${widget.level}'),
        leading: IconButton(
          icon: const Icon(Icons.close, size: 22),
          onPressed: () => _showExitDialog(context),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 12),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: _levelColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              _levelLabel,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: _levelColor,
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // ── ラウンド進捗 ──
          // Padding(
          //   padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
          //   child: _buildRoundProgress(),
          // ),
          const SizedBox(height: 16),
          // ── メインコンテンツ（プレビュー2分割） ──
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: _buildMainContent(),
            ),
          ),
          const SizedBox(height: 16),
          // ── ヒント表示エリア ──
          if (_showHint) _buildHintDisplay(),
          // ── 下部入力エリア ──
          _buildBottomBar(),
        ],
      ),
    );
  }

  // ── ラウンド進捗バー ──
  // Widget _buildRoundProgress() {
  //   final progress = _currentRound / _totalRounds;
  //   return Column(
  //     children: [
  //       Row(
  //         mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //         children: [
  //           Text(
  //             'Round $_currentRound / $_totalRounds',
  //             style: const TextStyle(
  //               fontSize: 14,
  //               fontWeight: FontWeight.w600,
  //               color: AppTheme.textDark,
  //             ),
  //           ),
  //           Row(
  //             children: [
  //               Icon(Icons.timer_outlined, size: 18, color: AppTheme.textMedium),
  //               const SizedBox(width: 4),
  //               Text(
  //                 '0:30',
  //                 style: TextStyle(
  //                   fontSize: 14,
  //                   fontWeight: FontWeight.w600,
  //                   color: AppTheme.textMedium,
  //                 ),
  //               ),
  //             ],
  //           ),
  //         ],
  //       ),
  //       const SizedBox(height: 8),
  //       ClipRRect(
  //         borderRadius: BorderRadius.circular(8),
  //         child: LinearProgressIndicator(
  //           value: progress,
  //           minHeight: 6,
  //           backgroundColor: Colors.grey.shade200,
  //           valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryPurple),
  //         ),
  //       ),
  //     ],
  //   );
  // }

  // ── メインコンテンツ: 左右2分割プレビュー ──
  Widget _buildMainContent() {
    return LayoutBuilder(
      builder: (context, constraints) {
        // 幅が狭い場合は縦並び、広い場合は横並び
        final isWide = constraints.maxWidth > 500;
        final children = [
          // 左: 目標プロダクトプレビュー
          _buildPreviewPanel(
            title: '目標プロダクト',
            icon: Icons.flag_outlined,
            color: AppTheme.primaryPurple,
            child: _buildTargetPreview(),
          ),
          if (isWide) const SizedBox(width: 16) else const SizedBox(height: 16),
          // 右: 生成されたプロダクトプレビュー
          _buildPreviewPanel(
            title: 'あなたのプロダクト',
            icon: Icons.auto_awesome,
            color: _hasSubmitted ? AppTheme.levelEasy : AppTheme.textLight,
            child: _buildGeneratedPreview(),
          ),
        ];

        if (isWide) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: children[0]),
              children[1], // SizedBox
              Expanded(child: children[2]),
            ],
          );
        } else {
          return SingleChildScrollView(
            child: Column(
              children: [
                children[0],
                children[1], // SizedBox
                children[2],
              ],
            ),
          );
        }
      },
    );
  }

  // ── プレビューパネル共通 ──
  Widget _buildPreviewPanel({
    required String title,
    required IconData icon,
    required Color color,
    required Widget child,
  }) {
    return Container(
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
          // パネルヘッダー
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.06),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            ),
            child: Row(
              children: [
                Icon(icon, size: 18, color: color),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
          // パネルコンテンツ
          Expanded(child: child),
        ],
      ),
    );
  }

  // ── 目標プロダクトプレビュー ──
  Widget _buildTargetPreview() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              '目標プロダクトを表示',
              style: TextStyle(
                fontSize: 13,
                color: AppTheme.textMedium,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  // ── 生成プロダクトプレビュー ──
  Widget _buildGeneratedPreview() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      child: Center(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _hasSubmitted
            ? SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Text(
                  _geminiResponse,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppTheme.textDark,
                    height: 1.5,
                  ),
                ),
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.arrow_downward_rounded,
                    size: 32,
                    color: Colors.grey.shade300,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'プロンプトを送信すると\nここに結果が表示されます',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey.shade400,
                      height: 1.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
      ),
    );
  }

  // ── ヒント表示エリア ──
  Widget _buildHintDisplay() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.amber.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.amber.shade200),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.lightbulb, size: 20, color: Colors.amber.shade700),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'ヒント $_hintsUsed',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Colors.amber.shade800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _hintTexts[_hintsUsed - 1],
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.amber.shade900,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () => setState(() => _showHint = false),
            child: Icon(Icons.close, size: 18, color: Colors.amber.shade400),
          ),
        ],
      ),
    );
  }

  // ── 下部入力バー ──
  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceWhite,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            // ヒントボタン
            _buildHintButton(),
            const SizedBox(width: 12),
            // プロンプト入力欄
            Expanded(
              child: TextField(
                controller: _promptController,
                decoration: InputDecoration(
                  hintText: 'プロンプトを入力...',
                  hintStyle: const TextStyle(color: AppTheme.textLight),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: const BorderSide(
                      color: AppTheme.primaryPurple,
                      width: 2,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            // 送信ボタン
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppTheme.primaryPurple, AppTheme.primaryPurpleLight],
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primaryPurple.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: IconButton(
                onPressed: _isLoading ? null : _submitPrompt,
                icon: const Icon(Icons.send_rounded, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── ヒントボタン ──
  Widget _buildHintButton() {
    final canUseHint = _hintsUsed < _maxHints;
    return GestureDetector(
      onTap: canUseHint
          ? () {
              setState(() {
                _hintsUsed++;
                _showHint = true;
              });
            }
          : null,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: canUseHint
              ? Colors.amber.shade50
              : Colors.grey.shade100,
          shape: BoxShape.circle,
          border: Border.all(
            color: canUseHint
                ? Colors.amber.shade300
                : Colors.grey.shade300,
          ),
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Icon(
              Icons.lightbulb_outline,
              size: 22,
              color: canUseHint ? Colors.amber.shade700 : Colors.grey.shade400,
            ),
            // 残りヒント数バッジ
            if (canUseHint)
              Positioned(
                right: -6,
                top: -6,
                child: Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    color: Colors.amber.shade600,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      '${_maxHints - _hintsUsed}',
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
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

  // ── Gemini送信処理 ──
  Future<void> _submitPrompt() async {
    final prompt = _promptController.text.trim();
    if (prompt.isEmpty) return;

    setState(() {
      _isLoading = true;
      _hasSubmitted = true;
      _geminiResponse = '';
    });

    try {
      final model = GenerativeModel(
        model: 'gemini-2.5-flash',
        apiKey: dotenv.env['GEMINI_API_KEY']!,
      );
      final result = await model.generateContent([Content.text(prompt)]);
      setState(() {
        _geminiResponse = result.text ?? '(レスポンスなし)';
      });
    } catch (e) {
      setState(() {
        _geminiResponse = 'エラー: $e';
      });
    } finally {
      setState(() => _isLoading = false);
    }
  }

  // ── 退出確認ダイアログ ──
  void _showExitDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('ゲームを終了しますか？'),
        content: const Text('進行中のデータは保存されません。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('キャンセル'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: Text(
              '終了する',
              style: TextStyle(color: AppTheme.levelHard),
            ),
          ),
        ],
      ),
    );
  }
}
