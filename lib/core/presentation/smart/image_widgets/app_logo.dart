import 'package:flutter/material.dart';
import 'package:secondary_sales/core/utils/asset_images.dart';

/// The brand mark on a transparent ground, with its own drop shadow: the logo on the splash and
/// sign-in pages, which sit on the brand gradient. The mark is light, so keep it on a dark ground.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, required this.width});

  /// The height follows from the mark's aspect ratio.
  final double width;

  /// Width over height of [AssetImages.logoMark], shadow margin included.
  static const _aspectRatio = 250 / 140;

  @override
  Widget build(BuildContext context) {
    return Image.asset(AssetImages.logoMark, width: width, height: width / _aspectRatio, fit: BoxFit.contain);
  }
}
