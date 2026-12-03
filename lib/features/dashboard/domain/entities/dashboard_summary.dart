import 'package:equatable/equatable.dart';

/// One number on the dashboard, e.g. `today_orders: 12`.
class DashboardFigure extends Equatable {
  /// The API's key, e.g. `today_orders`; the card turns it into "Today orders".
  final String key;
  final num value;

  const DashboardFigure({required this.key, required this.value});

  @override
  List<Object?> get props => [key, value];
}

/// The dashboard's figures, in the order the API sent them.
class DashboardSummary extends Equatable {
  final List<DashboardFigure> figures;

  const DashboardSummary({required this.figures});

  @override
  List<Object?> get props => [figures];
}
