import 'package:flutter/material.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';

class AnimatedProgressBarWidget extends StatelessWidget {
  final double value; // 0.0 - 1.0
  final Color activeColor;
  final Color trackColor;
  final double minHeight;
  final Duration duration;

  const AnimatedProgressBarWidget({
    super.key,
    required this.value,
    required this.activeColor,
    required this.trackColor,
    this.minHeight = 7,
    this.duration = const Duration(milliseconds: 400),
  });

  @override
  Widget build(BuildContext context) {
    final clamped = value.clamp(0.0, 1.0);

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.maxWidth.isFinite ? constraints.maxWidth : 0.0;

        return Container(
          height: minHeight,
          width: double.infinity,
          decoration: BoxDecoration(
            color: trackColor,
            borderRadius: UIRadius.pill,
          ),
          child: Align(
            alignment: Alignment.centerLeft,
            child: AnimatedContainer(
              duration: duration,
              curve: Curves.easeOutCubic,
              height: minHeight,
              width: maxWidth * clamped,
              decoration: BoxDecoration(
                borderRadius: UIRadius.pill,
                color: activeColor,
              ),
            ),
          ),
        );
      },
    );
  }
}
