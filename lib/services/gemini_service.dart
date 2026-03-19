import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class GeminiService {
  late final GenerativeModel _model;

  GeminiService() {
    final apiKey = dotenv.env['GEMINI_API_KEY'];
    if (apiKey == null || apiKey.isEmpty) {
      throw Exception('GEMINI_API_KEY not found or empty in .env');
    }

    _model = GenerativeModel(
      model: 'gemini-2.5-flash',
      apiKey: apiKey,
      systemInstruction: Content.system('''
あなたは優秀なウェブ制作エンジニアです。
ユーザーの指示（プロンプト）に従って、美しくモダンなウェブサイトやコンポーネントを生成してください。

【出力形式】
- 必ず、HTML、CSS、JavaScriptをすべて含んだ1つのHTMLファイル形式で出力してください。
- 外部ファイルへのリンクは避け、可能な限り1つのHTML内に埋め込んでください（CDNを使用したライブラリの読み込みは可）。
- 出力は純粋なHTMLコードのみとし、Markdownの装飾（```html ... ```など）や解説文は一切含めないでください。
- 必ず `<!DOCTYPE html>` から開始してください。

【デザイン要件】
- モダンでレスポンシブなデザインにしてください。
- 必要に応じて、Google FontsやFont AwesomeなどのCDNを利用しても構いません。
- bodyには必ず `overflow: auto;` を設定し、コンテンツが縦にスクロールできるようにしてください。`overflow: hidden` は使用しないでください。
'''),
      generationConfig: GenerationConfig(
        temperature: 0.7,
        topP: 0.8,
        topK: 40,
        maxOutputTokens: 8192, // 複雑な1ファイルHTMLに十分な余裕を持たせる
      ),
    );
  }

  Future<String> generateHtml(String prompt) async {
    try {
      final response = await _model.generateContent([
        Content.text(prompt),
      ]);

      String result = response.text ?? '';

      if (result.isEmpty) {
        throw Exception('Geminiからのレスポンスが空です。安全フィルターによってブロックされた可能性があります。');
      }

      // マークダウン装飾の除去をより確実に
      result = _cleanMarkdown(result);

      // HTMLの基本バリデーション
      final lowerResult = result.toLowerCase();
      if (!lowerResult.contains('<!doctype html') && !lowerResult.contains('<html')) {
        throw Exception('有効なHTMLが生成されませんでした。もう一度お試しください。');
      }

      // 切断検知（デバッグ用）
      if (!lowerResult.contains('</html>')) {
        print('Warning: 生成されたHTMLが</html>で終わっていません。トークン制限で切断された可能性があります。');
      }

      return result;
    } catch (e) {
      rethrow; // play_screen.dart側でキャッチして表示させる
    }
  }

  String _cleanMarkdown(String text) {
    String cleaned = text.trim();

    // ```html ... ``` の除去
    if (cleaned.contains('```html')) {
      final startIndex = cleaned.indexOf('```html') + '```html'.length;
      final endIndex = cleaned.lastIndexOf('```');
      if (endIndex > startIndex) {
        cleaned = cleaned.substring(startIndex, endIndex);
      } else {
        cleaned = cleaned.substring(startIndex);
      }
    }
    // ``` ... ``` の除去
    else if (cleaned.contains('```')) {
      final startIndex = cleaned.indexOf('```') + '```'.length;
      final endIndex = cleaned.lastIndexOf('```');
      if (endIndex > startIndex) {
        cleaned = cleaned.substring(startIndex, endIndex);
      } else {
        cleaned = cleaned.substring(startIndex);
      }
    }

    return cleaned.trim();
  }
}
