import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:secondary_sales/core/common/localization/locale_cubit.dart';
import 'package:secondary_sales/core/presentation/smart/dashboard/dashboard_drawer.dart';
import 'package:secondary_sales/core/presentation/smart/dashboard/dashboard_tone.dart';
import 'package:secondary_sales/core/utils/asset_icons.dart';
import 'package:secondary_sales/l10n/app_localizations.dart';

/// The side menu's language switch: toggles the app between English and Bangla through
/// [LocaleCubit]. Its label names the language it switches to.
class LanguageDrawerAction {
  const LanguageDrawerAction._();

  static DashboardDrawerAction of(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return DashboardDrawerAction(
      icon: AssetIcons.languages,
      tone: DashboardTone.teal,
      label: l.switchLanguage,
      subtitle: l.switchLanguageHint,
      onTap: () {
        final locale = context.read<LocaleCubit>();
        locale.changeLanguage(locale.state.languageCode == 'en' ? 'bn' : 'en');
      },
    );
  }
}
