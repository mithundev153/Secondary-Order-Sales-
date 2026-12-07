import 'package:flutter/material.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';

/// A small all-caps heading between groups of the UI kit.
class UiKitSection extends StatelessWidget {
  final String title;

  const UiKitSection(this.title, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: UISpace.space6, bottom: UISpace.space3),
      child: Text(
        title.toUpperCase(),
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: AppColors.fgMuted,
          letterSpacing: 1.2,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

/// One widget in the kit, with its class name above it so it is easy to find in code.
class UiKitDemo extends StatelessWidget {
  final String name;
  final Widget child;

  const UiKitDemo(this.name, {super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: UISpace.space4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            name,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: AppColors.primary,
              fontFamily: 'monospace',
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: UISpace.space2),
          child,
        ],
      ),
    );
  }
}

/// A ListView with the kit's padding.
class UiKitList extends StatelessWidget {
  final List<Widget> children;

  const UiKitList({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(UISpace.paddingM, 0, UISpace.paddingM, UISpace.space10),
      children: children,
    );
  }
}
