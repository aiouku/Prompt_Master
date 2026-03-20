import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

const _bgColor   = Color(0xFF0A0A1A);
const _cardBg    = Color(0xFF0F0F2A);
const _colorCyan = Color(0xFF00BFFF);
const _colorPurple = Color(0xFFAA44FF);

class HintScreen extends StatefulWidget {
  final int hintsUsed;
  final int maxHints;
  final List<String> hintTexts;

  const HintScreen({
    super.key,
    required this.hintsUsed,
    required this.maxHints,
    required this.hintTexts,
  });

  @override
  State<HintScreen> createState() => _HintScreenState();
}

class _HintScreenState extends State<HintScreen> {
  late int _hintsUsed;

  @override
  void initState() {
    super.initState();
    _hintsUsed = widget.hintsUsed;
  }

  bool get _canAddMore => _hintsUsed < widget.maxHints;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      onPopInvokedWithResult: (didPop, result) {
        if (didPop && result == null) {
          // backジェスチャーで戻った場合も結果を返す
        }
      },
      child: Scaffold(
        backgroundColor: _bgColor,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ヘッダー
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context, _hintsUsed),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          border: Border.all(color: _colorCyan, width: 1.5),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Icon(Icons.arrow_back, color: _colorCyan, size: 20),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Text(
                      'ヒント',
                      style: GoogleFonts.dotGothic16(fontSize: 20, color: _colorCyan),
                    ),
                    const Spacer(),
                    // 残り回数バッジ
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: _cardBg,
                        border: Border.all(
                          color: _canAddMore
                              ? _colorCyan.withValues(alpha: 0.5)
                              : Colors.white12,
                          width: 1,
                        ),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        '残り ${widget.maxHints - _hintsUsed} 回',
                        style: GoogleFonts.dotGothic16(
                          fontSize: 12,
                          color: _canAddMore ? _colorCyan : Colors.white24,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(color: Color(0xFF2A2A4A), thickness: 1),

              // コンテンツ
              Expanded(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 600),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 24),

                          // ヒント注意書き
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFD43B).withValues(alpha: 0.06),
                              border: Border.all(
                                  color: const Color(0xFFFFD43B).withValues(alpha: 0.4),
                                  width: 1),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.warning_amber_rounded,
                                    color: Color(0xFFFFD43B), size: 16),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'ヒントを使うと減点になるゾ！',
                                    style: GoogleFonts.dotGothic16(
                                        fontSize: 12,
                                        color: const Color(0xFFFFD43B).withValues(alpha: 0.8)),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 24),

                          // 取得済みヒント一覧
                          if (_hintsUsed == 0)
                            Expanded(
                              child: Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.lightbulb_outline,
                                        size: 40,
                                        color: Colors.white12),
                                    const SizedBox(height: 12),
                                    Text(
                                      'まだヒントがありません',
                                      style: GoogleFonts.dotGothic16(
                                          fontSize: 13, color: Colors.white24),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          else
                            Expanded(
                              child: ListView.builder(
                                itemCount: _hintsUsed,
                                itemBuilder: (_, i) => Container(
                                  width: double.infinity,
                                  margin: const EdgeInsets.only(bottom: 12),
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: _cardBg,
                                    border: Border.all(
                                        color: _colorCyan.withValues(alpha: 0.3), width: 1),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${i + 1}.',
                                        style: GoogleFonts.dotGothic16(
                                            fontSize: 12, color: _colorCyan),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          widget.hintTexts[i],
                                          style: GoogleFonts.dotGothic16(
                                              fontSize: 12,
                                              color: Colors.white70,
                                              height: 1.6),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // ヒント追加ボタン
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 600),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                    child: SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: _canAddMore
                            ? () => setState(() => _hintsUsed++)
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _colorPurple,
                          disabledBackgroundColor: const Color(0xFF2A2A4A),
                          disabledForegroundColor: Colors.white24,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(4)),
                          elevation: 0,
                        ),
                        child: Text(
                          _canAddMore ? '＋ ヒントを追加' : 'すべて使用済み',
                          style: GoogleFonts.dotGothic16(
                              fontSize: 15, color: Colors.white),
                        ),
                      ),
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
}
