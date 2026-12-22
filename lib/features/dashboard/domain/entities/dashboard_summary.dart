import 'package:equatable/equatable.dart';

class DashboardFigure extends Equatable {
  final String key;
  final num value;

  const DashboardFigure({required this.key, required this.value});

  @override
  List<Object?> get props => [key, value];
}

class DashboardSummary extends Equatable {
  final List<DashboardFigure> figures;

  const DashboardSummary({required this.figures});

  @override
  List<Object?> get props => [figures];
}
