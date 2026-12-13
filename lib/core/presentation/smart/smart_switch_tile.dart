import 'package:flutter/material.dart';
import 'package:gbserp/core/presentation/smart/texts/bodys.dart';
import 'package:gbserp/core/theme/app_colors.dart';
import 'package:gbserp/core/utils/ui_spacing.dart';

/// An on/off row: a title (and an optional hint under it) with a switch at the end; tapping
/// anywhere on the row flips it.
///
/// Use this instead of `SwitchListTile` inside a card: a `ListTile` paints its ink on the nearest
/// `Material`, so inside a white card (a `DecoratedBox`) Flutter warns "ListTile background color or
/// ink splashes may be invisible". This row has no `ListTile`, so it is safe in any card.
class SmartSwitchTile extends StatelessWidget {
  final String title;
  final String? subtitle;
  final bool value;

  /// Null shows the switch disabled.
  final ValueChanged<bool>? onChanged;

  const SmartSwitchTile({super.key, required this.title, this.subtitle, required this.value, this.onChanged});

  @override
  Widget build(BuildContext context) {
    final change = onChanged;
    final hint = subtitle;

    return Semantics(
      toggled: value,
      enabled: change != null,
      // Its own transparent Material, so the tap ripple shows inside a white card.
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: UIRadius.md,
          onTap: change == null ? null : () => change(!value),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: UISpace.space1),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Label(title),
                      if (hint != null && hint.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Caption(hint, color: AppColors.fgMuted),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: UISpace.space3),
                Switch.adaptive(value: value, activeTrackColor: AppColors.primary, onChanged: change),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
