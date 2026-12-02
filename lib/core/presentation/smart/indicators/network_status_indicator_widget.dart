import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:job_play/core/common/connectivity/connectivity_cubit.dart';
import 'package:job_play/core/common/connectivity/connectivity_state.dart';
import 'package:job_play/core/presentation/smart/texts/bodys.dart';
import 'package:job_play/core/theme/app_colors.dart';
import 'package:job_play/core/utils/ui_spacing.dart';
import 'package:job_play/l10n/app_localizations.dart';

class NetworkStatusIndicatorWidget extends StatelessWidget {
  const NetworkStatusIndicatorWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    return BlocBuilder<ConnectivityCubit, ConnectivityState>(
      builder: (context, state) {
        final isOnline = state is ConnectivityOnline || state is ConnectivityInitial;

        final color = isOnline ? AppColors.green : AppColors.danger;
        final text = isOnline ? localizations.online : localizations.offline;

        return Container(
          padding: const EdgeInsets.symmetric(
            horizontal: UISpace.space3,
            vertical: UISpace.space1,
          ),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(UIRadius.radiusPill),
            border: Border.all(color: color.withValues(alpha: 0.3)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: UISpace.space2,
                height: UISpace.space2,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: UISpace.space2),
              Label(
                text,
                color: AppColors.fgInverse,
              ),
            ],
          ),
        );
      },
    );
  }
}
