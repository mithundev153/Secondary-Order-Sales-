import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gbserp/core/presentation/smart/smart.dart';
import 'package:gbserp/core/routes/app_routes.dart';
import 'package:gbserp/core/theme/app_colors.dart';
import 'package:gbserp/features/notifications/presentation/cubit/notifications_cubit.dart';
import 'package:gbserp/l10n/app_localizations.dart';

/// The bell on the dashboard's top bar: a round white button with the unread count on a red badge
/// (9+ past nine). Opens the notifications page, which shares this [NotificationsCubit].
class NotificationBell extends StatelessWidget {
  final double size;

  const NotificationBell({super.key, this.size = 44});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final unread = context.select<NotificationsCubit, int>((cubit) => cubit.state.unread);

    return Semantics(
      button: true,
      label: l.notificationsBellLabel(unread),
      child: SmartPressable(
        onTap: () => Navigator.of(context).pushNamed(
          AppRoutes.notifications,
          arguments: context.read<NotificationsCubit>(),
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: size,
              height: size,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.bgDefault,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.borderDefault),
                boxShadow: Smart3D.shadow(SmartDepth.low, tint: AppColors.primary),
              ),
              child: Icon(
                unread > 0 ? Icons.notifications_active_outlined : Icons.notifications_none_rounded,
                color: AppColors.fgDefault,
                size: size * 0.5,
              ),
            ),
            if (unread > 0)
              Positioned(
                top: -2,
                right: -2,
                child: Container(
                  constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.danger,
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(color: AppColors.bgDefault, width: 2),
                  ),
                  child: Text(
                    unread > 9 ? '9+' : '$unread',
                    style: const TextStyle(
                      color: AppColors.fgInverse,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      height: 1.1,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
