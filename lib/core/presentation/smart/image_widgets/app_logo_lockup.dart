import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:secondary_sales/core/utils/asset_images.dart';
import 'package:secondary_sales/l10n/app_localizations.dart';

/// The full brand lockup, mark over wordmark and tagline, on a transparent ground: the logo in
/// the sign-in header. "SALES" is white, so keep it on a dark ground.
class AppLogoLockup extends StatelessWidget {
  const AppLogoLockup({super.key, required this.width});

  /// The height follows from the lockup's aspect ratio.
  final double width;

  /// Width over height of [AssetImages.logoLockup].
  static const _aspectRatio = 787.5 / 525.12;

  /// The height the lockup takes at [width].
  static double heightFor(double width) => width / _aspectRatio;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      AssetImages.logoLockup,
      width: width,
      height: width / _aspectRatio,
      fit: BoxFit.contain,
      semanticsLabel: AppLocalizations.of(context)!.appName,
    );
  }
}
