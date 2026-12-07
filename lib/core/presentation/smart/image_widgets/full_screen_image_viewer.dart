import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:secondary_sales/core/presentation/smart/texts/bodys.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';

/// How long the controls take to fade in or out when the image is tapped.
const Duration _controlsFadeDuration = Duration(milliseconds: 200);

/// One image in a [FullScreenImageViewer], with the caption shown beneath it.
class FullScreenImageItem {
  final String url;
  final String? title;
  final String? subtitle;

  const FullScreenImageItem({required this.url, this.title, this.subtitle});
}

/// Images edge to edge on a dark surface: swipe between them, pinch or
/// double-tap to zoom, and tap to hide the controls.
class FullScreenImageViewer extends StatefulWidget {
  final List<FullScreenImageItem> items;
  final int initialIndex;

  const FullScreenImageViewer({super.key, required this.items, this.initialIndex = 0});

  /// Opens [items] above everything else, starting at [initialIndex].
  static Future<void> show({
    required BuildContext context,
    required List<FullScreenImageItem> items,
    int initialIndex = 0,
  }) {
    return Navigator.of(context, rootNavigator: true).push(
      PageRouteBuilder<void>(
        pageBuilder: (_, _, _) => FullScreenImageViewer(items: items, initialIndex: initialIndex),
        transitionsBuilder: (_, animation, _, child) => FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  @override
  State<FullScreenImageViewer> createState() => _FullScreenImageViewerState();
}

class _FullScreenImageViewerState extends State<FullScreenImageViewer> {
  late int _index = widget.items.isEmpty ? 0 : widget.initialIndex.clamp(0, widget.items.length - 1);
  late final PageController _pageController = PageController(initialPage: _index);
  bool _showControls = true;

  /// A zoomed image pans under the finger, so paging waits until it is back to fit.
  bool _isZoomed = false;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onZoomChanged(bool isZoomed) {
    if (isZoomed != _isZoomed) setState(() => _isZoomed = isZoomed);
  }

  /// Darkens the edge a bar sits on, so what it holds reads against a bright photo.
  BoxDecoration _scrim({required Alignment from}) {
    return BoxDecoration(
      gradient: LinearGradient(
        begin: from,
        end: Alignment(-from.x, -from.y),
        colors: [AppColors.steel900.withValues(alpha: 0.72), AppColors.steel900.withValues(alpha: 0)],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.items;
    final item = items.isEmpty ? null : items[_index];
    final title = item?.title ?? '';
    final subtitle = item?.subtitle ?? '';

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.steel900,
        body: Stack(
          children: [
            PageView.builder(
              controller: _pageController,
              physics: _isZoomed ? const NeverScrollableScrollPhysics() : const PageScrollPhysics(),
              itemCount: items.length,
              onPageChanged: (index) => setState(() {
                _index = index;
                _isZoomed = false;
              }),
              itemBuilder: (context, index) => _ZoomableImage(
                url: items[index].url,
                semanticLabel: items[index].title,
                onTap: () => setState(() => _showControls = !_showControls),
                onZoomChanged: _onZoomChanged,
              ),
            ),

            /// =====================================================
            /// TOP BAR — close, and where this image is in the set
            /// =====================================================
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: IgnorePointer(
                ignoring: !_showControls,
                child: AnimatedOpacity(
                  opacity: _showControls ? 1 : 0,
                  duration: _controlsFadeDuration,
                  child: DecoratedBox(
                    decoration: _scrim(from: Alignment.topCenter),
                    child: SafeArea(
                      bottom: false,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(
                          UISpace.space1,
                          UISpace.space1,
                          UISpace.paddingM,
                          UISpace.space6,
                        ),
                        child: Row(
                          children: [
                            IconButton(
                              tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                              onPressed: () => Navigator.of(context).maybePop(),
                              icon: const Icon(Icons.close, color: AppColors.fgInverse),
                            ),
                            const Spacer(),
                            if (items.length > 1)
                              DecoratedBox(
                                decoration: BoxDecoration(
                                  color: AppColors.fgInverse.withValues(alpha: 0.16),
                                  borderRadius: UIRadius.pill,
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: UISpace.space3,
                                    vertical: UISpace.space1,
                                  ),
                                  child: LabelBold('${_index + 1} / ${items.length}', color: AppColors.fgInverse),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),

            /// =====================================================
            /// CAPTION — what the image shows; never takes a touch
            /// =====================================================
            if (title.isNotEmpty || subtitle.isNotEmpty)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: IgnorePointer(
                  child: AnimatedOpacity(
                    opacity: _showControls ? 1 : 0,
                    duration: _controlsFadeDuration,
                    child: DecoratedBox(
                      decoration: _scrim(from: Alignment.bottomCenter),
                      child: SafeArea(
                        top: false,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(
                            UISpace.paddingM,
                            UISpace.space8,
                            UISpace.paddingM,
                            UISpace.paddingM,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (title.isNotEmpty)
                                LabelBold(
                                  title,
                                  color: AppColors.fgInverse,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              if (subtitle.isNotEmpty) ...[
                                if (title.isNotEmpty) const SizedBox(height: UISpace.space1),
                                Caption(
                                  subtitle,
                                  color: AppColors.fgInverse.withValues(alpha: 0.72),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ],
                          ),
                        ),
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

/// One page of the viewer: the image fitted to the screen, zoomed by pinching,
/// or by double-tapping the point to zoom on.
class _ZoomableImage extends StatefulWidget {
  final String url;
  final String? semanticLabel;
  final VoidCallback onTap;
  final ValueChanged<bool> onZoomChanged;

  const _ZoomableImage({
    required this.url,
    required this.semanticLabel,
    required this.onTap,
    required this.onZoomChanged,
  });

  @override
  State<_ZoomableImage> createState() => _ZoomableImageState();
}

class _ZoomableImageState extends State<_ZoomableImage> with SingleTickerProviderStateMixin {
  static const double _maxScale = 4;
  static const double _doubleTapScale = 2.5;

  /// Past this scale the image counts as zoomed rather than fitted.
  static const double _fittedScaleTolerance = 1.01;

  final TransformationController _transformation = TransformationController();
  late final AnimationController _zoomController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 220),
  );
  late final CurvedAnimation _zoomCurve = CurvedAnimation(parent: _zoomController, curve: Curves.easeOut);
  Animation<Matrix4>? _zoomAnimation;
  Offset _doubleTapPosition = Offset.zero;
  bool _isZoomed = false;

  @override
  void initState() {
    super.initState();
    _zoomController.addListener(() {
      final zoomAnimation = _zoomAnimation;
      if (zoomAnimation != null) _transformation.value = zoomAnimation.value;
    });
  }

  @override
  void dispose() {
    _zoomCurve.dispose();
    _zoomController.dispose();
    _transformation.dispose();
    super.dispose();
  }

  void _setZoomed(bool isZoomed) {
    if (isZoomed == _isZoomed) return;
    _isZoomed = isZoomed;
    widget.onZoomChanged(isZoomed);
  }

  /// Zooms in on the tapped point, or back out to fit when already zoomed.
  void _onDoubleTap() {
    final zoomIn = !_isZoomed;
    final point = _doubleTapPosition;
    final target = zoomIn
        ? (Matrix4.diagonal3Values(_doubleTapScale, _doubleTapScale, 1)
            ..setTranslationRaw(-point.dx * (_doubleTapScale - 1), -point.dy * (_doubleTapScale - 1), 0))
        : Matrix4.identity();

    _zoomAnimation = Matrix4Tween(begin: _transformation.value, end: target).animate(_zoomCurve);
    _zoomController.forward(from: 0);
    _setZoomed(zoomIn);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      onDoubleTapDown: (details) => _doubleTapPosition = details.localPosition,
      onDoubleTap: _onDoubleTap,
      child: InteractiveViewer(
        transformationController: _transformation,
        maxScale: _maxScale,
        onInteractionStart: (_) => _zoomController.stop(),
        onInteractionEnd: (_) => _setZoomed(_transformation.value.getMaxScaleOnAxis() > _fittedScaleTolerance),
        child: SizedBox.expand(
          child: Image.network(
            widget.url,
            fit: BoxFit.contain,
            semanticLabel: widget.semanticLabel,
            loadingBuilder: (context, child, progress) {
              if (progress == null) return child;

              final total = progress.expectedTotalBytes;
              return Center(
                child: CircularProgressIndicator(
                  value: total != null && total > 0 ? progress.cumulativeBytesLoaded / total : null,
                  strokeWidth: 2,
                  color: AppColors.fgInverse,
                ),
              );
            },
            errorBuilder: (_, _, _) => const Center(
              child: Icon(Icons.broken_image_outlined, color: AppColors.fgFaint, size: UISpace.iconL),
            ),
          ),
        ),
      ),
    );
  }
}
