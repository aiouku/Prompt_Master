import 'dart:convert';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class ScoringResult {
  final int score;
  final String feedback;
  final List<String> goodPoints;
  final List<String> improvementPoints;
  final String promptDiff;

  ScoringResult({
    required this.score,
    required this.feedback,
    required this.goodPoints,
    required this.improvementPoints,
    required this.promptDiff,
  });

  factory ScoringResult.fromJson(Map<String, dynamic> json) {
    final rawScore = (json['score'] as num?)?.toInt() ?? 50;
    final score = rawScore.clamp(0, 100);

    final feedback = json['feedback'] as String? ?? 'フィードバックを取得できませんでした。';

    final goodPoints = (json['goodPoints'] as List<dynamic>?)
            ?.map((e) => e.toString())
            .toList() ??
        ['評価を取得できませんでした'];

    final improvementPoints = (json['improvementPoints'] as List<dynamic>?)
            ?.map((e) => e.toString())
            .toList() ??
        ['評価を取得できませんでした'];

    final promptDiff = json['promptDiff'] as String? ?? '';

    return ScoringResult(
      score: score,
      feedback: feedback,
      goodPoints: goodPoints,
      improvementPoints: improvementPoints,
      promptDiff: promptDiff,
    );
  }

  factory ScoringResult.fallback() {
    return ScoringResult(
      score: 50,
      feedback: 'スコアの計算中にエラーが発生しました。デフォルトのスコアを表示しています。',
      goodPoints: ['プロンプトが送信されました'],
      improvementPoints: ['もう一度お試しください'],
      promptDiff: '',
    );
  }
}

class ScoringService {
  late final GenerativeModel _model;

  ScoringService() {
    final apiKey = dotenv.env['GEMINI_API_KEY'];
    if (apiKey == null || apiKey.isEmpty) {
      throw Exception('GEMINI_API_KEY not found or empty in .env');
    }

    _model = GenerativeModel(
      model: 'gemini-3-flash-preview',
      apiKey: apiKey,
      systemInstruction: Content.system('''
あなたはウェブサイトの採点AIです。目標HTMLと生成HTMLを比較し、以下の6つの観点で採点してください。

【採点基準（計100点）】
1. レイアウト構造 (15点): ヘッダー、セクション、フッターなどの構造の一致度
2. ビジュアルデザイン (15点): 色、フォント、間隔、装飾の一致度
3. コンテンツ (15点): テキスト、画像、アイコンなどの内容の一致度
4. インタラクション (15点): ボタン、アニメーション、動的要素の一致度
5. 全体的な印象 (15点): 全体的な見た目と体験の一致度
6. プロンプトの具体性 (25点): ユーザーが書いたプロンプトの明確さ・具体性・網羅性（色指定、レイアウト指定、機能要件の記述など）

※ このアプリの目的は「プロンプトの書き方を学ぶ」ことなので、プロンプトの具体性に最も高い配点を割り当てています。

【出力形式】
必ず以下のJSON形式のみで出力してください。JSON以外のテキストは含めないでください。

{
  "score": <合計スコア (0-100の整数)>,
  "feedback": "<総合フィードバック（2-3文）>",
  "goodPoints": ["<良かった点1>", "<良かった点2>"],
  "improvementPoints": ["<改善ポイント1>", "<改善ポイント2>"],
  "promptDiff": "<ユーザーのプロンプトをインライン差分形式で表した文字列。変更は最小限（1〜2箇所）にとどめ、目標の答えを直接与えない。削除・置換する部分は[-削除テキスト-]で囲み、追加する部分は{+追加テキスト+}で囲む。変更のない部分はそのまま残す。例：『追加[-だけ-]{+と削除+}ができるToDoリストを{+シンプルに+}作成して』>"
}
'''),
      generationConfig: GenerationConfig(
        temperature: 0,
        topP: 1.0,
        topK: 1,
        maxOutputTokens: 2048,
      ),
    );
  }

  Future<ScoringResult> scoreHtml({
    required String targetHtml,
    required String generatedHtml,
    required String userPrompt,
  }) async {
    try {
      final prompt = '''
【目標HTML】
$targetHtml

【生成されたHTML】
$generatedHtml

【ユーザーのプロンプト】
$userPrompt

上記を比較して採点してください。
''';

      final response = await _model.generateContent([Content.text(prompt)]);
      String result = response.text ?? '';

      if (result.isEmpty) {
        return ScoringResult.fallback();
      }

      // マークダウンの```json```装飾を除去
      result = result.trim();
      if (result.startsWith('```json')) {
        result = result.substring('```json'.length);
      } else if (result.startsWith('```')) {
        result = result.substring('```'.length);
      }
      if (result.endsWith('```')) {
        result = result.substring(0, result.length - '```'.length);
      }
      result = result.trim();

      final json = jsonDecode(result) as Map<String, dynamic>;
      return ScoringResult.fromJson(json);
    } catch (e) {
      print('ScoringService error: $e');
      return ScoringResult.fallback();
    }
  }
}
