import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:secondary_sales/core/presentation/smart/smart_button.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';

/// A clean white app bar: a rounded back button (only when there is somewhere to go back to), a
/// title with an optional subtitle under it, and [actions] — usually [SmartIconButton]s. A hairline
/// shadow appears once the page scrolls under it.
///
/// ```dart
/// Scaffold(
///   appBar: SmartAppBar(
///     title: 'Orders',
///     subtitle: '12 today',
///     actions: [SmartIconButton(icon: Icons.search_rounded, onPressed: _search)],
///   ),
/// )
/// ```
class SmartAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final String? subtitle;
  final List<Widget> actions;

  /// Replaces the back button.
  final Widget? leading;

  /// Runs instead of popping the page.
  final VoidCallback? onBack;
  final bool centerTitle;

  const SmartAppBar({
    super.key,
    required this.title,
    this.subtitle,
    this.actions = const [],
    this.leading,
    this.onBack,
    this.centerTitle = false,
  });

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final canPop = Navigator.of(context).canPop();
    final back = leading ??
        (canPop || onBack != null
            ? Padding(
                padding: const EdgeInsets.only(left: UISpace.space3),
                child: Center(
                  child: SmartIconButton(
                    icon: Icons.arrow_back_rounded,
                    tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                    onPressed: onBack ?? () => Navigator.of(context).maybePop(),
                  ),
                ),
              )
            : null);

    return AppBar(
      toolbarHeight: 64,
      backgroundColor: AppColors.bgDefault,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 3,
      shadowColor: AppColors.steel900.withValues(alpha: 0.15),
      systemOverlayStyle: SystemUiOverlayStyle.dark,
      automaticallyImplyLeading: false,
      leading: back,
      leadingWidth: back == null ? 0 : 56,
      titleSpacing: back == null ? UISpace.paddingM : UISpace.space3,
      centerTitle: centerTitle,
      title: Column(
        crossAxisAlignment: centerTitle ? CrossAxisAlignment.center : CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            style: text.titleMedium?.copyWith(color: AppColors.fgDefault, fontWeight: FontWeight.w700, fontSize: 18),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          if (subtitle != null)
            Text(
              subtitle!,
              style: text.labelMedium?.copyWith(color: AppColors.fgMuted, fontWeight: FontWeight.w500),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
        ],
      ),
      actions: [
        for (final action in actions)
          Padding(padding: const EdgeInsets.only(right: UISpace.space2), child: action),
        const SizedBox(width: UISpace.space2),
      ],
    );
  }
}
