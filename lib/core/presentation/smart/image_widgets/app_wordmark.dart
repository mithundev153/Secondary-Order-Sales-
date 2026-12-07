import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:secondary_sales/core/utils/asset_images.dart';
import 'package:secondary_sales/l10n/app_localizations.dart';

/// The brand wordmark with its tagline, on a transparent ground: the lockup under the mark on the
/// splash page. "SALES" is white, so keep it on a dark ground.
class AppWordmark extends StatelessWidget {
  const AppWordmark({super.key, required this.width});

  /// The height follows from the wordmark's aspect ratio.
  final double width;

  /// Width over height of [AssetImages.logoWordmark].
  static const _aspectRatio = 764 / 168;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      AssetImages.logoWordmark,
      width: width,
      height: width / _aspectRatio,
      fit: BoxFit.contain,
      semanticsLabel: AppLocalizations.of(context)!.appName,
    );
  }
}
