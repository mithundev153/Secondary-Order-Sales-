import 'package:flutter/material.dart';
import 'package:gbserp/core/offline/presentation/pages/sync_center_page.dart';
import 'package:gbserp/core/routes/app_routes.dart';
import 'package:gbserp/features/auth/presentation/pages/login_page.dart';
import 'package:gbserp/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:gbserp/features/dashboard/presentation/pages/ui_kit_page.dart';
import 'package:gbserp/features/sales_order/domain/entities/sales_order_entities.dart';
import 'package:gbserp/features/sales_order/presentation/pages/customer_picker_page.dart';
import 'package:gbserp/features/sales_order/presentation/pages/sales_order_confirm_page.dart';
import 'package:gbserp/features/sales_order/presentation/pages/sales_order_detail_page.dart';
import 'package:gbserp/features/sales_order/presentation/pages/sales_order_form_page.dart';
import 'package:gbserp/features/sales_order/presentation/pages/sales_orders_page.dart';
import 'package:gbserp/features/splash/presentation/pages/splash_page.dart';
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
      AppRoutes.salesCustomers => const CustomerPickerPage(),
      AppRoutes.salesOrderForm when settings.arguments is Customer => SalesOrderFormPage(
        customer: settings.arguments! as Customer,
      ),
      AppRoutes.salesOrderConfirm when settings.arguments is SalesOrder => SalesOrderConfirmPage(
        order: settings.arguments! as SalesOrder,
      ),
      AppRoutes.salesOrders => const SalesOrdersPage(),
      AppRoutes.salesOrderDetail when settings.arguments is int => SalesOrderDetailPage(
        orderId: settings.arguments! as int,
      ),
      // @generator:pages
      _ => const SplashPage(),
    };

    return MaterialPageRoute(builder: (_) => page, settings: settings);
  }
}
