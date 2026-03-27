import '../models/menu_item.dart';

final List<MenuItem> sampleMenuItems = [
  // Breakfast
  const MenuItem(id: 'b1', title: 'Pancakes', emoji: '\u{1F95E}', price: 5.99, category: MenuCategory.breakfast),
  const MenuItem(id: 'b2', title: 'Eggs & Toast', emoji: '\u{1F373}', price: 4.99, category: MenuCategory.breakfast),
  const MenuItem(id: 'b3', title: 'Croissant', emoji: '\u{1F950}', price: 3.49, category: MenuCategory.breakfast),
  const MenuItem(id: 'b4', title: 'Waffle', emoji: '\u{1F9C7}', price: 5.49, category: MenuCategory.breakfast),
  const MenuItem(id: 'b5', title: 'Cereal Bowl', emoji: '\u{1F963}', price: 3.99, category: MenuCategory.breakfast),
  const MenuItem(id: 'b6', title: 'Banana', emoji: '\u{1F34C}', price: 1.49, category: MenuCategory.breakfast),
  const MenuItem(id: 'b7', title: 'Muffin', emoji: '\u{1FAD0}', price: 3.99, category: MenuCategory.breakfast),
  const MenuItem(id: 'b8', title: 'Bagel', emoji: '\u{1F96F}', price: 4.49, category: MenuCategory.breakfast),

  // Lunch
  const MenuItem(id: 'l1', title: 'Burger', emoji: '\u{1F354}', price: 7.99, category: MenuCategory.lunch),
  const MenuItem(id: 'l2', title: 'Pizza Slice', emoji: '\u{1F355}', price: 4.99, category: MenuCategory.lunch),
  const MenuItem(id: 'l3', title: 'Taco', emoji: '\u{1F32E}', price: 5.49, category: MenuCategory.lunch),
  const MenuItem(id: 'l4', title: 'Sandwich', emoji: '\u{1F96A}', price: 5.99, category: MenuCategory.lunch),
  const MenuItem(id: 'l5', title: 'Pasta', emoji: '\u{1F35D}', price: 6.99, category: MenuCategory.lunch),
  const MenuItem(id: 'l6', title: 'Nuggets', emoji: '\u{1F357}', price: 5.99, category: MenuCategory.lunch),
  const MenuItem(id: 'l7', title: 'Salad', emoji: '\u{1F957}', price: 4.99, category: MenuCategory.lunch),
  const MenuItem(id: 'l8', title: 'Burrito', emoji: '\u{1F32F}', price: 6.49, category: MenuCategory.lunch),

  // Drinks
  const MenuItem(id: 'd1', title: 'Soda', emoji: '\u{1F964}', price: 2.49, category: MenuCategory.drinks),
  const MenuItem(id: 'd2', title: 'Juice Box', emoji: '\u{1F9C3}', price: 1.99, category: MenuCategory.drinks),
  const MenuItem(id: 'd3', title: 'Milk', emoji: '\u{1F95B}', price: 1.99, category: MenuCategory.drinks),
  const MenuItem(id: 'd4', title: 'Hot Chocolate', emoji: '\u{1F36B}', price: 3.49, category: MenuCategory.drinks),
  const MenuItem(id: 'd5', title: 'Coffee', emoji: '\u{2615}', price: 3.99, category: MenuCategory.drinks),
  const MenuItem(id: 'd6', title: 'Smoothie', emoji: '\u{1F379}', price: 4.99, category: MenuCategory.drinks),
  const MenuItem(id: 'd7', title: 'Water', emoji: '\u{1F4A7}', price: 0.99, category: MenuCategory.drinks),
  const MenuItem(id: 'd8', title: 'Bubble Tea', emoji: '\u{1F9CB}', price: 4.49, category: MenuCategory.drinks),
];
