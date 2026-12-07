import 'package:flutter/material.dart';
import 'package:secondary_sales/core/presentation/smart/dashboard/dashboard_section_card.dart';
import 'package:secondary_sales/core/presentation/smart/detail/detail_divided_list.dart';
import 'package:secondary_sales/core/presentation/smart/image_widgets/asset_svg_widget.dart';
import 'package:secondary_sales/core/presentation/smart/texts/bodys.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';
import 'package:secondary_sales/l10n/app_localizations.dart';

/// Who an order involves — the outlet or supplier, the distributor, the person who took it — as
/// [DetailContactRow]s under a [title], a hairline between each.
class DetailContactsCard extends StatelessWidget {
  final String title;
  final List<Widget> rows;

  const DetailContactsCard({super.key, required this.title, required this.rows});

  /// An address's lines on one line, skipping blank ones.
  static String oneLine(String address) =>
      address.split('\n').map((line) => line.trim()).where((line) => line.isNotEmpty).join(', ');

  /// An account role worded for display; an unrecognised one is shown as sent, tidied. Null when
  /// there is none.
  static String? roleLabel(AppLocalizations l, String? role) {
    final value = role?.trim() ?? '';
    switch (value) {
      case '':
        return null;
      case 'sales_officer':
        return l.salesOfficer;
      case 'distributor':
        return l.distributorLabel;
      case 'group_system':
        return l.orderDetailRoleSystemAdmin;
    }
    final words = value.replaceAll('_', ' ');
    return words[0].toUpperCase() + words.substring(1);
  }

  @override
  Widget build(BuildContext context) {
    return DashboardSectionCard(
      title: title,
      spacing: UISpace.space1,
      children: [DetailDividedList(spacing: UISpace.space3, leading: UISpace.space3, children: rows)],
    );
  }
}

/// A [DetailContactsCard] row: an avatar, a small label over the value — with an optional muted
/// [note] under it — and something at the end such as a code or a `DetailLinkAction`.
class DetailContactRow extends StatelessWidget {
  /// A [DetailIconAvatar] or [DetailInitialsAvatar].
  final Widget avatar;
  final String label;
  final String value;

  /// [AppColors.fgMuted] for a stand-in such as "Not assigned".
  final Color valueColor;

  /// A muted line under the value, such as the phone number a call link dials.
  final String? note;
  final Widget? trailing;

  const DetailContactRow({
    super.key,
    required this.avatar,
    required this.label,
    required this.value,
    this.valueColor = AppColors.fgDefault,
    this.note,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final end = trailing;
    final noteText = note;

    return Row(
      children: [
        avatar,
        const SizedBox(width: UISpace.space3),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Overline(label, color: AppColors.fgMuted),
              LabelBold(value, color: valueColor),
              if (noteText != null) Caption(noteText, color: AppColors.fgSoft),
            ],
          ),
        ),
        if (end != null) ...[const SizedBox(width: UISpace.space2), end],
      ],
    );
  }
}

/// A round avatar holding an icon, for a [DetailContactRow].
class DetailIconAvatar extends StatelessWidget {
  final String icon;
  final Color fill;
  final Color ink;

  /// Rings the avatar in [ink], as a distributor's is.
  final bool outlined;

  const DetailIconAvatar({super.key, required this.icon, required this.fill, required this.ink, this.outlined = false});

  static const double size = UISpace.space8 + UISpace.space1;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: fill,
        shape: BoxShape.circle,
        border: outlined ? Border.all(color: ink, width: UISpace.space0) : null,
      ),
      child: AssetSvgWidget(url: icon, width: UISpace.iconSm, height: UISpace.iconSm, color: ink),
    );
  }
}

/// A round avatar holding a person's initials, for a [DetailContactRow].
class DetailInitialsAvatar extends StatelessWidget {
  final String name;

  const DetailInitialsAvatar({super.key, required this.name});

  /// "Faisal Ahmed" → "FA".
  static String initialsOf(String name) => name
      .trim()
      .split(RegExp(r'\s+'))
      .where((word) => word.isNotEmpty)
      .take(2)
      .map((word) => word.characters.first.toUpperCase())
      .join();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: DetailIconAvatar.size,
      height: DetailIconAvatar.size,
      alignment: Alignment.center,
      decoration: const BoxDecoration(color: AppColors.bgMuted, shape: BoxShape.circle),
      child: LabelBold(initialsOf(name), color: AppColors.fgSoft, maxLines: 1),
    );
  }
}
