import 'package:flutter_bloc/flutter_bloc.dart';

enum DashboardTab { home, orders, customers, profile }

class DashboardTabCubit extends Cubit<DashboardTab> {
  DashboardTabCubit() : super(DashboardTab.home);

  void show(DashboardTab tab) {
    if (tab != state) emit(tab);
  }
}
