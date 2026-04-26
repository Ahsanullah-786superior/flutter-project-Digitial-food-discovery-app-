import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../../models/category_model.dart';
import '../../providers/food_provider.dart';
import '../../providers/hotel_provider.dart';
import '../../utils/app_theme.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/loading_button.dart';

class AddFoodItemScreen extends StatefulWidget {
  final String hotelId;
  final String hotelName;
  final FoodItemModel? existingItem;

  const AddFoodItemScreen({
    super.key,
    required this.hotelId,
    required this.hotelName,
    this.existingItem,
  });

  @override
  State<AddFoodItemScreen> createState() => _AddFoodItemScreenState();
}

class _AddFoodItemScreenState extends State<AddFoodItemScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _priceCtrl;
  File? _selectedImage;
  String? _selectedCategoryId;
  List<CategoryModel> _categories = [];

  bool get _isEditing => widget.existingItem != null;

  @override
  void initState() {
    super.initState();
    final item = widget.existingItem;
    _nameCtrl = TextEditingController(text: item?.name ?? '');
    _descCtrl = TextEditingController(text: item?.description ?? '');
    _priceCtrl =
        TextEditingController(text: item != null ? item.price.toString() : '');
    _selectedCategoryId = item?.categoryId;
    _categories = context.read<HotelProvider>().categories;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _priceCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (picked != null) setState(() => _selectedImage = File(picked.path));
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a category')),
      );
      return;
    }

    final fp = context.read<FoodProvider>();
    bool success;

    if (_isEditing) {
      success = await fp.updateFoodItem(
        foodId: widget.existingItem!.foodId,
        data: {
          'name': _nameCtrl.text.trim(),
          'description': _descCtrl.text.trim(),
          'price': double.parse(_priceCtrl.text.trim()),
          'categoryId': _selectedCategoryId,
        },
        imageFile: _selectedImage,
      );
    } else {
      success = await fp.addFoodItem(
        hotelId: widget.hotelId,
        categoryId: _selectedCategoryId!,
        name: _nameCtrl.text.trim(),
        description: _descCtrl.text.trim(),
        price: double.parse(_priceCtrl.text.trim()),
        hotelName: widget.hotelName,
        imageFile: _selectedImage,
      );
    }

    if (!mounted) return;

    if (success) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_isEditing ? 'Item updated!' : 'Food item added!'),
          backgroundColor: AppTheme.successGreen,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Food Item' : 'Add Food Item'),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image Picker
              Center(
                child: GestureDetector(
                  onTap: _pickImage,
                  child: Container(
                    width: double.infinity,
                    height: 180,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                          color: AppTheme.primaryOrange.withValues(alpha: 0.4),
                          width: 2),
                      color: AppTheme.primaryOrange.withValues(alpha: 0.05),
                    ),
                    child: _selectedImage != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(18),
                            child:
                                Image.file(_selectedImage!, fit: BoxFit.cover),
                          )
                        : Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.add_photo_alternate_outlined,
                                  color: AppTheme.primaryOrange, size: 44),
                              const SizedBox(height: 8),
                              Text(
                                'Add Food Photo',
                                style: TextStyle(
                                  color: AppTheme.primaryOrange,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
              ),

              const SizedBox(height: 24),

              CustomTextField(
                controller: _nameCtrl,
                label: 'Food Name',
                hint: 'e.g. Chicken Karahi',
                prefixIcon: Icons.fastfood_outlined,
                validator: (v) =>
                    v?.isEmpty == true ? 'Enter food name' : null,
              ),

              const SizedBox(height: 16),

              TextField(
                controller: _descCtrl,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: 'Description',
                  hintText: 'Describe this food item...',
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(
                        color: AppTheme.primaryOrange, width: 2),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              CustomTextField(
                controller: _priceCtrl,
                label: 'Price (Rs.)',
                hint: '450',
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                prefixIcon: Icons.monetization_on_outlined,
                validator: (v) {
                  if (v?.isEmpty == true) return 'Enter price';
                  if (double.tryParse(v!) == null) return 'Enter valid price';
                  return null;
                },
              ),

              const SizedBox(height: 16),

              // Category Dropdown
              DropdownButtonFormField<String>(
                initialValue: _selectedCategoryId,
                hint: const Text('Select Category'),
                decoration: InputDecoration(
                  labelText: 'Category',
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
                  ),
                  prefixIcon: const Icon(Icons.category_outlined,
                      color: AppTheme.textLight),
                ),
                items: _categories
                    .map((cat) => DropdownMenuItem(
                          value: cat.categoryId,
                          child: Text(cat.categoryName),
                        ))
                    .toList(),
                onChanged: (v) => setState(() => _selectedCategoryId = v),
                validator: (v) =>
                    v == null ? 'Please select a category' : null,
              ),

              const SizedBox(height: 32),

              Consumer<FoodProvider>(
                builder: (_, fp, __) => LoadingButton(
                  isLoading: fp.isLoading,
                  label: _isEditing ? 'Update Item' : 'Add to Menu',
                  onPressed: _save,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
