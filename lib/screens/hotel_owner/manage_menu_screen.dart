import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../providers/food_provider.dart';
import '../../providers/hotel_provider.dart';
import '../../models/category_model.dart';
import '../../utils/app_theme.dart';
import 'add_food_item_screen.dart';

class ManageMenuScreen extends StatefulWidget {
  const ManageMenuScreen({super.key});

  @override
  State<ManageMenuScreen> createState() => _ManageMenuScreenState();
}

class _ManageMenuScreenState extends State<ManageMenuScreen> {
  String _selectedCategoryId = '';

  void _confirmDelete(BuildContext context, FoodItemModel item) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Item'),
        content: Text('Remove "${item.name}" from the menu?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.errorRed),
            onPressed: () async {
              Navigator.pop(context);
              await context
                  .read<FoodProvider>()
                  .deleteFoodItem(item.foodId, item.categoryId);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hp = context.watch<HotelProvider>();
    final hotel = hp.myHotel;

    return Scaffold(
      backgroundColor: AppTheme.warmCream,
      appBar: AppBar(
        backgroundColor: AppTheme.warmCream,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Text('Menu Management',
            style: Theme.of(context).textTheme.headlineMedium),
        actions: [
          if (hotel != null)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: ElevatedButton.icon(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AddFoodItemScreen(
                        hotelId: hotel.hotelId,
                        hotelName: hotel.hotelName),
                  ),
                ),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add Item'),
                style: ElevatedButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  textStyle: const TextStyle(fontSize: 13),
                ),
              ),
            ),
        ],
      ),
      body: hotel == null
          ? const Center(child: Text('Set up your restaurant first'))
          : Column(
              children: [
                // Category Filter
                if (hp.categories.isNotEmpty) ...[
                  SizedBox(
                    height: 50,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: hp.categories.length + 1,
                      itemBuilder: (_, i) {
                        if (i == 0) {
                          final isAll = _selectedCategoryId.isEmpty;
                          return _CatChip(
                            label: 'All',
                            isSelected: isAll,
                            onTap: () =>
                                setState(() => _selectedCategoryId = ''),
                          );
                        }
                        final cat = hp.categories[i - 1];
                        return _CatChip(
                          label: cat.categoryName,
                          isSelected: _selectedCategoryId == cat.categoryId,
                          onTap: () => setState(
                              () => _selectedCategoryId = cat.categoryId),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 8),
                ],

                // Food List
                Expanded(
                  child: Consumer<FoodProvider>(
                    builder: (_, fp, __) {
                      final items = fp.hotelFoodItems
                          .where((f) =>
                              _selectedCategoryId.isEmpty ||
                              f.categoryId == _selectedCategoryId)
                          .toList();

                      if (items.isEmpty) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text('🍽️', style: TextStyle(fontSize: 48)),
                              const SizedBox(height: 12),
                              const Text('No items here'),
                              const SizedBox(height: 12),
                              ElevatedButton(
                                onPressed: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => AddFoodItemScreen(
                                        hotelId: hotel.hotelId,
                                        hotelName: hotel.hotelName),
                                  ),
                                ),
                                child: const Text('Add Item'),
                              ),
                            ],
                          ),
                        );
                      }

                      return ListView.builder(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                        itemCount: items.length,
                        itemBuilder: (_, i) {
                          final item = items[i];
                          return _FoodManageCard(
                            item: item,
                            onEdit: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => AddFoodItemScreen(
                                  hotelId: hotel.hotelId,
                                  hotelName: hotel.hotelName,
                                  existingItem: item,
                                ),
                              ),
                            ),
                            onDelete: () => _confirmDelete(context, item),
                            onToggle: (val) =>
                                context.read<FoodProvider>().updateFoodItem(
                              foodId: item.foodId,
                              data: {'isAvailable': val},
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}

class _CatChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _CatChip(
      {required this.label,
      required this.isSelected,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryOrange : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? AppTheme.primaryOrange
                : const Color(0xFFE0E0E0),
          ),
        ),
        child: Text(
          label,
          style: GoogleFonts.nunito(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: isSelected ? Colors.white : AppTheme.textMedium,
          ),
        ),
      ),
    );
  }
}

class _FoodManageCard extends StatelessWidget {
  final FoodItemModel item;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final ValueChanged<bool> onToggle;

  const _FoodManageCard({
    required this.item,
    required this.onEdit,
    required this.onDelete,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Image
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: item.imageUrl != null
                ? CachedNetworkImage(
                    imageUrl: item.imageUrl!,
                    width: 72,
                    height: 72,
                    fit: BoxFit.cover,
                    errorWidget: (_, __, ___) => _placeholder(),
                  )
                : _placeholder(),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.name,
                    style: Theme.of(context).textTheme.titleLarge,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
                const SizedBox(height: 2),
                Text(
                  item.description,
                  style: Theme.of(context).textTheme.bodyMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                Text(
                  'Rs. ${item.price.toStringAsFixed(0)}',
                  style: GoogleFonts.nunito(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.primaryOrange,
                  ),
                ),
              ],
            ),
          ),

          Column(
            children: [
              // Availability toggle
              Switch(
                value: item.isAvailable,
                onChanged: onToggle,
                activeThumbColor: AppTheme.primaryOrange,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              Row(
                children: [
                  GestureDetector(
                    onTap: onEdit,
                    child: const Icon(Icons.edit_outlined,
                        color: AppTheme.primaryOrange, size: 20),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: onDelete,
                    child: const Icon(Icons.delete_outline,
                        color: AppTheme.errorRed, size: 20),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _placeholder() {
    return Container(
      width: 72,
      height: 72,
      color: AppTheme.primaryOrange.withValues(alpha: 0.08),
      child: const Center(
          child: Text('🍽️', style: TextStyle(fontSize: 28))),
    );
  }
}
