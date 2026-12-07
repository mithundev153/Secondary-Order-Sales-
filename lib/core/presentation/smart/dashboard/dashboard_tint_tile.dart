import 'package:flutter/widgets.dart';
import 'package:secondary_sales/core/presentation/smart/dashboard/dashboard_tone.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';
import 'package:secondary_sales/core/presentation/smart/smart_depth.dart';

/// A tile on a tone's soft fill with the dashboard's decorative orb in its bottom-right corner.
class DashboardTintTile extends StatelessWidget {
  final DashboardTone tone;
  final Widget child;

  const DashboardTintTile({super.key, required this.tone, required this.child});

  static const double _orbSize = 56;
  static const double _orbOffset = -UISpace.space3Half;

  @override
  Widget build(BuildContext context) {
    return Smart3DBox(
      radius: UIRadius.lg,
      depth: SmartDepth.low,
      lipColor: Smart3D.darken(tone.soft, 0.06),
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(color: tone.soft, borderRadius: UIRadius.lg),
        child: Stack(
          children: [
            Positioned(
              right: _orbOffset,
              bottom: _orbOffset,
              child: Container(
                width: _orbSize,
                height: _orbSize,
                decoration: BoxDecoration(color: tone.orb, shape: BoxShape.circle),
              ),
            ),
            Padding(padding: const EdgeInsets.all(UISpace.space3), child: child),
          ],
        ),
      ),
    );
  }
}
