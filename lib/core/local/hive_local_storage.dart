import 'dart:convert';

import 'package:hive_flutter/hive_flutter.dart';

import 'package:secondary_sales/core/local/local_storage.dart';

class HiveLocalStorage implements LocalStorage {
  final Box _box;

  HiveLocalStorage({required Box box}) : _box = box;

  @override
  Future<void> saveData<T>(String key, T value) async {
    final encodedValue = jsonEncode(value);
    await _box.put(key, encodedValue);
  }

  @override
  Future<T?> getData<T>(String key) async {
    final value = _box.get(key) as String?;
    if (value != null) {
      return jsonDecode(value) as T?;
    }
    return null;
  }

  @override
  Future<void> deleteData(String key) async {
    await _box.delete(key);
  }
}
