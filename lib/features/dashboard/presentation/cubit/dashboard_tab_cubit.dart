import 'package:flutter_bloc/flutter_bloc.dart';

/// The main screen's tabs, in the bottom bar's order.
enum DashboardTab { home, orders, customers, profile }

/// Which tab the main screen shows. Any tab, the side menu or a card can switch it — e.g. the
/// Profile tab's "Pending" opens Orders filtered.
class DashboardTabCubit extends Cubit<DashboardTab> {
  DashboardTabCubit() : super(DashboardTab.home);

  void show(DashboardTab tab) {
    if (tab != state) emit(tab);
  }
}
