import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

/// A network image that is kept on disk, so it shows again without a download or a connection.
class NetworkImageWidget extends StatelessWidget {
  final String? imageUrl;
  final double? width;
  final double? height;
  final double radius;
  final Widget? errorWidget;
  final IconData? errorIconData;
  final Widget? loadingWidget;
  final BoxFit? fit;
  final Color? color;
  final double? padding;

  const NetworkImageWidget({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.radius = 0.0,
    this.errorWidget,
    this.errorIconData,
    this.loadingWidget,
    this.fit = BoxFit.cover,
    this.color,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final url = imageUrl;
    if (url == null || url.isEmpty) {
      return _buildErrorPlaceholder();
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Container(
        width: width,
        height: height,
        padding: EdgeInsets.all(padding ?? 0),
        decoration: BoxDecoration(
          color: color ?? Colors.grey[200],
        ),
        child: CachedNetworkImage(
          imageUrl: url,
          fit: fit,
          width: width,
          height: height,
          // The package defaults to low, which makes downscaled product shots jagged.
          filterQuality: FilterQuality.medium,
          // The package defaults to fading the spinner out over the image for a second.
          fadeInDuration: Duration.zero,
          fadeOutDuration: Duration.zero,
          progressIndicatorBuilder: (context, url, progress) {
            // Nothing is downloaded when the image comes from disk, so no spinner flashes.
            if (progress.downloaded == 0) return const SizedBox.shrink();

            return Center(
              child: loadingWidget ?? const CircularProgressIndicator(),
            );
          },
          errorWidget: (context, url, error) {
            return _FailedImage(key: ValueKey(url), url: url, child: _buildErrorPlaceholder());
          },
        ),
      ),
    );
  }

  Widget _buildErrorPlaceholder() {
    return errorWidget ??
        Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: Colors.grey[200],
            borderRadius: BorderRadius.circular(radius),
          ),
          child: Icon(
            errorIconData ?? Icons.image_not_supported_outlined,
          ),
        );
  }
}

/// Drops a failed image from the cache. The cache keeps any 200 response, so an error page sent in
/// an image's place would otherwise keep it broken for a week instead of being fetched again.
class _FailedImage extends StatefulWidget {
  final String url;
  final Widget child;

  const _FailedImage({super.key, required this.url, required this.child});

  @override
  State<_FailedImage> createState() => _FailedImageState();
}

class _FailedImageState extends State<_FailedImage> {
  @override
  void initState() {
    super.initState();
    // Best effort: the failure is already on screen as the placeholder.
    CachedNetworkImage.evictFromCache(widget.url).ignore();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
