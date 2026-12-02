import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:job_play/core/common/localization/locale_cubit.dart';
import 'package:job_play/core/presentation/smart/dashboard/dashboard_drawer.dart';
import 'package:job_play/core/presentation/smart/dashboard/dashboard_tone.dart';
import 'package:job_play/core/utils/asset_icons.dart';
import 'package:job_play/l10n/app_localizations.dart';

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
