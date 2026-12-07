import 'package:flutter/material.dart';
import 'package:secondary_sales/core/presentation/smart/smart.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';

/// One shortcut on the home.
class HomeAction {
  final IconData icon;
  final String label;
  final SmartTone tone;
  final VoidCallback onTap;

  const HomeAction({required this.icon, required this.label, required this.tone, required this.onTap});
}

/// The shortcuts as a row of raised tiles: a coloured icon badge over a short label. Four fit a
/// row; more wrap onto the next.
class HomeQuickActions extends StatelessWidget {
  final List<HomeAction> actions;

  const HomeQuickActions({super.key, required this.actions});

  static const int _perRow = 4;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = UISpace.space3;
        final width = (constraints.maxWidth - gap * (_perRow - 1)) / _perRow;

        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [for (final action in actions) SizedBox(width: width, child: _Tile(action: action))],
        );
      },
    );
  }
}

class _Tile extends StatelessWidget {
  final HomeAction action;

  const _Tile({required this.action});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: action.label,
      excludeSemantics: true,
      child: SmartCard(
        depth: SmartDepth.mid,
        onTap: action.onTap,
        padding: const EdgeInsets.symmetric(vertical: UISpace.space4, horizontal: UISpace.space1),
        child: Column(
          children: [
            SmartIconBadge(icon: action.icon, tone: action.tone, size: 44),
            const SizedBox(height: UISpace.space2),
            Text(
              action.label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: AppColors.fgDefault,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
