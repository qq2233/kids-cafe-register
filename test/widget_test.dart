import 'package:flutter_test/flutter_test.dart';
import 'package:kids_cafe_register/models/menu_item.dart';
import 'package:kids_cafe_register/models/cart_item.dart';
import 'package:kids_cafe_register/providers/cart_provider.dart';
import 'package:kids_cafe_register/data/sample_menu.dart';

void main() {
  test('CartProvider adds items and calculates total', () {
    final cart = CartProvider();
    final item = sampleMenuItems.first; // Pancakes $5.99

    cart.addItem(item);
    expect(cart.items.length, 1);
    expect(cart.total, 5.99);

    cart.addItem(item); // add again - should increment quantity
    expect(cart.items.length, 1);
    expect(cart.items.first.quantity, 2);
    expect(cart.total, closeTo(11.98, 0.01));
  });

  test('CartProvider clears cart', () {
    final cart = CartProvider();
    cart.addItem(sampleMenuItems[0]);
    cart.addItem(sampleMenuItems[1]);
    expect(cart.items.length, 2);

    cart.clear();
    expect(cart.isEmpty, true);
    expect(cart.total, 0.0);
  });

  test('CartProvider decrement removes item at quantity 1', () {
    final cart = CartProvider();
    final item = sampleMenuItems.first;
    cart.addItem(item);
    expect(cart.items.length, 1);

    cart.decrementQuantity(item.id);
    expect(cart.isEmpty, true);
  });

  test('Sample menu has 24 items across 3 categories', () {
    expect(sampleMenuItems.length, 24);
    expect(
      sampleMenuItems.where((i) => i.category == MenuCategory.breakfast).length,
      8,
    );
    expect(
      sampleMenuItems.where((i) => i.category == MenuCategory.lunch).length,
      8,
    );
    expect(
      sampleMenuItems.where((i) => i.category == MenuCategory.drinks).length,
      8,
    );
  });

  test('MenuItem serialization round-trip', () {
    final item = sampleMenuItems.first;
    final json = item.toJson();
    final restored = MenuItem.fromJson(json);
    expect(restored.id, item.id);
    expect(restored.title, item.title);
    expect(restored.price, item.price);
    expect(restored.category, item.category);
  });

  test('CartItem line total calculation', () {
    final item = const MenuItem(
      id: 'test',
      title: 'Test',
      emoji: '\u{1F354}',
      price: 3.50,
      category: MenuCategory.lunch,
    );
    final cartItem = CartItem(menuItem: item, quantity: 3);
    expect(cartItem.lineTotal, closeTo(10.50, 0.01));
  });
}
