import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gbserp/core/offline/presentation/pages/sync_center_page.dart';
import 'package:gbserp/core/routes/app_routes.dart';
import 'package:gbserp/features/auth/presentation/pages/change_password_page.dart';
import 'package:gbserp/features/customer_request/presentation/pages/customer_request_form_page.dart';
import 'package:gbserp/features/customer_request/presentation/pages/customer_requests_page.dart';
import 'package:gbserp/features/customers/presentation/cubit/customers_cubits.dart';
import 'package:gbserp/features/customers/presentation/pages/my_customers_page.dart';
import 'package:gbserp/features/sales_order/presentation/pages/approvals_page.dart';
import 'package:gbserp/features/auth/presentation/pages/forgot_password_page.dart';
import 'package:gbserp/features/auth/presentation/pages/login_page.dart';
import 'package:gbserp/features/splash/presentation/pages/splash_page.dart';
import 'package:gbserp/features/dashboard/presentation/pages/ui_kit_page.dart';
import 'package:gbserp/features/role_home/presentation/pages/role_home_page.dart';
import 'package:gbserp/features/notifications/presentation/cubit/notifications_cubit.dart';
import 'package:gbserp/features/notifications/presentation/pages/notifications_page.dart';
import 'package:gbserp/features/sales_order/domain/entities/sales_order_entities.dart';
import 'package:gbserp/features/sales_order/presentation/pages/sales_order_confirm_page.dart';
import 'package:gbserp/features/sales_order/presentation/pages/sales_order_detail_page.dart';
import 'package:gbserp/features/sales_order/presentation/pages/sales_order_form_page.dart';
import 'package:gbserp/features/sales_order/presentation/pages/sales_orders_page.dart';
// @generator:imports

/// Builds the page for each [AppRoutes] name. Every route carries its name in its settings, which
/// `SessionExpiryHandler` relies on to tell whether sign-in is already showing.
class AppPages {
  AppPages._();

  static Route<dynamic> generateRoute(RouteSettings settings) {
    final page = switch (settings.name) {
      AppRoutes.splash => const SplashPage(),
      AppRoutes.signIn => const LoginPage(),
      AppRoutes.forgotPassword => ForgotPasswordPage(username: settings.arguments is String ? settings.arguments! as String : ''),
      AppRoutes.changePassword => const ChangePasswordPage(),
      // The signed-in user's role decides which app opens.
      AppRoutes.dashboard => const RoleHomePage(),
      AppRoutes.uiKit => const UiKitPage(),
      AppRoutes.syncCenter => const SyncCenterPage(),
      AppRoutes.customerRequests => const CustomerRequestsPage(),
      AppRoutes.customerRequestForm => const CustomerRequestFormPage(),
      AppRoutes.myCustomers => MyCustomersPage(
        filter: settings.arguments is CustomerFilter ? settings.arguments! as CustomerFilter : CustomerFilter.all,
      ),
      AppRoutes.approvals => const ApprovalsPage(),
      // A customer to start on, or an earlier order to order again.
      AppRoutes.salesOrderForm => switch (settings.arguments) {
        final EditOrderArgs edit => SalesOrderFormPage(editOf: edit.detail),
        final SalesOrderDetail earlier => SalesOrderFormPage(repeatOf: earlier),
        final Customer? customer => SalesOrderFormPage(customer: customer),
        _ => const SalesOrderFormPage(),
      },
      AppRoutes.salesOrderConfirm when settings.arguments is SalesOrder => SalesOrderConfirmPage(
        order: settings.arguments! as SalesOrder,
      ),
      AppRoutes.salesOrders => const SalesOrdersPage(),
      AppRoutes.salesOrderDetail when settings.arguments is int => SalesOrderDetailPage(
        orderId: settings.arguments! as int,
      ),
      AppRoutes.notifications when settings.arguments is NotificationsCubit => BlocProvider.value(
        value: settings.arguments! as NotificationsCubit,
        child: const NotificationsPage(),
      ),
      // @generator:pages
      _ => const SplashPage(),
    };

    // Leaving the splash (or sign-in) for the dashboard, or for sign-in: a soft fade out of the
    // brand blue instead of the platform's slide, so the cards' own entrance reads cleanly.
    if (settings.name == AppRoutes.dashboard || settings.name == AppRoutes.signIn) {
      return PageRouteBuilder<dynamic>(
        settings: settings,
        transitionDuration: const Duration(milliseconds: 380),
        reverseTransitionDuration: const Duration(milliseconds: 250),
        pageBuilder: (_, _, _) => page,
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: CurvedAnimation(parent: animation, curve: Curves.easeOutCubic), child: child),
      );
    }
    return MaterialPageRoute(builder: (_) => page, settings: settings);
  }
}
