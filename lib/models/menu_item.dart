enum MenuCategory { breakfast, lunch, drinks }

class MenuItem {
  final String id;
  final String title;
  final String emoji;
  final double price;
  final MenuCategory category;
  final bool isCustom;
  final String? imageBase64;
  final String? barcode;

  const MenuItem({
    required this.id,
    required this.title,
    required this.emoji,
    required this.price,
    required this.category,
    this.isCustom = false,
    this.imageBase64,
    this.barcode,
  });

  MenuItem copyWith({
    String? id,
    String? title,
    String? emoji,
    double? price,
    MenuCategory? category,
    bool? isCustom,
    String? imageBase64,
    String? barcode,
  }) {
    return MenuItem(
      id: id ?? this.id,
      title: title ?? this.title,
      emoji: emoji ?? this.emoji,
      price: price ?? this.price,
      category: category ?? this.category,
      isCustom: isCustom ?? this.isCustom,
      imageBase64: imageBase64 ?? this.imageBase64,
      barcode: barcode ?? this.barcode,
    );
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'id': id,
      'title': title,
      'emoji': emoji,
      'price': price,
      'category': category.index,
      'isCustom': isCustom,
    };
    if (imageBase64 != null) map['imageBase64'] = imageBase64;
    if (barcode != null) map['barcode'] = barcode;
    return map;
  }

  factory MenuItem.fromJson(Map<String, dynamic> json) => MenuItem(
        id: json['id'] as String,
        title: json['title'] as String,
        emoji: json['emoji'] as String,
        price: (json['price'] as num).toDouble(),
        category: MenuCategory.values[json['category'] as int],
        isCustom: json['isCustom'] as bool? ?? true,
        imageBase64: json['imageBase64'] as String?,
        barcode: json['barcode'] as String?,
      );
}
