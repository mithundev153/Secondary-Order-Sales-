import 'package:secondary_sales/core/common/domain/entities/list_query_options.dart';

/// Reads the search fields and filters a list offers from its response's `meta`. Anything
/// missing or malformed is left out rather than failing the list.
abstract final class ListQueryOptionsModel {
  static List<SearchFieldOption> searchFields(Object? meta) {
    final list = meta is Map ? meta['allowed_search'] : null;
    if (list is! List) return const [];
    return [
      for (final item in list.whereType<Map>())
        if (_text(item['field_key']) case final key?)
          SearchFieldOption(key: key, label: _text(item['field_label']) ?? key, type: _text(item['field_type']) ?? 'string'),
    ];
  }

  static List<FilterFieldOption> filters(Object? meta) {
    final list = meta is Map ? meta['allowed_filters'] : null;
    if (list is! List) return const [];
    return [
      for (final item in list.whereType<Map>())
        if (_text(item['field_key']) case final key?)
          FilterFieldOption(
            key: key,
            label: _text(item['field_label']) ?? key,
            type: FilterFieldType.fromWire(_text(item['field_type'])),
            values: [
              for (final value in (item['allowed_values'] is List ? item['allowed_values'] as List : const []).whereType<Map>())
                if (_text(value['value']) case final v?) FilterValueOption(label: _text(value['label']) ?? v, value: v),
            ],
          ),
    ];
  }

  static String? _text(Object? value) {
    final text = value?.toString().trim() ?? '';
    return text.isEmpty ? null : text;
  }
}
