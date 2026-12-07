import 'dart:async';

import 'package:flutter/material.dart';
import 'package:secondary_sales/core/presentation/smart/smart_button.dart';
import 'package:secondary_sales/core/presentation/smart/smart_depth.dart';
import 'package:secondary_sales/core/presentation/smart/smart_tone.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';

/// Dialogs that grow out of the middle of the screen — a quick scale and fade — with an icon on a
/// tinted circle, a title, a message and the buttons. Tapping outside closes them.
///
/// ```dart
/// final ok = await SmartDialog.confirm(
///   context: context,
///   title: 'Log out?',
///   message: 'You will need to sign in again.',
///   confirmText: 'Log out',
///   tone: SmartTone.danger,
///   icon: Icons.logout_rounded,
/// );
/// ```
abstract final class SmartDialog {
  /// Asks a yes/no question. True when confirmed, false or null otherwise.
  ///
  /// With [onConfirm] the confirm button runs it (showing a spinner) before the sheet closes, and
  /// the sheet stays open if it throws.
  static Future<bool?> confirm({
    required BuildContext context,
    required String title,
    required String message,
    required String confirmText,
    String cancelText = 'Cancel',
    IconData icon = Icons.help_outline_rounded,
    SmartTone tone = SmartTone.brand,
    Future<void> Function()? onConfirm,
  }) {
    return _show<bool>(
      context: context,
      icon: icon,
      tone: tone,
      title: title,
      message: message,
      buttons: (sheet) => [
        Expanded(
          child: SmartButton.outline(label: cancelText, onPressed: () => Navigator.of(sheet).pop(false)),
        ),
        const SizedBox(width: UISpace.space3),
        Expanded(
          child: SmartButton(
            label: confirmText,
            variant: tone == SmartTone.danger ? SmartButtonVariant.danger : SmartButtonVariant.primary,
            onPressed: () async {
              final navigator = Navigator.of(sheet);
              if (onConfirm != null) await onConfirm();
              navigator.pop(true);
            },
          ),
        ),
      ],
    );
  }

  /// Tells the user something, with one button to close.
  static Future<void> alert({
    required BuildContext context,
    required String title,
    required String message,
    String buttonText = 'Okay',
    IconData icon = Icons.info_outline_rounded,
    SmartTone tone = SmartTone.info,
  }) {
    return _show<void>(
      context: context,
      icon: icon,
      tone: tone,
      title: title,
      message: message,
      buttons: (sheet) => [
        Expanded(
          child: SmartButton.primary(label: buttonText, onPressed: () => Navigator.of(sheet).pop()),
        ),
      ],
    );
  }

  /// Runs [task] behind a blocking loader and returns its result. The loader closes whether the
  /// task succeeds or throws (the error is passed on).
  static Future<T> loading<T>({required BuildContext context, required Future<T> task, String? message}) async {
    final navigator = Navigator.of(context, rootNavigator: true);
    unawaited(
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        useRootNavigator: true,
        builder: (_) => PopScope(canPop: false, child: _LoaderCard(message: message)),
      ),
    );
    try {
      return await task;
    } finally {
      navigator.pop();
    }
  }

  static Future<T?> _show<T>({
    required BuildContext context,
    required IconData icon,
    required SmartTone tone,
    required String title,
    required String message,
    required List<Widget> Function(BuildContext sheet) buttons,
  }) {
    return showGeneralDialog<T>(
      context: context,
      useRootNavigator: true,
      barrierDismissible: true,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      barrierColor: AppColors.scrim,
      transitionDuration: const Duration(milliseconds: 260),
      // Grows from the centre: scales up from 85% with a slight overshoot while fading in.
      transitionBuilder: (context, animation, _, child) {
        final grow = CurvedAnimation(parent: animation, curve: Curves.easeOutBack, reverseCurve: Curves.easeInCubic);
        return FadeTransition(
          opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
          child: ScaleTransition(scale: Tween<double>(begin: 0.85, end: 1).animate(grow), child: child),
        );
      },
      pageBuilder: (dialog, _, _) {
        final text = Theme.of(dialog).textTheme;
        return SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: UISpace.space6),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Material(
                  type: MaterialType.transparency,
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(
                      UISpace.paddingL,
                      UISpace.space6,
                      UISpace.paddingL,
                      UISpace.paddingL,
                    ),
                    decoration: BoxDecoration(
                      gradient: Smart3D.surface(AppColors.bgDefault),
                      borderRadius: UIRadius.xxxl,
                      boxShadow: Smart3D.shadow(SmartDepth.high),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            gradient: Smart3D.surface(tone.soft, strength: 2),
                            shape: BoxShape.circle,
                            border: Border.all(color: Smart3D.darken(tone.soft, 0.05)),
                            boxShadow: Smart3D.glow(tone.strong, alpha: 0.25, blur: 20),
                          ),
                          foregroundDecoration: Smart3D.sheen(BorderRadius.circular(32), alpha: 0.7),
                          child: Icon(icon, size: 30, color: tone.strong),
                        ),
                        const SizedBox(height: UISpace.space4),
                        Text(
                          title,
                          textAlign: TextAlign.center,
                          style: text.titleMedium?.copyWith(
                            color: AppColors.fgDefault,
                            fontWeight: FontWeight.w800,
                            fontSize: 19,
                          ),
                        ),
                        const SizedBox(height: UISpace.space2),
                        Text(
                          message,
                          textAlign: TextAlign.center,
                          style: text.bodyMedium?.copyWith(color: AppColors.fgMuted, height: 1.5),
                        ),
                        const SizedBox(height: UISpace.space6),
                        Row(children: buttons(dialog)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _LoaderCard extends StatelessWidget {
  final String? message;

  const _LoaderCard({this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(UISpace.paddingL),
        decoration: BoxDecoration(
          color: AppColors.bgDefault,
          borderRadius: UIRadius.xl,
          boxShadow: Smart3D.shadow(SmartDepth.high),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(width: 32, height: 32, child: CircularProgressIndicator(strokeWidth: 3)),
            if (message != null) ...[
              const SizedBox(height: UISpace.space3),
              Text(message!, style: Theme.of(context).textTheme.labelLarge?.copyWith(color: AppColors.fgDefault)),
            ],
          ],
        ),
      ),
    );
  }
}
