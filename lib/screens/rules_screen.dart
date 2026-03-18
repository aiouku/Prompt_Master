import 'package:flutter/material.dart';
import '../theme.dart';

class RulesScreen extends StatelessWidget {
  const RulesScreen({super.key});

  static const List<_StepData> _steps = [
    _StepData(
      number: '①',
      icon: Icons.preview_rounded,
      color: Color(0xFF7C6FFF),
      title: '目標プロダクトのプレビューを見よう',
      description: 'AIが作った目標プロダクトのイメージを確認しよう！\nどんなものを作ればいいか把握しよう。',
    ),
    _StepData(
      number: '②',
      icon: Icons.edit_note_rounded,
      color: Color(0xFF4DA6FF),
      title: 'プロンプトを書こう',
      description: '目標プロダクトを再現できるように、\nAIへの指示文（プロンプト）を考えて入力しよう！',
    ),
    _StepData(
      number: '③',
      icon: Icons.compare_rounded,
      color: Color(0xFF51CF66),
      title: 'フィードバックをもらおう',
      description: 'できたプロダクトと目標プロダクトを比較して、\nAIからフィードバックを受け取ろう！',
    ),
    _StepData(
      number: '④',
      icon: Icons.loop_rounded,
      color: Color(0xFFFFA94D),
      title: '終了 or もう一度挑戦',
      description: '結果に納得したら終了！\nもっとよくなると思ったら「もう一度挑戦」を選ぼう。',
    ),
    _StepData(
      number: '⑤',
      icon: Icons.psychology_rounded,
      color: Color(0xFFFF6B6B),
      title: 'プロンプトを改善しよう',
      description: 'フィードバックを参考に、\nさらに精度の高いプロンプトを書いて再チャレンジ！',
    ),
    _StepData(
      number: '⑥',
      icon: Icons.emoji_events_rounded,
      color: Color(0xFFFFD43B),
      title: '最終スコアを確認！',
      description: '最終結果画面でスコアを確認しよう。\nどれだけ完璧に再現できたかな？',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      appBar: AppBar(
        title: const Text('あそびかた'),
        backgroundColor: AppTheme.surfaceWhite,
        foregroundColor: AppTheme.textDark,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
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
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppTheme.primaryPurple.withValues(alpha: 0.15),
                        AppTheme.ruleColor.withValues(alpha: 0.1),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: AppTheme.primaryPurple.withValues(alpha: 0.2),
                      width: 1.5,
                    ),
                  ),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.menu_book_rounded,
                        size: 48,
                        color: AppTheme.primaryPurple,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'プレイの流れ',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textDark,
                          letterSpacing: 1.0,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'プロンプトを工夫して目標プロダクトを再現しよう！',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppTheme.textMedium,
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
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Center(
                            child: Icon(
                              Icons.keyboard_arrow_down_rounded,
                              color: AppTheme.textLight,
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
                    color: const Color(0xFFFFF3CD),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: const Color(0xFFFFD43B).withValues(alpha: 0.6),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFFFD43B).withValues(alpha: 0.15),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.warning_amber_rounded,
                        color: Color(0xFFF59F00),
                        size: 24,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              '注意！',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF7C5E00),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'ヒントを使うと減点になるよ！\n自分の力でプロンプトを考えてみよう💪',
                              style: TextStyle(
                                fontSize: 13,
                                color: const Color(0xFF7C5E00).withValues(alpha: 0.85),
                                height: 1.5,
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
                  child: ElevatedButton.icon(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: const Text('さっそく遊んでみる！'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryPurple,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      textStyle: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 4,
                      shadowColor: AppTheme.primaryPurple.withValues(alpha: 0.4),
                    ),
                  ),
                ),

                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── ステップデータクラス ──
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

// ── ステップカードWidget ──
class _StepCard extends StatelessWidget {
  final _StepData step;

  const _StepCard({required this.step});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: step.color.withValues(alpha: 0.25),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: step.color.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // アイコン
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: step.color.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(
              step.icon,
              color: step.color,
              size: 26,
            ),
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
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: step.color,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        step.title,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textDark,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  step.description,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppTheme.textMedium,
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
