import 'dart:html' as html;
import 'dart:ui_web' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';

class HtmlPreview extends StatelessWidget {
  final String htmlContent;
  final String viewId;

  const HtmlPreview({
    super.key,
    required this.htmlContent,
    required this.viewId,
  });

  @override
  Widget build(BuildContext context) {
    if (kIsWeb) {
      // コンテンツが変わった時、ユニークなIDがないと再読み込みされないためハッシュを使用
      final uniqueId = '${viewId}_${htmlContent.hashCode}';
      
      // ignore: undefined_prefixed_name
      ui.platformViewRegistry.registerViewFactory(uniqueId, (int viewId) {
        final iframe = html.IFrameElement()
          ..srcdoc = htmlContent
          ..style.border = 'none'
          ..style.width = '100%'
          ..style.height = '100%';
        return iframe;
      });

      return HtmlElementView(
        key: ValueKey(uniqueId),
        viewType: uniqueId,
      );
    }
    
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(16.0),
        child: Text(
          'ウェブ版でのみプレビューが表示されます。',
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
