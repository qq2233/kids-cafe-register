import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/menu_item.dart';
import '../providers/cart_provider.dart';
import '../providers/menu_provider.dart';
import '../widgets/menu_tab_bar.dart';
import '../widgets/menu_grid.dart';
import '../widgets/cart_panel.dart';
import '../theme/app_theme.dart';
import 'add_item_screen.dart';
import 'barcode_scanner_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  MenuCategory _selectedCategory = MenuCategory.breakfast;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Top bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  const Text(
                    '\u{2615} Kids Cafe',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primary,
                    ),
                  ),
                  const Spacer(),
                  ElevatedButton.icon(
                    onPressed: () => _scanBarcode(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppTheme.primary,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      side: BorderSide(color: AppTheme.primary.withValues(alpha: 0.3)),
                    ),
                    icon: const Icon(Icons.qr_code_scanner, size: 22),
                    label: const Text('Scan', style: TextStyle(fontSize: 16)),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton.icon(
                    onPressed: () => _showAddItemDialog(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.secondary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    ),
                    icon: const Icon(Icons.add, size: 22),
                    label: const Text('Add Item', style: TextStyle(fontSize: 16)),
                  ),
                ],
              ),
            ),

            // Main content
            Expanded(
              child: Row(
                children: [
                  // Left panel: menu
                  Expanded(
                    flex: 6,
                    child: Column(
                      children: [
                        const SizedBox(height: 8),
                        MenuTabBar(
                          selectedCategory: _selectedCategory,
                          onCategorySelected: (category) {
                            setState(() => _selectedCategory = category);
                          },
                        ),
                        Expanded(
                          child: Consumer<MenuProvider>(
                            builder: (context, menuProvider, _) {
                              final items = menuProvider.getByCategory(_selectedCategory);
                              return MenuGrid(items: items);
                            },
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Right panel: cart
                  const Expanded(
                    flex: 4,
                    child: CartPanel(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddItemDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AddItemScreen(initialCategory: _selectedCategory),
    );
  }

  Future<void> _scanBarcode(BuildContext context) async {
    final barcode = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => const BarcodeScannerScreen()),
    );
    if (barcode == null || !mounted) return;

    final menuProvider = context.read<MenuProvider>();
    final item = menuProvider.findByBarcode(barcode);

    if (item != null) {
      context.read<CartProvider>().addItem(item);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${item.emoji} ${item.title} added to cart'),
          backgroundColor: AppTheme.successGreen,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('No item found for barcode: $barcode'),
          action: SnackBarAction(
            label: 'Create Item',
            onPressed: () => _showAddItemDialog(context),
          ),
        ),
      );
    }
  }
}
