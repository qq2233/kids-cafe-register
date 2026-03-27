import 'package:flutter/foundation.dart';
import '../models/menu_item.dart';
import '../data/sample_menu.dart';
import '../services/storage_service.dart';

class MenuProvider extends ChangeNotifier {
  List<MenuItem> _items = [];

  List<MenuItem> get allItems => _items;

  List<MenuItem> getByCategory(MenuCategory category) {
    return _items.where((item) => item.category == category).toList();
  }

  void loadItems() {
    _items = [...sampleMenuItems];
    final customItems = StorageService.loadCustomItems();
    _items.addAll(customItems);
    notifyListeners();
  }

  MenuItem? findByBarcode(String barcode) {
    try {
      return _items.firstWhere((item) => item.barcode == barcode);
    } catch (_) {
      return null;
    }
  }

  Future<void> addCustomItem(MenuItem item) async {
    _items.add(item);
    await StorageService.saveCustomItem(item);
    notifyListeners();
  }
}
