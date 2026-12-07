import 'dart:math';

import 'package:flutter/material.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/theme/app_shadows.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';

/// The white bar pinned under a v2 detail or review page, clear of the home indicator, holding the
/// step the user can take next — or a note on why there is none.
class DetailStickyFooter extends StatelessWidget {
  final Widget child;

  const DetailStickyFooter({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Container(
      padding: EdgeInsets.fromLTRB(
        UISpace.paddingM,
        UISpace.space3,
        UISpace.paddingM,
        max(UISpace.space5, bottomInset + UISpace.space2),
      ),
      decoration: const BoxDecoration(
        color: AppColors.bgDefault,
        border: Border(top: BorderSide(color: AppColors.borderDefault)),
        boxShadow: AppShadows.stickyFooter,
      ),
      child: child,
    );
  }
}
