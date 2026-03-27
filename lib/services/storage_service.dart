import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/menu_item.dart';

class StorageService {
  static const String _boxName = 'custom_items';

  static Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox<String>(_boxName);
  }

  static Box<String> get _box => Hive.box<String>(_boxName);

  static List<MenuItem> loadCustomItems() {
    return _box.values.map((json) {
      return MenuItem.fromJson(jsonDecode(json) as Map<String, dynamic>);
    }).toList();
  }

  static Future<void> saveCustomItem(MenuItem item) async {
    await _box.put(item.id, jsonEncode(item.toJson()));
  }

  static Future<void> deleteCustomItem(String id) async {
    await _box.delete(id);
  }
}
