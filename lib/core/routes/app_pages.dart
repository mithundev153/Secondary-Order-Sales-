import 'package:flutter/material.dart';
import 'package:secondary_sales/core/offline/presentation/pages/sync_center_page.dart';
import 'package:secondary_sales/core/routes/app_routes.dart';
import 'package:secondary_sales/features/auth/presentation/pages/login_page.dart';
import 'package:secondary_sales/features/auth/presentation/pages/splash_page.dart';
import 'package:secondary_sales/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:secondary_sales/features/dashboard/presentation/pages/ui_kit_page.dart';
import 'package:secondary_sales/features/leave/presentation/pages/apply_leave_page.dart';
import 'package:secondary_sales/features/leave/presentation/pages/leave_requests_page.dart';
import 'package:secondary_sales/features/secondary_order/domain/entities/secondary_order_entities.dart';
import 'package:secondary_sales/features/secondary_order/presentation/pages/secondary_order_detail_page.dart';
import 'package:secondary_sales/features/secondary_order/presentation/pages/secondary_orders_page.dart';
import 'package:secondary_sales/features/secondary_order/presentation/pages/so_outlet_picker_page.dart';
import 'package:secondary_sales/features/secondary_order/presentation/pages/so_products_page.dart';
import 'package:secondary_sales/features/secondary_order/presentation/pages/so_success_page.dart';
// @generator:imports

/// Builds the page for each [AppRoutes] name. Every route carries its name in its settings, which
/// `SessionExpiryHandler` relies on to tell whether sign-in is already showing.
class AppPages {
  AppPages._();

  static Route<dynamic> generateRoute(RouteSettings settings) {
    final page = switch (settings.name) {
      AppRoutes.splash => const SplashPage(),
      AppRoutes.signIn => const LoginPage(),
      AppRoutes.dashboard => const DashboardPage(),
      AppRoutes.uiKit => const UiKitPage(),
      AppRoutes.syncCenter => const SyncCenterPage(),
      AppRoutes.leaveApply => const ApplyLeavePage(),
      AppRoutes.leaveRequests => const LeaveRequestsPage(),
      AppRoutes.soOutlets => const SoOutletPickerPage(),
      AppRoutes.soProducts when settings.arguments is Outlet => SoProductsPage(outlet: settings.arguments! as Outlet),
      AppRoutes.soSuccess when settings.arguments is SecondaryOrder => SoSuccessPage(
        order: settings.arguments! as SecondaryOrder,
      ),
      AppRoutes.soOrders => const SecondaryOrdersPage(),
      AppRoutes.soDetail when settings.arguments is int => SecondaryOrderDetailPage(orderId: settings.arguments! as int),
      // @generator:pages
      _ => const SplashPage(),
    };

    return MaterialPageRoute(builder: (_) => page, settings: settings);
  }
}
