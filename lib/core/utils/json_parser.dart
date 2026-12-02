import 'package:flutter/foundation.dart';

class JsonParser {
  JsonParser._();

  static String? toStringValue(dynamic value) {
    if (value == null || value == false) return null;

    if (value is! String) {
      _logMismatch(value, 'String');
    }

    return value.toString();
  }

  static int? toInt(dynamic value) {
    if (value == null || value == false) return null;

    if (value is int) return value;

    _logMismatch(value, 'int');

    if (value is num) return value.toInt();

    return int.tryParse(value.toString());
  }

  static double? toDouble(dynamic value) {
    if (value == null || value == false) return null;

    if (value is double) return value;

    _logMismatch(value, 'double');

    if (value is num) return value.toDouble();

    return double.tryParse(value.toString());
  }

  /// For a quantity that may be whole or fractional: an int stays an int, so it prints as "5", not
  /// "5.0".
  static num? toNum(dynamic value) {
    if (value == null || value == false) return null;

    if (value is num) return value;

    _logMismatch(value, 'num');

    return num.tryParse(value.toString());
  }

  static bool? toBool(dynamic value) {
    if (value == null) return null;

    if (value is bool) return value;

    _logMismatch(value, 'bool');

    if (value is int) {
      if (value == 1) return true;
      if (value == 0) return false;
    }

    switch (value.toString().trim().toLowerCase()) {
      case 'true':
      case '1':
      case 'yes':
        return true;
      case 'false':
      case '0':
      case 'no':
        return false;
      default:
        return null;
    }
  }

  static DateTime? toDateTime(dynamic value) {
    if (value == null || value == false) return null;

    if (value is! String) {
      _logMismatch(value, 'DateTime String');
    }

    return DateTime.tryParse(value.toString());
  }

  static Map<String, dynamic>? toMap(dynamic value) {
    if (value == null || value == false) return null;

    if (value is! Map<String, dynamic>) {
      _logMismatch(value, 'Map<String, dynamic>');
      return null;
    }

    return value;
  }

  static List<T> toList<T>(
    dynamic value,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    if (value == null || value == false) return [];

    if (value is! List) {
      _logMismatch(value, 'List');
      return [];
    }

    return value.whereType<Map<String, dynamic>>().map(fromJson).toList();
  }

  static List<dynamic> toDynamicList(dynamic value) {
    if (value == null || value == false) return [];

    if (value is! List) {
      _logMismatch(value, 'List');
      return [];
    }

    return value;
  }

  static void _logMismatch(
    dynamic value,
    String expectedType,
  ) {
    if (!kDebugMode) return;

    debugPrint(
      '[JsonParser] Expected $expectedType but got ${value.runtimeType}: $value',
    );
  }
}
