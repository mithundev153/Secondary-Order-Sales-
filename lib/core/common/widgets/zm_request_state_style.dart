import 'package:flutter/material.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';

class ZmRequestStateStyle {
  final Color color;
  final IconData icon;

  const ZmRequestStateStyle({required this.color, required this.icon});

  factory ZmRequestStateStyle.fromState(String state) {
    switch (state) {
      case 'awaiting_manager':
        return const ZmRequestStateStyle(
          color: AppColors.primary,
          icon: Icons.hourglass_top,
        );
      case 'approved':
        return const ZmRequestStateStyle(
          color: AppColors.success,
          icon: Icons.check_circle_outline,
        );
      case 'rejected':
        return const ZmRequestStateStyle(
          color: AppColors.danger,
          icon: Icons.cancel_outlined,
        );
      case 'pending':
        return const ZmRequestStateStyle(
          color: AppColors.warning,
          icon: Icons.hourglass_top,
        );
      case 'verified':
        return const ZmRequestStateStyle(
          color: AppColors.success,
          icon: Icons.verified_user_outlined,
        );
      case 'resolved':
        return const ZmRequestStateStyle(
          color: AppColors.success,
          icon: Icons.task_alt,
        );
      case 'locked':
        return const ZmRequestStateStyle(
          color: AppColors.danger,
          icon: Icons.lock_outline,
        );
      case 'otp_active':
        return const ZmRequestStateStyle(
          color: AppColors.primary,
          icon: Icons.key_outlined,
        );
      default:
        return ZmRequestStateStyle(
          color: AppColors.fgMuted,
          icon: Icons.info_outline,
        );
    }
  }
}
