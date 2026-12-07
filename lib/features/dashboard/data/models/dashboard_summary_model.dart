import 'package:secondary_sales/core/utils/json_parser.dart';
import 'package:secondary_sales/features/dashboard/domain/entities/dashboard_summary.dart';

/// Reads any flat summary the API sends — every number in `data` becomes a figure:
///
/// ```json
/// { "success": true, "data": { "today_orders": 12, "pending_deliveries": 3, "collection": 45200.5 } }
/// ```
///
/// TODO: when the real API is fixed, give the figures proper names and labels here.
class DashboardSummaryModel extends DashboardSummary {
  const DashboardSummaryModel({required super.figures});

  factory DashboardSummaryModel.fromJson(Map<String, dynamic> json) {
    final figures = <DashboardFigure>[];
    for (final entry in json.entries) {
      final value = entry.value is bool ? null : JsonParser.toNum(entry.value);
      if (value != null) figures.add(DashboardFigure(key: entry.key, value: value));
    }
    return DashboardSummaryModel(figures: figures);
  }

  /// What is saved on the phone — the same shape [DashboardSummaryModel.fromJson] reads.
  Map<String, dynamic> toJson() => {for (final figure in figures) figure.key: figure.value};
}
