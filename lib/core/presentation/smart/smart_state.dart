import 'package:flutter/material.dart';
import 'package:secondary_sales/core/presentation/smart/smart_button.dart';
import 'package:secondary_sales/core/presentation/smart/smart_depth.dart';
import 'package:secondary_sales/core/presentation/smart/smart_tone.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';
import 'package:secondary_sales/l10n/app_localizations.dart';

/// Nothing to show: a big soft icon, a title, a line and an optional action.
class SmartEmptyState extends StatelessWidget {
  final IconData icon;
  final String? title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;

  const SmartEmptyState({
    super.key,
    this.icon = Icons.inbox_outlined,
    this.title,
    this.message,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return _StateBody(
      icon: icon,
      tone: SmartTone.brand,
      title: title ?? l.emptyTitle,
      message: message ?? l.emptyBody,
      action: actionLabel == null || onAction == null
          ? null
          : SmartButton.secondary(label: actionLabel!, expand: false, size: SmartButtonSize.md, onPressed: onAction),
    );
  }
}

/// Loading failed: what went wrong and a retry button.
class SmartErrorState extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;
  final String? title;

  const SmartErrorState({super.key, required this.message, this.onRetry, this.title});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return _StateBody(
      icon: Icons.cloud_off_rounded,
      tone: SmartTone.danger,
      title: title ?? l.errorTitle,
      message: message,
      action: onRetry == null
          ? null
          : SmartButton.outline(
              label: l.retry,
              icon: Icons.refresh_rounded,
              expand: false,
              size: SmartButtonSize.md,
              onPressed: onRetry,
            ),
    );
  }
}

/// Grey placeholder rows that pulse while the first page loads.
class SmartSkeletonList extends StatefulWidget {
  final int count;

  const SmartSkeletonList({super.key, this.count = 6});

  @override
  State<SmartSkeletonList> createState() => _SmartSkeletonListState();
}

class _SmartSkeletonListState extends State<SmartSkeletonList> with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
    lowerBound: 0.45,
  )..repeat(reverse: true);

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Widget bar(double widthFactor, double height) => FractionallySizedBox(
      widthFactor: widthFactor,
      alignment: Alignment.centerLeft,
      child: Container(
        height: height,
        decoration: const BoxDecoration(color: AppColors.steel100, borderRadius: UIRadius.sm),
      ),
    );

    return FadeTransition(
      opacity: _pulse,
      child: Column(
        children: [
          for (var i = 0; i < widget.count; i++)
            Container(
              margin: const EdgeInsets.only(bottom: UISpace.space3),
              padding: const EdgeInsets.all(UISpace.paddingM),
              decoration: BoxDecoration(
                gradient: Smart3D.surface(AppColors.bgDefault),
                boxShadow: Smart3D.shadow(SmartDepth.low),
                borderRadius: UIRadius.xl,
                border: Border.all(color: AppColors.borderDefault),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: const BoxDecoration(color: AppColors.steel100, borderRadius: UIRadius.md),
                  ),
                  const SizedBox(width: UISpace.space3),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        bar(0.6, 14),
                        const SizedBox(height: UISpace.space2),
                        bar(0.35, 10),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _StateBody extends StatelessWidget {
  final IconData icon;
  final SmartTone tone;
  final String title;
  final String message;
  final Widget? action;

  const _StateBody({required this.icon, required this.tone, required this.title, required this.message, this.action});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(UISpace.space8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                gradient: Smart3D.surface(tone.soft, strength: 2),
                shape: BoxShape.circle,
                border: Border.all(color: Smart3D.darken(tone.soft, 0.05)),
                boxShadow: Smart3D.glow(tone.strong, alpha: 0.22, blur: 24),
              ),
              foregroundDecoration: Smart3D.sheen(BorderRadius.circular(44), alpha: 0.7),
              child: Icon(icon, size: 40, color: tone.strong),
            ),
            const SizedBox(height: UISpace.space5),
            Text(
              title,
              textAlign: TextAlign.center,
              style: text.titleMedium?.copyWith(color: AppColors.fgDefault, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: UISpace.space2),
            Text(
              message,
              textAlign: TextAlign.center,
              style: text.bodyMedium?.copyWith(color: AppColors.fgMuted, height: 1.5),
            ),
            if (action != null) ...[const SizedBox(height: UISpace.space5), action!],
          ],
        ),
      ),
    );
  }
}
