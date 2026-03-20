import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme.dart';

const _bgColor = Color(0xFF0A0A1A);
const _cardBg = Color(0xFF0F0F2A);
const _colorCyan = Color(0xFF00BFFF);
const _colorPurple = Color(0xFFAA44FF);

class RulesScreen extends StatelessWidget {
  const RulesScreen({super.key});

  static const List<_StepData> _steps = [
    _StepData(
      number: '①',
      icon: Icons.preview_rounded,
      color: Color(0xFF7C6FFF),
      title: '目標プロダクトのプレビューを見ヨ',
      description: 'AIが作った目標プロダクトのイメージを確認セヨ！\nどんなものを作ればいいか把握セヨ。',
    ),
    _StepData(
      number: '②',
      icon: Icons.edit_note_rounded,
      color: Color(0xFF4DA6FF),
      title: '制限時間内にプロンプトを書ケ',
      description: '目標プロダクトを再現できるように、\nAIへの指示文（プロンプト）を考えて入力セヨ！',
    ),
    _StepData(
      number: '③',
      icon: Icons.compare_rounded,
      color: Color(0xFF51CF66),
      title: 'フィードバックをモラエ',
      description: 'できたプロダクトと目標プロダクトを比較し、\nAIからフィードバックを受け取レ！',
    ),
    _StepData(
      number: '④',
      icon: Icons.loop_rounded,
      color: Color(0xFFFFA94D),
      title: '終了 or もう一度挑戦セヨ',
      description: '結果に納得したら終了セヨ！\nもっとよくなると思ったら「もう一度挑戦」を選択セヨ。',
    ),
    _StepData(
      number: '⑤',
      icon: Icons.psychology_rounded,
      color: Color(0xFFFF6B6B),
      title: 'プロンプトを改善セヨ',
      description: 'フィードバックを参考に、\nさらに精度の高いプロンプトを書いて再チャレンジセヨ！',
    ),
    _StepData(
      number: '⑥',
      icon: Icons.emoji_events_rounded,
      color: Color(0xFFFFD43B),
      title: '最終スコアを確認セヨ！',
      description: '最終結果画面でスコアを確認セヨ。\nどれだけ完璧に再現できているか確認セヨ！',
    ),
    _StepData(
      number: '⑦',
      icon: Icons.leaderboard_rounded,
      color: Color(0xFF00BFFF),
      title: 'ランキングを登録セヨ！',
      description: '自慢のスコアをランキングに登録して、\n世界中のプレイヤーと競エ！',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      body: SafeArea(
        child: Column(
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
                    'アソビカタ',
                    style: GoogleFonts.dotGothic16(
                      fontSize: 20,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            const Divider(color: Color(0xFF2A2A4A), thickness: 1),
            // ── コンテンツ ──
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 24,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 480),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ヘッダー
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: _cardBg,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: _colorPurple.withValues(alpha: 0.5),
                              width: 1.5,
                            ),
                          ),
                          child: Column(
                            children: [
                              Icon(
                                Icons.menu_book_rounded,
                                size: 48,
                                color: _colorPurple,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'プレイの流れ',
                                style: GoogleFonts.dotGothic16(
                                  fontSize: 20,
                                  color: Colors.white70,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'プロンプトを工夫して目標プロダクトを再現セヨ！',
                                style: GoogleFonts.dotGothic16(
                                  fontSize: 12,
                                  color: Colors.white38,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 24),

                        // ステップリスト
                        ...List.generate(_steps.length, (index) {
                          final step = _steps[index];
                          final isLast = index == _steps.length - 1;
                          return Column(
                            children: [
                              _StepCard(step: step),
                              if (!isLast)
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 4,
                                  ),
                                  child: Center(
                                    child: Icon(
                                      Icons.keyboard_arrow_down_rounded,
                                      color: Colors.white24,
                                      size: 28,
                                    ),
                                  ),
                                ),
                            ],
                          );
                        }),

                        const SizedBox(height: 24),

                        // 注意書き
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: const Color(
                              0xFFFFD43B,
                            ).withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: const Color(
                                0xFFFFD43B,
                              ).withValues(alpha: 0.5),
                              width: 1.5,
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.warning_amber_rounded,
                                color: Color(0xFFFFD43B),
                                size: 22,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '注意！',
                                      style: GoogleFonts.dotGothic16(
                                        fontSize: 14,
                                        color: const Color(0xFFFFD43B),
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'ヒントを使うと5点ずつ減点になるゾ！\n自分の力でプロンプトを考えてミヨ💪',
                                      style: GoogleFonts.dotGothic16(
                                        fontSize: 12,
                                        color: const Color(
                                          0xFFFFD43B,
                                        ).withValues(alpha: 0.75),
                                        height: 1.6,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 32),

                        // 始めるボタン
                        SizedBox(
                          width: double.infinity,
                          height: 56,
                          child: ElevatedButton(
                            onPressed: () => Navigator.pop(context),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _colorPurple,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              elevation: 0,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.play_arrow_rounded,
                                  color: Colors.white,
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'さっそく遊んでみる！',
                                  style: GoogleFonts.dotGothic16(
                                    fontSize: 16,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 24),
                      ],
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
}

class _StepData {
  final String number;
  final IconData icon;
  final Color color;
  final String title;
  final String description;

  const _StepData({
    required this.number,
    required this.icon,
    required this.color,
    required this.title,
    required this.description,
  });
}

class _StepCard extends StatelessWidget {
  final _StepData step;

  const _StepCard({required this.step});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: step.color.withValues(alpha: 0.4),
          width: 1.5,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // アイコン
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: _bgColor,
              shape: BoxShape.circle,
              border: Border.all(
                color: step.color.withValues(alpha: 0.6),
                width: 1.5,
              ),
            ),
            child: Icon(step.icon, color: step.color, size: 24),
          ),
          const SizedBox(width: 14),
          // テキスト
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      step.number,
                      style: GoogleFonts.dotGothic16(
                        fontSize: 13,
                        color: step.color,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        step.title,
                        style: GoogleFonts.dotGothic16(
                          fontSize: 14,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  step.description,
                  style: GoogleFonts.dotGothic16(
                    fontSize: 11,
                    color: Colors.white54,
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
