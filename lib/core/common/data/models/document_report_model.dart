import 'package:secondary_sales/core/common/domain/entities/document_report.dart';
import 'package:secondary_sales/core/utils/json_parser.dart';

/// One entry of a record's `reports`, as every feature's detail response sends it:
/// `{type, name, filename, url}`.
///
/// The `url` the server sends is left out: it names the host the server sees itself on (often
/// over plain http), which need not be the one the app reaches it through, so each feature
/// downloads from the report's endpoint on the app's own base URL instead.
class DocumentReportModel extends DocumentReportEntity {
  const DocumentReportModel({required super.type, required super.name, required super.filename});

  factory DocumentReportModel.fromJson(Map<String, dynamic> json) {
    final type = JsonParser.toStringValue(json['type'])?.trim() ?? '';
    final name = JsonParser.toStringValue(json['name'])?.trim() ?? '';
    final filename = JsonParser.toStringValue(json['filename'])?.trim() ?? '';

    return DocumentReportModel(
      type: type,
      name: name.isNotEmpty ? name : type,
      filename: filename.isNotEmpty ? filename : '${name.isNotEmpty ? name : type}.pdf',
    );
  }

  factory DocumentReportModel.fromEntity(DocumentReportEntity report) =>
      DocumentReportModel(type: report.type, name: report.name, filename: report.filename);

  /// The reports in [json], leaving out any without a type, which has no path to download it from.
  static List<DocumentReportModel> listFrom(dynamic json) => [
    if (json is List)
      for (final item in json.whereType<Map<String, dynamic>>())
        if (DocumentReportModel.fromJson(item) case final report when report.type.isNotEmpty) report,
  ];

  Map<String, dynamic> toJson() => {'type': type, 'name': name, 'filename': filename};
}
