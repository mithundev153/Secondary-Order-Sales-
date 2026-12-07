import 'package:flutter/material.dart';
import 'package:secondary_sales/core/presentation/smart/smart.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';
import 'package:secondary_sales/l10n/app_localizations.dart';

/// What the account may do, from the login's `permissions`, grouped by area: "order.create" and
/// "order.view" become one "Order" row with Create and View chips.
class HomeAccessCard extends StatelessWidget {
  final List<String> permissions;

  const HomeAccessCard({super.key, required this.permissions});

  static String _words(String raw) => raw
      .split(RegExp(r'[_\-]'))
      .where((w) => w.isNotEmpty)
      .map((w) => w[0].toUpperCase() + w.substring(1))
      .join(' ');

  static const _tones = [SmartTone.brand, SmartTone.success, SmartTone.info, SmartTone.warning];

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final text = Theme.of(context).textTheme;

    final groups = <String, List<String>>{};
    for (final permission in permissions) {
      final dot = permission.indexOf('.');
      final area = dot < 0 ? permission : permission.substring(0, dot);
      final action = dot < 0 ? '' : permission.substring(dot + 1);
      groups.putIfAbsent(area, () => []).add(action);
    }
    final areas = groups.keys.toList()..sort();

    return SmartCard(
      icon: Icons.shield_outlined,
      iconTone: SmartTone.success,
      title: l.homeAccessTitle,
      subtitle: l.homeAccessSubtitle(permissions.length),
      child: areas.isEmpty
          ? Text(l.homeAccessEmpty, style: text.bodyMedium?.copyWith(color: AppColors.fgMuted))
          : Column(
              children: [
                for (var i = 0; i < areas.length; i++)
                  Padding(
                    padding: EdgeInsets.only(top: i == 0 ? 0 : UISpace.space3),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 96,
                          child: Padding(
                            padding: const EdgeInsets.only(top: UISpace.space1),
                            child: Text(
                              _words(areas[i]),
                              style: text.labelLarge?.copyWith(color: AppColors.fgDefault, fontWeight: FontWeight.w700),
                            ),
                          ),
                        ),
                        Expanded(
                          child: Wrap(
                            spacing: UISpace.space2,
                            runSpacing: UISpace.space2,
                            children: [
                              for (final action in groups[areas[i]]!)
                                SmartStatusChip(
                                  label: action.isEmpty ? _words(areas[i]) : _words(action),
                                  tone: _tones[i % _tones.length],
                                ),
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
