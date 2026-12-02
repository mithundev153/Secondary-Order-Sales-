import 'package:equatable/equatable.dart';

// What a paginated list's API offers to search and filter by: the `allowed_search` and
// `allowed_filters` in its response's `meta`. Shared by every list that sends them.

/// A field a list can be searched in, as the API offers it in `meta.allowed_search`.
class SearchFieldOption extends Equatable {
  /// Sent as the query parameter's name, e.g. `order_number`.
  final String key;
  final String label;
  final String type;

  const SearchFieldOption({required this.key, required this.label, this.type = 'string'});

  @override
  List<Object?> get props => [key, label, type];
}

/// What kind of value a filter takes, from its `field_type`.
enum FilterFieldType {
  date,
  dropdown,
  integer,
  string,
  other;

  static FilterFieldType fromWire(String? value) => switch (value) {
    'date' => date,
    'dropdown' => dropdown,
    'integer' => integer,
    'string' => string,
    _ => other,
  };
}

/// One value a dropdown filter can take.
class FilterValueOption extends Equatable {
  final String label;
  final String value;

  const FilterValueOption({required this.label, required this.value});

  @override
  List<Object?> get props => [label, value];
}

/// A filter a list can be narrowed by, as the API offers it in `meta.allowed_filters`.
class FilterFieldOption extends Equatable {
  /// Sent as the query parameter's name, e.g. `status`.
  final String key;
  final String label;
  final FilterFieldType type;

  /// The values to pick from, for a dropdown.
  final List<FilterValueOption> values;

  const FilterFieldOption({required this.key, required this.label, required this.type, this.values = const []});

  /// The label of [value] among [values]; the value itself when it is not one of them.
  String labelOf(String value) {
    for (final option in values) {
      if (option.value == value) return option.label;
    }
    return value;
  }

  @override
  List<Object?> get props => [key, label, type, values];
}
