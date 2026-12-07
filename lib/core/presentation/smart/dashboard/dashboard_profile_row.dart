import 'package:flutter/material.dart';
import 'package:secondary_sales/core/presentation/smart/dashboard/dashboard_avatar.dart';
import 'package:secondary_sales/core/presentation/smart/dashboard/dashboard_pressable.dart';
import 'package:secondary_sales/core/presentation/smart/texts/bodys.dart';
import 'package:secondary_sales/core/presentation/smart/texts/headline.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';

/// The top row of a dashboard's gradient header: the signed-in user's avatar (or [leading]), a
/// [title] over a [subtitle], and the round [actions] at the end. [DashboardHeader] and
/// [DashboardTabLayout] show who is signed in in it.
class DashboardProfileRow extends StatelessWidget {
  /// Whose initials the avatar shows.
  final String name;
  final DashboardAvatarShape avatarShape;

  /// Opens the side menu from the avatar; without it the avatar is only a picture.
  final VoidCallback? onAvatarTap;
  final String? avatarSemanticLabel;

  /// Takes the avatar's place, e.g. a back button on a screen pushed on its own.
  final Widget? leading;

  final String title;

  /// Under the [title]; hidden when empty.
  final String subtitle;

  /// Makes the title and subtitle a button, e.g. to pick the day they describe.
  final VoidCallback? onTitleTap;

  /// What [onTitleTap] does, for screen readers.
  final String? titleHint;

  /// Round buttons at the end, e.g. [DashboardHeaderIcon] and the bell.
  final List<Widget> actions;

  const DashboardProfileRow({
    super.key,
    required this.name,
    this.avatarShape = DashboardAvatarShape.roundedSquare,
    this.onAvatarTap,
    this.avatarSemanticLabel,
    this.leading,
    required this.title,
    this.subtitle = '',
    this.onTitleTap,
    this.titleHint,
    this.actions = const [],
  });

  Widget _avatar() {
    final avatar = DashboardAvatar(initials: DashboardAvatar.initialsOf(name), shape: avatarShape);
    final tap = onAvatarTap;
    if (tap == null) return ExcludeSemantics(child: avatar);
    return Semantics(
      button: true,
      label: avatarSemanticLabel,
      child: DashboardPressable(onTap: tap, child: avatar),
    );
  }

  @override
  Widget build(BuildContext context) {
    const onDark = AppColors.fgInverse;
    Widget heading = LayoutBuilder(
      // FittedBox only shrinks the two lines at very large text sizes; the width cap still lets
      // a long title ellipsize.
      builder: (context, constraints) => FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: constraints.maxWidth),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TitleSmall(title, color: onDark, maxLines: 1, overflow: TextOverflow.ellipsis),
              if (subtitle.isNotEmpty)
                Caption(subtitle, color: onDark.withValues(alpha: 0.85), maxLines: 1, overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
      ),
    );
    final titleTap = onTitleTap;
    if (titleTap != null) {
      heading = Semantics(
        button: true,
        hint: titleHint,
        child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: titleTap, child: heading),
      );
    }

    return Row(
      children: [
        leading ?? _avatar(),
        const SizedBox(width: UISpace.space3),
        Expanded(child: heading),
        for (final action in actions) ...[
          const SizedBox(width: UISpace.space3),
          action,
        ],
      ],
    );
  }
}
