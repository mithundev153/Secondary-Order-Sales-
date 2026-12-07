import 'package:flutter/material.dart';
import 'package:secondary_sales/core/common/auth/user_role.dart';
import 'package:secondary_sales/core/presentation/smart/texts/bodys.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';

/// The outline of a [DashboardAvatar]. Each role keeps one shape on its header, tab app bars and
/// side menu, so who is signed in reads the same everywhere and differs from the other roles.
enum DashboardAvatarShape {
  /// The sales officer's.
  circle,

  /// The distributor's.
  roundedSquare,

  /// The managers'.
  hexagon
  ;

  /// The shape [role]'s dashboard draws its avatar in.
  static DashboardAvatarShape forRole(UserRole role) => switch (role) {
    UserRole.salesOfficer => circle,
    UserRole.salesManager || UserRole.zonalManager || UserRole.regionalManager => hexagon,
    UserRole.distributor || UserRole.deliveryPerson => roundedSquare,
  };

  ShapeBorder border(BorderSide side) => switch (this) {
    circle => CircleBorder(side: side),
    roundedSquare => RoundedRectangleBorder(borderRadius: UIRadius.md, side: side),
    hexagon => StarBorder.polygon(side: side, sides: 6, pointRounding: 0.3),
  };
}

/// Who is signed in, as their initials on a dark tile ringed in white, for the header gradient
/// and the side menu.
class DashboardAvatar extends StatelessWidget {
  final String initials;
  final double size;
  final DashboardAvatarShape shape;

  const DashboardAvatar({
    super.key,
    required this.initials,
    this.size = defaultSize,
    this.shape = DashboardAvatarShape.roundedSquare,
  });

  /// The header's avatar; the side menu's is larger.
  static const double defaultSize = UISpace.space10 + UISpace.space0;

  /// Initials of the first two words of [name]: "Faisal Ahmed Khan" → "FA".
  static String initialsOf(String name) => name
      .trim()
      .split(RegExp(r'\s+'))
      .where((p) => p.isNotEmpty)
      .take(2)
      .map((p) => p.characters.first.toUpperCase())
      .join();

  @override
  Widget build(BuildContext context) {
    const onDark = AppColors.fgInverse;
    return Container(
      width: size,
      height: size,
      decoration: ShapeDecoration(
        color: AppColors.bgInverse,
        shape: shape.border(BorderSide(color: onDark.withValues(alpha: 0.85), width: UISpace.space0)),
      ),
      alignment: Alignment.center,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: LabelBold(initials, color: onDark),
      ),
    );
  }
}
