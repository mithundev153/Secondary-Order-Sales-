import 'package:flutter/material.dart';
import 'package:secondary_sales/core/presentation/smart/dashboard/dashboard_motion.dart';

/// A dashboard card's place while it has no figures: its [skeleton] while they are on their way,
/// or the [error] card (a DashboardSectionErrorCard) once their load has failed, fading between
/// the two. Pass it as a SkeletonSwitcher's skeleton, which eases the height and fades to the
/// real card once a retry brings it in.
class DashboardCardPlaceholder extends StatelessWidget {
  final Widget skeleton;

  /// Shown instead of [skeleton]; null while nothing has failed.
  final Widget? error;

  const DashboardCardPlaceholder({super.key, required this.skeleton, this.error});

  @override
  Widget build(BuildContext context) {
    final failed = error;
    return AnimatedSwitcher(
      duration: DashboardMotion.of(context, DashboardMotion.quick),
      switchInCurve: DashboardMotion.emphasized,
      switchOutCurve: Curves.easeIn,
      layoutBuilder: (current, previous) => Stack(
        alignment: Alignment.topCenter,
        children: [...previous, ?current],
      ),
      child: failed == null
          ? KeyedSubtree(key: const ValueKey('skeleton'), child: skeleton)
          : KeyedSubtree(key: const ValueKey('error'), child: failed),
    );
  }
}
