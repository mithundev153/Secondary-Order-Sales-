import 'package:flutter/material.dart';
import 'package:secondary_sales/core/offline/sync/sync_cubit.dart';
import 'package:secondary_sales/core/presentation/smart/smart.dart';
import 'package:secondary_sales/core/routes/app_routes.dart';
import 'package:secondary_sales/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:secondary_sales/features/auth/presentation/bloc/auth_event.dart';
import 'package:secondary_sales/features/dashboard/presentation/cubit/dashboard_tab_cubit.dart';
import 'package:secondary_sales/features/secondary_order/domain/entities/secondary_order_entities.dart';
import 'package:secondary_sales/features/secondary_order/presentation/cubit/secondary_orders_cubit.dart';
import 'package:secondary_sales/l10n/app_localizations.dart';

/// What more than one part of the main screen does — a tab, the side menu, a card — in one place.
///
/// They take the objects they need rather than a context to read them from, so the side menu
/// can call them after it has closed (its own context is gone by then).
abstract final class DashboardActions {
  /// New secondary order; the orders reload once it is done.
  static Future<void> newOrder(NavigatorState navigator, SecondaryOrdersCubit orders) async {
    await navigator.pushNamed(AppRoutes.soOutlets);
    if (!orders.isClosed) await orders.load();
  }

  /// The Orders tab, filtered to [status] (null: all).
  static void showOrders(DashboardTabCubit tabs, SecondaryOrdersCubit orders, [SecondaryOrderStatus? status]) {
    orders.filter(status);
    tabs.show(DashboardTab.orders);
  }

  /// Log out, after asking. Log out deletes the offline data, so with changes that never reached
  /// the server it says so.
  static Future<void> confirmLogout(BuildContext context, {required AuthBloc auth, required SyncState sync}) async {
    final l = AppLocalizations.of(context)!;
    final unsynced = sync.pending + sync.failed;

    final confirmed = await SmartDialog.confirm(
      context: context,
      icon: unsynced > 0 ? Icons.cloud_off_rounded : Icons.logout_rounded,
      tone: SmartTone.danger,
      title: l.logoutTitle,
      message: unsynced > 0 ? l.logoutUnsyncedMessage(unsynced) : l.logoutMessage,
      confirmText: l.logout,
      cancelText: l.cancel,
    );
    if (confirmed ?? false) auth.add(const LogoutRequested());
  }
}
