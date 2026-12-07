import 'package:flutter/widgets.dart';
import 'package:secondary_sales/core/presentation/smart/dashboard/dashboard_avatar.dart';

/// What a role dashboard's list tab (purchase, sales, approvals…) shows in its blue gradient
/// header, matching the [DashboardHeader] the home and stock tabs open with: who is signed in, the
/// offline notice, the tab's [title] with an optional [badge], and an optional [bottom] row on the
/// gradient, such as the list's search field.
///
/// [DashboardTabLayout] draws it: the profile row stays pinned, and the rest collapses away as the
/// tab's list scrolls, as the stock tab's title does.
@immutable
class DashboardTabHeader {
  /// Whose initials the avatar shows, and the profile row's title.
  final String name;

  /// Under [name], e.g. the user's role.
  final String subtitle;
  final DashboardAvatarShape avatarShape;

  /// Opens the side menu from the avatar; without it the avatar is only a picture.
  final VoidCallback? onAvatarTap;
  final String? avatarSemanticLabel;

  /// Round buttons at the end of the profile row, e.g. the bell.
  final List<Widget> actions;

  /// Shown under the profile row while offline.
  final String? offlineText;

  final String title;

  /// A short figure in a pill beside the [title], e.g. how many rows the list holds.
  final String? badge;

  /// A row on the gradient under the title, e.g. the search field.
  final Widget? bottom;

  /// Shows the loading bar under the profile row.
  final bool isLoading;

  const DashboardTabHeader({
    required this.name,
    this.subtitle = '',
    this.avatarShape = DashboardAvatarShape.roundedSquare,
    this.onAvatarTap,
    this.avatarSemanticLabel,
    this.actions = const [],
    this.offlineText,
    required this.title,
    this.badge,
    this.bottom,
    this.isLoading = false,
  });
}
