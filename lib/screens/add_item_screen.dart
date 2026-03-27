import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../models/menu_item.dart';
import '../providers/menu_provider.dart';
import '../services/image_service.dart';
import '../theme/app_theme.dart';
import 'barcode_scanner_screen.dart';

class AddItemScreen extends StatefulWidget {
  final MenuCategory initialCategory;

  const AddItemScreen({super.key, required this.initialCategory});

  @override
  State<AddItemScreen> createState() => _AddItemScreenState();
}

class _AddItemScreenState extends State<AddItemScreen> {
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  late MenuCategory _selectedCategory;
  String _selectedEmoji = '\u{1F354}';
  String? _capturedImageBase64;
  String? _scannedBarcode;

  static const List<String> _foodEmojis = [
    '\u{1F354}', '\u{1F355}', '\u{1F32E}', '\u{1F32F}', '\u{1F96A}',
    '\u{1F35D}', '\u{1F35C}', '\u{1F357}', '\u{1F356}', '\u{1F953}',
    '\u{1F950}', '\u{1F95E}', '\u{1F9C7}', '\u{1F373}', '\u{1F96F}',
    '\u{1F963}', '\u{1F957}', '\u{1F34C}', '\u{1F34E}', '\u{1F353}',
    '\u{1F370}', '\u{1F36A}', '\u{1F369}', '\u{1F366}',
    '\u{1F964}', '\u{1F9C3}', '\u{1F95B}', '\u{2615}',
    '\u{1F379}', '\u{1F9CB}', '\u{1F36B}', '\u{1F4A7}',
  ];

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.initialCategory;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  Future<void> _takePhoto() async {
    final base64 = await ImageService.captureImage();
    if (base64 != null) {
      setState(() => _capturedImageBase64 = base64);
    }
  }

  Future<void> _pickPhoto() async {
    final base64 = await ImageService.pickFromGallery();
    if (base64 != null) {
      setState(() => _capturedImageBase64 = base64);
    }
  }

  Future<void> _scanBarcode() async {
    final result = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => const BarcodeScannerScreen()),
    );
    if (result != null) {
      setState(() => _scannedBarcode = result);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Container(
        width: 520,
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.9,
        ),
        padding: const EdgeInsets.all(24),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  const Text(
                    'Add New Item',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Photo section
              _buildPhotoSection(),
              const SizedBox(height: 16),

              // Emoji picker (fallback when no photo)
              if (_capturedImageBase64 == null) ...[
                const Text('Or pick an emoji:', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                SizedBox(
                  height: 120,
                  child: GridView.builder(
                    scrollDirection: Axis.horizontal,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 6,
                      crossAxisSpacing: 6,
                    ),
                    itemCount: _foodEmojis.length,
                    itemBuilder: (context, index) {
                      final emoji = _foodEmojis[index];
                      final isSelected = emoji == _selectedEmoji;
                      return GestureDetector(
                        onTap: () => setState(() => _selectedEmoji = emoji),
                        child: Container(
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppTheme.secondary.withValues(alpha: 0.2)
                                : Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(12),
                            border: isSelected
                                ? Border.all(color: AppTheme.secondary, width: 2)
                                : null,
                          ),
                          child: Center(
                            child: Text(emoji, style: const TextStyle(fontSize: 28)),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // Name field
              TextField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: 'Item Name',
                  hintText: 'e.g. Cupcake',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: Padding(
                    padding: const EdgeInsets.all(12),
                    child: _capturedImageBase64 != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: Image.memory(
                              base64Decode(_capturedImageBase64!),
                              width: 24,
                              height: 24,
                              fit: BoxFit.cover,
                            ),
                          )
                        : Text(_selectedEmoji, style: const TextStyle(fontSize: 22)),
                  ),
                ),
                textCapitalization: TextCapitalization.words,
              ),
              const SizedBox(height: 12),

              // Price field
              TextField(
                controller: _priceController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: 'Price',
                  hintText: 'e.g. 3.99',
                  prefixText: '\$ ',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Barcode section
              _buildBarcodeSection(),
              const SizedBox(height: 16),

              // Category selector
              const Text('Category:', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Row(
                children: MenuCategory.values.map((cat) {
                  final isSelected = cat == _selectedCategory;
                  final color = cat == MenuCategory.breakfast
                      ? AppTheme.breakfastColor
                      : cat == MenuCategory.lunch
                          ? AppTheme.lunchColor
                          : AppTheme.drinksColor;
                  final label = cat == MenuCategory.breakfast
                      ? 'Breakfast'
                      : cat == MenuCategory.lunch
                          ? 'Lunch'
                          : 'Drinks';
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: GestureDetector(
                        onTap: () => setState(() => _selectedCategory = cat),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: isSelected ? color : color.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            label,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: isSelected ? Colors.white : Colors.black87,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),

              // Save button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _saveItem,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.successGreen,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text('Add to Menu', style: TextStyle(fontSize: 18)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPhotoSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Item Photo:', style: TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        if (_capturedImageBase64 != null)
          Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.memory(
                  base64Decode(_capturedImageBase64!),
                  width: double.infinity,
                  height: 140,
                  fit: BoxFit.cover,
                ),
              ),
              Positioned(
                top: 6,
                right: 6,
                child: GestureDetector(
                  onTap: () => setState(() => _capturedImageBase64 = null),
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.black54,
                    ),
                    child: const Icon(Icons.close, color: Colors.white, size: 18),
                  ),
                ),
              ),
            ],
          )
        else
          Row(
            children: [
              Expanded(
                child: _buildActionButton(
                  icon: Icons.camera_alt,
                  label: 'Take Photo',
                  onTap: _takePhoto,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildActionButton(
                  icon: Icons.photo_library,
                  label: 'Choose Photo',
                  onTap: _pickPhoto,
                ),
              ),
            ],
          ),
      ],
    );
  }

  Widget _buildBarcodeSection() {
    if (_scannedBarcode != null) {
      return Row(
        children: [
          const Icon(Icons.qr_code, size: 20, color: AppTheme.secondary),
          const SizedBox(width: 8),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppTheme.secondary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                _scannedBarcode!,
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () => setState(() => _scannedBarcode = null),
            child: const Icon(Icons.close, size: 20, color: Colors.grey),
          ),
        ],
      );
    }
    return _buildActionButton(
      icon: Icons.qr_code_scanner,
      label: 'Scan Barcode',
      onTap: _scanBarcode,
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 22, color: Colors.grey.shade700),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _saveItem() {
    final name = _nameController.text.trim();
    final priceText = _priceController.text.trim();

    if (name.isEmpty || priceText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill in all fields')),
      );
      return;
    }

    final price = double.tryParse(priceText);
    if (price == null || price <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid price')),
      );
      return;
    }

    final newItem = MenuItem(
      id: const Uuid().v4(),
      title: name,
      emoji: _selectedEmoji,
      price: price,
      category: _selectedCategory,
      isCustom: true,
      imageBase64: _capturedImageBase64,
      barcode: _scannedBarcode,
    );

    context.read<MenuProvider>().addCustomItem(newItem);
    Navigator.pop(context);
  }
}
