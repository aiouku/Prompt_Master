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
      return LayoutBuilder(
        builder: (context, constraints) {
          final double width = constraints.maxWidth;
          final double height = constraints.maxHeight;
          
          if (width <= 0 || height <= 0) return const SizedBox.shrink();

          // 基準となる幅（500px）と高さ（600px）をベースにスケールを計算
          // 幅だけでなく高さも考慮することで、画面が大きくなってもコンテンツが拡大されすぎないようにする
          const double baseWidth = 500.0;
          const double baseHeight = 600.0;
          final double scale = [
            width / baseWidth,
            height / baseHeight,
          ].reduce((a, b) => a < b ? a : b);
          
          // コンテンツ、ID、サイズが変わった時に再読み込みされるようにハッシュを含める
          final uniqueId = '${viewId}_${htmlContent.hashCode}_${width.toInt()}_${height.toInt()}';
          
          // ignore: undefined_prefixed_name
          ui.platformViewRegistry.registerViewFactory(uniqueId, (int viewId) {
            final iframe = html.IFrameElement()
              ..srcdoc = htmlContent
              ..style.border = 'none'
              // 描画領域をスケールに合わせて仮想的に拡張し、
              // scaleで実際の表示サイズに収めることで、表示範囲を維持する
              ..style.width = '${(width / scale).toInt()}px'
              ..style.height = '${(height / scale).toInt()}px'
              ..style.transform = 'scale($scale)'
              ..style.transformOrigin = '0 0'
              ..style.overflow = 'hidden';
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
