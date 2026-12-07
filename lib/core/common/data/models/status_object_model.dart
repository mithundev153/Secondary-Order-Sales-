import 'package:secondary_sales/core/common/domain/entities/status_object.dart';
import 'package:secondary_sales/core/utils/json_parser.dart';

class StatusObjectModel extends StatusObject {
  const StatusObjectModel({
    required super.label,
    required super.value,
  });

  factory StatusObjectModel.fromJson(Map<String, dynamic> json) {
    return StatusObjectModel(
      label: JsonParser.toStringValue(json['label']) ?? '',
      value: JsonParser.toStringValue(json['value']) ?? '',
    );
  }

  /// For a status the API may leave out: a `{label, value}` object parses as
  /// usual, null (or `false`) means "no status", and the bare string older
  /// responses sent is kept as both label and value.
  static StatusObjectModel? fromJsonOrNull(dynamic value) {
    final map = JsonParser.toMap(value);
    if (map != null) return StatusObjectModel.fromJson(map);

    final text = JsonParser.toStringValue(value);
    return text == null ? null : StatusObjectModel(label: text, value: text);
  }

  Map<String, dynamic> toJson() {
    return {
      'label': label,
      'value': value,
    };
  }
}
