import 'package:flutter/material.dart';
import 'package:secondary_sales/core/presentation/smart/dashboard/dashboard_tone.dart';
import 'package:secondary_sales/core/presentation/smart/image_widgets/asset_svg_widget.dart';
import 'package:secondary_sales/core/presentation/smart/texts/bodys.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';

/// A pill of text on a tone's soft fill, with no leading dot: band chips ("Healthy", "Over
/// max"), expiry tags and offer end dates. An optional [icon] (SVG asset) leads the text.
class DashboardTag extends StatelessWidget {
  final String text;
  final Color background;
  final Color ink;
  final String? icon;
  final DashboardTagSize size;

  const DashboardTag({
    super.key,
    required this.text,
    required this.background,
    required this.ink,
    this.icon,
    this.size = DashboardTagSize.medium,
  });

  DashboardTag.tone({
    super.key,
    required this.text,
    required DashboardTone tone,
    this.icon,
    this.size = DashboardTagSize.medium,
  }) : background = tone.soft,
       ink = tone.ink;

  @override
  Widget build(BuildContext context) {
    final iconAsset = icon;
    return Container(
      height: size.height,
      padding: EdgeInsets.symmetric(horizontal: size.padding),
      decoration: BoxDecoration(color: background, borderRadius: UIRadius.pill),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (iconAsset != null) ...[
            AssetSvgWidget(url: iconAsset, width: UISpace.iconXs, height: UISpace.iconXs, color: ink),
            const SizedBox(width: UISpace.space1),
          ],
          Flexible(
            child: CaptionBold(text, color: ink, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
        ],
      ),
    );
  }
}

/// Heights the design uses for its chips: 26 (header chips), 22, 20 and 18 (inline in rows).
enum DashboardTagSize {
  large(UISpace.space6 + UISpace.space0, UISpace.space2Half),
  medium(UISpace.space5 + UISpace.space0, UISpace.space2),
  small(UISpace.space5, UISpace.space2),
  tiny(UISpace.space4 + UISpace.space0, UISpace.space1Half)
  ;

  final double height;
  final double padding;

  const DashboardTagSize(this.height, this.padding);
}
