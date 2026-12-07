import 'package:flutter/material.dart';
import 'package:secondary_sales/core/presentation/smart/texts/bodys.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';
import 'package:secondary_sales/l10n/app_localizations.dart';

/// The "need help?" line on one row, icon inline. It is a page footer: pass it as the
/// [Scaffold.bottomNavigationBar] so it stays pinned to the bottom, clear of the system inset.
class SupportMessageWidget extends StatelessWidget {
  const SupportMessageWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: UISpace.paddingL, vertical: UISpace.space2),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.phone_in_talk_outlined, size: UISpace.iconMd, color: AppColors.fgMuted),
            const SizedBox(width: UISpace.space2),
            Flexible(
              child: BodySmall(
                AppLocalizations.of(context)!.needHelpContactManager,
                color: AppColors.fgMuted,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
