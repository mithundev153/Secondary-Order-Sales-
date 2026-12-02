import 'package:flutter/material.dart';
import 'package:job_play/core/presentation/smart/dashboard/dashboard_pressable.dart';
import 'package:job_play/core/presentation/smart/image_widgets/asset_svg_widget.dart';
import 'package:job_play/core/presentation/smart/texts/bodys.dart';
import 'package:job_play/core/presentation/smart/texts/headline.dart';
import 'package:job_play/core/theme/app_colors.dart';
import 'package:job_play/core/utils/asset_icons.dart';
import 'package:job_play/core/utils/ui_spacing.dart';
import 'package:job_play/l10n/app_localizations.dart';
import 'package:job_play/core/presentation/smart/smart_depth.dart';

/// Who the order is with — the outlet, or the supplier of a purchase order — on a frosted panel at
/// the foot of a v2 detail header, with a call button when there is a number to call.
class DetailHeroPartyCard extends StatelessWidget {
  /// The party's kind, e.g. [AssetIcons.storefront] or [AssetIcons.factoryBuilding].
  final String icon;
  final String name;

  /// A muted line under the name, such as the outlet's code and market. Empty leaves it out.
  final String subtitle;

  /// Null hides the call button, e.g. when there is no phone number.
  final VoidCallback? onCall;

  const DetailHeroPartyCard({super.key, required this.icon, required this.name, this.subtitle = '', this.onCall});

  static const double _tileSize = UISpace.space10 + UISpace.space1;
  static const double _tileIcon = UISpace.space5 + UISpace.space0;
  static const double _callIcon = UISpace.space4 + UISpace.space0;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    const onDark = AppColors.fgInverse;
    final call = onCall;

    return Smart3DBox(
      radius: UIRadius.xlPlus,
      sheen: false,
      child: Container(
        padding: const EdgeInsets.all(UISpace.space3),
        decoration: BoxDecoration(
          color: onDark.withValues(alpha: 0.10),
          borderRadius: UIRadius.xlPlus,
          border: Border.all(color: onDark.withValues(alpha: 0.16)),
        ),
        child: Row(
          children: [
            ExcludeSemantics(
              child: Container(
                width: _tileSize,
                height: _tileSize,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: onDark.withValues(alpha: 0.16), borderRadius: UIRadius.lgPlus),
                child: AssetSvgWidget(url: icon, width: _tileIcon, height: _tileIcon, color: onDark),
              ),
            ),
            const SizedBox(width: UISpace.space3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TitleSmall(name, color: onDark, maxLines: 1, overflow: TextOverflow.ellipsis),
                  if (subtitle.isNotEmpty) ...[
                    const SizedBox(height: UISpace.hairline),
                    Caption(subtitle, color: AppColors.brand100, maxLines: 1, overflow: TextOverflow.ellipsis),
                  ],
                ],
              ),
            ),
            if (call != null) ...[
              const SizedBox(width: UISpace.space3),
              Semantics(
                button: true,
                label: l.orderDetailCallName(name),
                excludeSemantics: true,
                child: DashboardPressable(
                  onTap: call,
                  child: Container(
                    width: _tileSize,
                    height: _tileSize,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(color: AppColors.bgDefault, shape: BoxShape.circle),
                    child: const AssetSvgWidget(
                      url: AssetIcons.phone,
                      width: _callIcon,
                      height: _callIcon,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
