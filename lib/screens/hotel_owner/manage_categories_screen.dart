import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/hotel_provider.dart';
import '../../utils/app_theme.dart';

class ManageCategoriesScreen extends StatefulWidget {
  final String hotelId;

  const ManageCategoriesScreen({super.key, required this.hotelId});

  @override
  State<ManageCategoriesScreen> createState() => _ManageCategoriesScreenState();
}

class _ManageCategoriesScreenState extends State<ManageCategoriesScreen> {
  final _nameCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  void _showAddDialog({String? categoryId, String? currentName}) {
    _nameCtrl.text = currentName ?? '';
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(categoryId == null ? 'Add Category' : 'Edit Category'),
        content: TextField(
          controller: _nameCtrl,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'e.g. BBQ, Desi, Breakfast',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (_nameCtrl.text.trim().isEmpty) return;
              final hp = context.read<HotelProvider>();
              if (categoryId == null) {
                await hp.addCategory(widget.hotelId, _nameCtrl.text.trim());
              } else {
                await hp.updateCategory(categoryId, _nameCtrl.text.trim());
              }
              if (mounted) Navigator.pop(context);
            },
            child: Text(categoryId == null ? 'Add' : 'Update'),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(String categoryId, String name) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Category'),
        content: Text(
            'Delete "$name"? All food items in this category will remain but become uncategorized.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.errorRed),
            onPressed: () async {
              await context
                  .read<HotelProvider>()
                  .deleteCategory(categoryId);
              if (mounted) Navigator.pop(context);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.warmCream,
      appBar: AppBar(
        title: const Text('Manage Categories'),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline,
                color: AppTheme.primaryOrange),
            onPressed: () => _showAddDialog(),
          ),
        ],
      ),
      body: Consumer<HotelProvider>(
        builder: (_, hp, __) {
          if (hp.categories.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('📂', style: TextStyle(fontSize: 64)),
                  const SizedBox(height: 16),
                  const Text('No categories yet'),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () => _showAddDialog(),
                    icon: const Icon(Icons.add),
                    label: const Text('Add First Category'),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: hp.categories.length,
            itemBuilder: (_, i) {
              final cat = hp.categories[i];
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: ListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  leading: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryOrange.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Center(
                        child:
                            Text('📂', style: TextStyle(fontSize: 20))),
                  ),
                  title: Text(cat.categoryName,
                      style: Theme.of(context).textTheme.titleLarge),
                  subtitle: Text('${cat.itemCount} items',
                      style: Theme.of(context).textTheme.bodyMedium),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit_outlined,
                            color: AppTheme.primaryOrange, size: 20),
                        onPressed: () => _showAddDialog(
                          categoryId: cat.categoryId,
                          currentName: cat.categoryName,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline,
                            color: AppTheme.errorRed, size: 20),
                        onPressed: () =>
                            _confirmDelete(cat.categoryId, cat.categoryName),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
