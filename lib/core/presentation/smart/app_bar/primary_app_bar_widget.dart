import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:secondary_sales/core/common/connectivity/connectivity_cubit.dart';
import 'package:secondary_sales/core/common/connectivity/connectivity_state.dart';
import 'package:secondary_sales/core/presentation/smart/buttons/button_token.dart';
import 'package:secondary_sales/core/presentation/smart/buttons/icon_button_widget.dart';
import 'package:secondary_sales/core/presentation/smart/dashboard/dashboard_header_gradient.dart';
import 'package:secondary_sales/core/presentation/smart/indicators/network_status_indicator_widget.dart';
import 'package:secondary_sales/core/presentation/smart/texts/bodys.dart';
import 'package:secondary_sales/core/presentation/smart/texts/headline.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';

class PrimaryAppBarWidget extends StatelessWidget implements PreferredSizeWidget {
  const PrimaryAppBarWidget({
    super.key,
    required this.title,
    this.subtitle,
    this.onBackPressed,
    this.showBackButton = true,
    this.showNetworkIndicator = false,
    this.backgroundColor,
    this.actions,
  });

  final String title;

  /// A second line under [title] — the date or reference the screen is scoped
  /// to. Left null, the bar renders exactly as it did before.
  final String? subtitle;

  final VoidCallback? onBackPressed;
  final bool showBackButton;
  final bool showNetworkIndicator;

  /// A solid fill. Left null, the bar wears the dashboard header's gradient.
  final Color? backgroundColor;
  final List<Widget>? actions;

  @override
  Size get preferredSize => const Size.fromHeight(60);

  @override
  Widget build(BuildContext context) {
    final canPop = Navigator.of(context).canPop();
    final shouldShowBackButton = showBackButton && canPop;

    final fill = backgroundColor;

    return AppBar(
      backgroundColor: fill ?? Colors.transparent,
      flexibleSpace: fill == null ? const DashboardHeaderGradient() : null,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      systemOverlayStyle: SystemUiOverlayStyle.light,
      elevation: 0,
      centerTitle: true,
      toolbarHeight: 90,
      automaticallyImplyLeading: false,

      /// =========================================================
      /// TITLE
      /// =========================================================
      title: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          HeadlineExtraSmall(
            title,
            color: AppColors.fgInverse,
            align: TextAlign.center,
          ),
          if (subtitle != null)
            Caption(
              subtitle,
              color: AppColors.fgInverse.withValues(alpha: 0.8),
              align: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
        ],
      ),

      /// =========================================================
      /// BACK BUTTON
      /// =========================================================
      leadingWidth: shouldShowBackButton ? 64 : 0,

      leading: shouldShowBackButton
          ? Center(
              child: IconButtonWidget(
                icon: Icon(
                  Icons.arrow_back_ios_rounded,
                  color: AppColors.fgInverse,
                ),
                onPressed: onBackPressed ?? () => Navigator.of(context).maybePop(),
                shape: AppIconButtonShape.circle,
                // Translucent on the gradient, like the dashboard header's round icons.
                backgroundColor: AppColors.fgInverse.withValues(alpha: 0.14),
              ),
            )
          : null,

      /// =========================================================
      /// ACTIONS
      /// =========================================================
      actions: [
        if (actions != null) ...actions!,
        if (showNetworkIndicator)
          const Center(
            child: Padding(
              padding: EdgeInsets.only(right: UISpace.paddingM),
              child: NetworkStatusIndicatorWidget(),
            ),
          ),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(0),
        child: BlocBuilder<ConnectivityCubit, ConnectivityState>(
          builder: (context, state) {
            final isOnline = state is ConnectivityOnline || state is ConnectivityInitial;
            if (isOnline) return const SizedBox.shrink();

            return Container(
              width: double.infinity,
              color: AppColors.danger,
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.wifi_off, color: AppColors.fgInverse, size: 14),
                  const SizedBox(width: UISpace.space2),
                  Eyebrow('NO INTERNET CONNECTION', color: AppColors.fgInverse),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
