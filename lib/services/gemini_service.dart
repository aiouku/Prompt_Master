import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class GeminiService {
  late final GenerativeModel _model;

  GeminiService() {
    final apiKey = dotenv.env['GEMINI_API_KEY'];
    if (apiKey == null) {
      throw Exception('GEMINI_API_KEY not found in .env');
    }
    
    _model = GenerativeModel(
      model: 'gemini-1.5-flash',
      apiKey: apiKey,
      systemInstruction: Content.system('''
あなたは優秀なウェブ制作エンジニアです。
ユーザーのプロンプトに従って、HTML、CSS、Javascriptを組み合わせたコードを1つのHTMLファイル形式で生成してください。

【制約事項】
- 出力は必ず `<!DOCTYPE html>` から始まる完全なHTML構造にしてください。
- CSSは `<style>` タグ内に、Javascriptは `<script>` タグ内に記述してください。
- Markdownのバックティック（```html ... ```）などの装飾は一切含めず、純粋なコードのみを出力してください。
- デザインはモダンで美しく、レスポンシブなものを心がけてください。
- 日本語の指示には日本語で対応してください。
'''),
      generationConfig: GenerationConfig(
        temperature: 0.7,
        topP: 0.8,
        topK: 40,
        maxOutputTokens: 2048,
        responseMimeType: 'text/plain',
      ),
    );
  }

  Future<String> generateHtml(String prompt) async {
    final response = await _model.generateContent([
      Content.text(prompt),
    ]);

    String result = response.text ?? '';
    
    // バックティックが含まれている場合の保険のクリーンアップ
    if (result.contains('```html')) {
      result = result.split('```html')[1].split('```')[0];
    } else if (result.contains('```')) {
      result = result.split('```')[1].split('```')[0];
    }
    
    return result.trim();
  }
}
