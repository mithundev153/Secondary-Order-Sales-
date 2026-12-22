import 'package:flutter/widgets.dart';

/// Shows [skeleton] while [loading] and cross-fades to [child] when the content arrives, with
/// the height easing between the two so nothing below jumps. [child] is only built once it is
/// shown, so it may read data that does not exist while loading.
class SkeletonSwitcher extends StatelessWidget {
  final bool loading;
  final Widget skeleton;
  final WidgetBuilder child;

  const SkeletonSwitcher({super.key, required this.loading, required this.skeleton, required this.child});

  static const Duration _fade = Duration(milliseconds: 360);

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final duration = reduced ? Duration.zero : _fade;

    return AnimatedSize(
      duration: duration,
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      child: AnimatedSwitcher(
        duration: duration,
        switchInCurve: Curves.easeOut,
        switchOutCurve: Curves.easeIn,
        layoutBuilder: (current, previous) => Stack(
          alignment: Alignment.topCenter,
          children: [...previous, ?current],
        ),
        child: loading
            ? KeyedSubtree(key: const ValueKey(true), child: skeleton)
            : KeyedSubtree(
                key: const ValueKey(false),
                child: Builder(builder: child),
              ),
      ),
    );
  }
}
