import 'package:flutter/material.dart';
import 'package:secondary_sales/core/presentation/smart/dashboard/dashboard_avatar.dart';
import 'package:secondary_sales/core/presentation/smart/dashboard/dashboard_entrance.dart';
import 'package:secondary_sales/core/presentation/smart/dashboard/dashboard_header_gradient.dart';
import 'package:secondary_sales/core/presentation/smart/dashboard/dashboard_pressable.dart';
import 'package:secondary_sales/core/presentation/smart/dashboard/dashboard_tone.dart';
import 'package:secondary_sales/core/presentation/smart/image_widgets/asset_svg_widget.dart';
import 'package:secondary_sales/core/presentation/smart/image_widgets/brand_watermark.dart';
import 'package:secondary_sales/core/presentation/smart/texts/bodys.dart';
import 'package:secondary_sales/core/presentation/smart/texts/headline.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/theme/app_shadows.dart';
import 'package:secondary_sales/core/utils/asset_icons.dart';
import 'package:secondary_sales/core/utils/asset_images.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';
import 'package:secondary_sales/l10n/app_localizations.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// Something the side menu opens: an SVG [icon] on its [tone]'s tint, a [label] and a line on
/// what it is for.
class DashboardDrawerAction {
  /// Put on the action's row, e.g. for a test to find it.
  final Key? key;
  final String icon;
  final DashboardTone tone;
  final String label;
  final String subtitle;
  final VoidCallback onTap;

  const DashboardDrawerAction({
    this.key,
    required this.icon,
    this.tone = DashboardTone.brand,
    required this.label,
    required this.subtitle,
    required this.onTap,
  });
}

/// A line of the signed-in user's profile on the side menu's header: an SVG [icon] and the
/// [value]. [label] names it for screen readers.
class DashboardDrawerDetail {
  final String icon;
  final String label;
  final String value;

  const DashboardDrawerDetail({required this.icon, required this.label, required this.value});
}

/// A titled group of the side menu's actions, drawn as one card.
class DashboardDrawerSection {
  final String title;
  final List<DashboardDrawerAction> actions;

  const DashboardDrawerSection({required this.title, required this.actions});
}

/// Side menu of a role dashboard, opened from the avatar on its header: who is signed in on the
/// header gradient — tapping them opens the [profileAction], when there is one — with their
/// profile [details], the [primaryAction] as a solid tile, and the [sections] under it, then the
/// app's name and version, with the [footerAction] pinned at the bottom. The brand mark sits faintly
/// behind the header.
class DashboardDrawer extends StatelessWidget {
  final String name;

  /// Match the role's header so the avatar reads the same in both places.
  final DashboardAvatarShape avatarShape;

  /// Under the name, e.g. the role; hidden when empty.
  final String subtitle;

  /// Basic profile lines under the name, e.g. ID and phone; the panel is hidden when empty.
  final List<DashboardDrawerDetail> details;

  /// What tapping the signed-in user on the header opens, e.g. switching accounts: its icon
  /// trails the name in a frosted circle, and its label and subtitle are read to screen readers.
  /// Without one the header is a plain label.
  final DashboardDrawerAction? profileAction;
  final DashboardDrawerAction? primaryAction;
  final List<DashboardDrawerSection> sections;

  /// Pinned under the menu so it stays in view however far the menu scrolls, e.g. logout: a
  /// button in its tone, its subtitle read only by screen readers.
  final DashboardDrawerAction? footerAction;

  const DashboardDrawer({
    super.key,
    required this.name,
    this.avatarShape = DashboardAvatarShape.roundedSquare,
    this.subtitle = '',
    this.details = const [],
    this.profileAction,
    this.primaryAction,
    required this.sections,
    this.footerAction,
  });

  static const double _avatarSize = UISpace.space12;

  /// Closes the drawer, then runs [action] from the page underneath it, whose context outlives
  /// the drawer's.
  static void closeThen(BuildContext context, void Function(BuildContext pageContext) action) {
    final navigator = Navigator.of(context);
    final pageContext = navigator.context;
    navigator.pop();
    action(pageContext);
  }

  /// Closes the drawer, then opens [route].
  static void push(BuildContext context, String route, {Object? arguments}) =>
      closeThen(context, (page) => Navigator.of(page).pushNamed(route, arguments: arguments));

  @override
  Widget build(BuildContext context) {
    final profile = profileAction;
    final primary = primaryAction;
    final footer = footerAction;
    // The primary tile enters first, then each section in turn.
    final firstSection = primary == null ? 0 : 1;

    final identity = Row(
      children: [
        DashboardAvatar(initials: DashboardAvatar.initialsOf(name), size: _avatarSize, shape: avatarShape),
        const SizedBox(width: UISpace.space3),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TitleSmall(
                name,
                color: AppColors.fgInverse,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              if (subtitle.isNotEmpty)
                Caption(
                  subtitle,
                  color: AppColors.fgInverse.withValues(alpha: 0.85),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
            ],
          ),
        ),
        if (profile != null) ...[
          const SizedBox(width: UISpace.space2),
          _ProfileActionIcon(icon: profile.icon),
        ],
      ],
    );

    return Drawer(
      backgroundColor: AppColors.bg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Stack(
            children: [
              const Positioned.fill(child: DashboardHeaderGradient(watermark: BrandWatermark.drawer())),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  UISpace.paddingM,
                  MediaQuery.paddingOf(context).top + UISpace.space5,
                  UISpace.paddingM,
                  UISpace.space5,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (profile == null)
                      identity
                    else
                      Semantics(
                        button: true,
                        label: profile.label,
                        hint: profile.subtitle,
                        child: DashboardPressable(key: profile.key, onTap: profile.onTap, child: identity),
                      ),
                    if (details.isNotEmpty) ...[
                      const SizedBox(height: UISpace.space4),
                      _DetailsPanel(details: details),
                    ],
                  ],
                ),
              ),
            ],
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                UISpace.paddingM,
                UISpace.space4,
                UISpace.paddingM,
                // The footer, when there is one, clears the bottom inset itself.
                (footer == null ? MediaQuery.paddingOf(context).bottom : 0) + UISpace.space6,
              ),
              children: [
                if (primary != null) ...[
                  DashboardEntrance(index: 0, child: _PrimaryTile(action: primary)),
                  const SizedBox(height: UISpace.space6),
                ],
                for (final (i, section) in sections.indexed) ...[
                  if (i > 0) const SizedBox(height: UISpace.space6),
                  _Section(index: firstSection + i, section: section),
                ],
                const SizedBox(height: UISpace.space6),
                const _BrandFooter(),
              ],
            ),
          ),
          if (footer != null) _FooterButton(action: footer),
        ],
      ),
    );
  }
}

/// The [DashboardDrawer.footerAction], pinned under the scrolling menu so it is always in view.
class _FooterButton extends StatelessWidget {
  final DashboardDrawerAction action;

  const _FooterButton({required this.action});

  @override
  Widget build(BuildContext context) {
    final tone = action.tone;

    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.bgDefault,
        border: Border(
          top: BorderSide(color: AppColors.borderDefault, width: UISpace.hairline),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          UISpace.paddingM,
          UISpace.space3,
          UISpace.paddingM,
          MediaQuery.paddingOf(context).bottom + UISpace.space3,
        ),
        child: Semantics(
          button: true,
          hint: action.subtitle,
          child: DashboardPressable(
            onTap: action.onTap,
            child: Container(
              key: action.key,
              height: UISpace.controlMd,
              decoration: BoxDecoration(
                color: tone.soft,
                borderRadius: UIRadius.lg,
                border: Border.all(color: tone.strong.withValues(alpha: 0.24)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AssetSvgWidget(url: action.icon, width: UISpace.iconMd, height: UISpace.iconMd, color: tone.ink),
                  const SizedBox(width: UISpace.space2),
                  LabelBold(action.label, color: tone.ink),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The app icon, name and version at the end of the menu, muted on the menu's light ground.
class _BrandFooter extends StatelessWidget {
  const _BrandFooter();

  /// Read once and shared by every drawer opened after it.
  static final Future<PackageInfo> _packageInfo = PackageInfo.fromPlatform();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        ClipRRect(
          borderRadius: UIRadius.sm,
          child: Image.asset(AssetImages.logo, width: UISpace.space8, height: UISpace.space8),
        ),
        const SizedBox(width: UISpace.space2),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            LabelBold(l.appName, color: AppColors.fgMuted),
            FutureBuilder<PackageInfo>(
              future: _packageInfo,
              builder: (context, snapshot) {
                final version = snapshot.data?.version;
                return Caption(version == null ? '' : l.appVersion(version), color: AppColors.fgMuted);
              },
            ),
          ],
        ),
      ],
    );
  }
}

/// The [DashboardDrawer.profileAction]'s icon at the end of the header's name, in a frosted circle
/// like the details panel under it.
class _ProfileActionIcon extends StatelessWidget {
  final String icon;

  const _ProfileActionIcon({required this.icon});

  @override
  Widget build(BuildContext context) {
    const onDark = AppColors.fgInverse;

    return Container(
      width: UISpace.space8,
      height: UISpace.space8,
      decoration: BoxDecoration(
        color: onDark.withValues(alpha: 0.14),
        shape: BoxShape.circle,
        border: Border.all(color: onDark.withValues(alpha: 0.24)),
      ),
      alignment: Alignment.center,
      child: AssetSvgWidget(url: icon, width: UISpace.iconSm, height: UISpace.iconSm, color: onDark),
    );
  }
}

/// The user's profile lines on a frosted panel over the header gradient.
class _DetailsPanel extends StatelessWidget {
  final List<DashboardDrawerDetail> details;

  const _DetailsPanel({required this.details});

  @override
  Widget build(BuildContext context) {
    const onDark = AppColors.fgInverse;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: UISpace.space3, vertical: UISpace.space3),
      decoration: BoxDecoration(
        color: onDark.withValues(alpha: 0.1),
        borderRadius: UIRadius.lg,
        border: Border.all(color: onDark.withValues(alpha: 0.16)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, detail) in details.indexed) ...[
            if (i > 0) const SizedBox(height: UISpace.space2),
            Semantics(
              label: '${detail.label}: ${detail.value}',
              excludeSemantics: true,
              child: Row(
                children: [
                  AssetSvgWidget(
                    url: detail.icon,
                    width: UISpace.iconSm,
                    height: UISpace.iconSm,
                    color: onDark.withValues(alpha: 0.75),
                  ),
                  const SizedBox(width: UISpace.space2),
                  Expanded(
                    child: Caption(detail.value, color: onDark, maxLines: 1, overflow: TextOverflow.ellipsis),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// An overline title over a card of action rows.
class _Section extends StatelessWidget {
  final int index;
  final DashboardDrawerSection section;

  const _Section({required this.index, required this.section});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: UISpace.space1, bottom: UISpace.space2),
          child: Overline(section.title.toUpperCase(), color: AppColors.fgMuted),
        ),
        DashboardEntrance(
          index: index,
          child: Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: AppColors.bgDefault,
              borderRadius: UIRadius.xxl,
              border: Border.all(color: AppColors.borderDefault),
            ),
            child: Column(
              children: [
                for (final (i, action) in section.actions.indexed) ...[
                  if (i > 0)
                    const Divider(
                      height: UISpace.hairline,
                      thickness: UISpace.hairline,
                      indent: UISpace.space4 + _ActionRow.iconBox + UISpace.space3,
                      color: AppColors.borderDefault,
                    ),
                  _ActionRow(key: action.key, action: action),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// The menu's main call to action, a solid tile in its tone.
class _PrimaryTile extends StatelessWidget {
  final DashboardDrawerAction action;

  const _PrimaryTile({required this.action});

  @override
  Widget build(BuildContext context) {
    const onTone = AppColors.fgInverse;

    return Semantics(
      button: true,
      child: DashboardPressable(
        onTap: action.onTap,
        child: Container(
          key: action.key,
          padding: const EdgeInsets.all(UISpace.space4),
          decoration: BoxDecoration(
            color: action.tone.strong,
            borderRadius: UIRadius.xxl,
            boxShadow: AppShadows.shadow2,
          ),
          child: Row(
            children: [
              Container(
                width: _ActionRow.iconBox,
                height: _ActionRow.iconBox,
                decoration: BoxDecoration(color: onTone.withValues(alpha: 0.16), borderRadius: UIRadius.md),
                alignment: Alignment.center,
                child: AssetSvgWidget(url: action.icon, width: UISpace.iconMd, height: UISpace.iconMd, color: onTone),
              ),
              const SizedBox(width: UISpace.space3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    LabelBold(action.label, color: onTone),
                    Caption(action.subtitle, color: onTone.withValues(alpha: 0.85)),
                  ],
                ),
              ),
              const SizedBox(width: UISpace.space2),
              const AssetSvgWidget(
                url: AssetIcons.arrowRight,
                width: UISpace.iconMd,
                height: UISpace.iconMd,
                color: onTone,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionRow extends StatelessWidget {
  final DashboardDrawerAction action;

  const _ActionRow({super.key, required this.action});

  static const double iconBox = UISpace.space10;

  @override
  Widget build(BuildContext context) {
    final tone = action.tone;
    return Semantics(
      button: true,
      child: DashboardPressable(
        onTap: action.onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: UISpace.space4, vertical: UISpace.space3),
          child: Row(
            children: [
              Container(
                width: iconBox,
                height: iconBox,
                decoration: BoxDecoration(color: tone.soft, borderRadius: UIRadius.md),
                alignment: Alignment.center,
                child: AssetSvgWidget(url: action.icon, width: UISpace.iconMd, height: UISpace.iconMd, color: tone.ink),
              ),
              const SizedBox(width: UISpace.space3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    LabelBold(action.label, maxLines: 1, overflow: TextOverflow.ellipsis),
                    Caption(action.subtitle, color: AppColors.fgMuted, maxLines: 2, overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
              const SizedBox(width: UISpace.space2),
              const AssetSvgWidget(
                url: AssetIcons.chevronRight,
                width: UISpace.iconSm,
                height: UISpace.iconSm,
                color: AppColors.fgMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
