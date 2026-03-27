import 'package:flutter/material.dart';
import '../models/menu_item.dart';
import '../theme/app_theme.dart';

class MenuTabBar extends StatelessWidget {
  final MenuCategory selectedCategory;
  final ValueChanged<MenuCategory> onCategorySelected;

  const MenuTabBar({
    super.key,
    required this.selectedCategory,
    required this.onCategorySelected,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          _buildTab('Breakfast', '\u{1F31E}', MenuCategory.breakfast, AppTheme.breakfastColor),
          const SizedBox(width: 10),
          _buildTab('Lunch', '\u{1F37D}\u{FE0F}', MenuCategory.lunch, AppTheme.lunchColor),
          const SizedBox(width: 10),
          _buildTab('Drinks', '\u{1F964}', MenuCategory.drinks, AppTheme.drinksColor),
        ],
      ),
    );
  }

  Widget _buildTab(String label, String emoji, MenuCategory category, Color color) {
    final isSelected = selectedCategory == category;
    return Expanded(
      child: GestureDetector(
        onTap: () => onCategorySelected(category),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: isSelected ? color : color.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(16),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: color.withValues(alpha: 0.4),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ]
                : [],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(emoji, style: const TextStyle(fontSize: 22)),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: isSelected ? Colors.white : Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
