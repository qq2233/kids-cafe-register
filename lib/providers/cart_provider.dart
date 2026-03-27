import 'package:flutter/foundation.dart';
import '../models/menu_item.dart';
import '../models/cart_item.dart';

class CartProvider extends ChangeNotifier {
  final List<CartItem> _items = [];
  int _orderNumber = 1;

  List<CartItem> get items => List.unmodifiable(_items);
  int get orderNumber => _orderNumber;
  bool get isEmpty => _items.isEmpty;
  int get itemCount => _items.fold(0, (sum, ci) => sum + ci.quantity);

  double get total => _items.fold(0.0, (sum, ci) => sum + ci.lineTotal);

  void addItem(MenuItem menuItem) {
    final index = _items.indexWhere((ci) => ci.menuItem.id == menuItem.id);
    if (index >= 0) {
      _items[index].quantity++;
    } else {
      _items.add(CartItem(menuItem: menuItem));
    }
    notifyListeners();
  }

  void removeItem(String menuItemId) {
    _items.removeWhere((ci) => ci.menuItem.id == menuItemId);
    notifyListeners();
  }

  void incrementQuantity(String menuItemId) {
    final index = _items.indexWhere((ci) => ci.menuItem.id == menuItemId);
    if (index >= 0) {
      _items[index].quantity++;
      notifyListeners();
    }
  }

  void decrementQuantity(String menuItemId) {
    final index = _items.indexWhere((ci) => ci.menuItem.id == menuItemId);
    if (index >= 0) {
      if (_items[index].quantity > 1) {
        _items[index].quantity--;
      } else {
        _items.removeAt(index);
      }
      notifyListeners();
    }
  }

  void clear() {
    _items.clear();
    _orderNumber++;
    notifyListeners();
  }
}
