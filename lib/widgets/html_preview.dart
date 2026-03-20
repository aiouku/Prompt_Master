import 'dart:html' as html;
import 'dart:ui_web' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';

class HtmlPreview extends StatelessWidget {
  final String htmlContent;
  final String viewId;
  final bool interactive;

  const HtmlPreview({
    super.key,
    required this.htmlContent,
    required this.viewId,
    this.interactive = true,
  });

  // iframe内のHTMLコンテンツにスクロール用CSSを注入する
  String _injectScrollCss(String content) {
    const css = '<style>html, body { overflow-y: auto !important; overflow-x: hidden !important; }</style>';
    if (content.contains('</head>')) {
      return content.replaceFirst('</head>', '$css</head>');
    }
    return css + content;
  }

  @override
  Widget build(BuildContext context) {
    if (kIsWeb) {
      return LayoutBuilder(
        builder: (context, constraints) {
          final double width = constraints.maxWidth;
          final double height = constraints.maxHeight;

          if (width <= 0 || height <= 0) return const SizedBox.shrink();

          const double baseWidth = 500.0;
          const double baseHeight = 600.0;
          final double scale = [
            width / baseWidth,
            height / baseHeight,
          ].reduce((a, b) => a < b ? a : b);

          final scrollableContent = _injectScrollCss(htmlContent);
          // コンテンツ、ID、サイズが変わった時に再読み込みされるようにハッシュを含める
          final uniqueId = '${viewId}_${scrollableContent.hashCode}_${width.toInt()}_${height.toInt()}_${interactive ? 1 : 0}';

          // ignore: undefined_prefixed_name
          ui.platformViewRegistry.registerViewFactory(uniqueId, (int viewId) {
            final iframe = html.IFrameElement()
              ..srcdoc = scrollableContent
              ..style.border = 'none'
              ..style.width = '${(width / scale).toInt()}px'
              ..style.height = '${(height / scale).toInt()}px'
              ..style.transform = 'scale($scale)'
              ..style.transformOrigin = '0 0'
              ..style.pointerEvents = interactive ? 'auto' : 'none';
            return iframe;
          });

          return HtmlElementView(
            key: ValueKey(uniqueId),
            viewType: uniqueId,
          );
        },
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
