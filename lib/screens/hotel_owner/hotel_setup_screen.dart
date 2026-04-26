import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../models/hotel_model.dart';
import '../../providers/hotel_provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/app_theme.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/loading_button.dart';

class HotelSetupScreen extends StatefulWidget {
  final HotelModel? existingHotel;

  const HotelSetupScreen({super.key, this.existingHotel});

  @override
  State<HotelSetupScreen> createState() => _HotelSetupScreenState();
}

class _HotelSetupScreenState extends State<HotelSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _locationCtrl;
  late final TextEditingController _phoneCtrl;
  File? _selectedImage;

  bool get _isEditing => widget.existingHotel != null;

  @override
  void initState() {
    super.initState();
    final h = widget.existingHotel;
    _nameCtrl = TextEditingController(text: h?.hotelName ?? '');
    _descCtrl = TextEditingController(text: h?.description ?? '');
    _locationCtrl = TextEditingController(text: h?.location ?? '');
    _phoneCtrl = TextEditingController(text: h?.phone ?? '');
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _locationCtrl.dispose();
    _phoneCtrl.dispose();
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

    final auth = context.read<AuthProvider>();
    final hotelProvider = context.read<HotelProvider>();

    bool success;

    if (_isEditing) {
      success = await hotelProvider.updateHotel(
        hotelId: widget.existingHotel!.hotelId,
        data: {
          'hotelName': _nameCtrl.text.trim(),
          'description': _descCtrl.text.trim(),
          'location': _locationCtrl.text.trim(),
          'phone': _phoneCtrl.text.trim(),
        },
        imageFile: _selectedImage,
      );
    } else {
      success = await hotelProvider.createHotel(
        ownerId: auth.user!.userId,
        hotelName: _nameCtrl.text.trim(),
        description: _descCtrl.text.trim(),
        location: _locationCtrl.text.trim(),
        phone: _phoneCtrl.text.trim(),
        imageFile: _selectedImage,
      );
    }

    if (!mounted) return;

    if (success) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_isEditing
              ? 'Restaurant updated successfully!'
              : 'Restaurant created!'),
          backgroundColor: AppTheme.successGreen,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content:
              Text(hotelProvider.error ?? 'Something went wrong'),
          backgroundColor: AppTheme.errorRed,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Restaurant' : 'Setup Restaurant'),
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
              // Image picker
              Center(
                child: GestureDetector(
                  onTap: _pickImage,
                  child: Container(
                    width: 120,
                    height: 120,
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
                            child: Image.file(_selectedImage!, fit: BoxFit.cover),
                          )
                        : widget.existingHotel?.imageUrl != null
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(18),
                                child: CachedNetworkImage(
                                  imageUrl: widget.existingHotel!.imageUrl!,
                                  fit: BoxFit.cover,
                                ),
                              )
                            : Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.add_photo_alternate_outlined,
                                      color: AppTheme.primaryOrange, size: 32),
                                  const SizedBox(height: 6),
                                  Text(
                                    'Add Photo',
                                    style: TextStyle(
                                        color: AppTheme.primaryOrange,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600),
                                  ),
                                ],
                              ),
                  ),
                ),
              ),

              const SizedBox(height: 28),

              CustomTextField(
                controller: _nameCtrl,
                label: 'Restaurant Name',
                hint: 'e.g. Café Lahori',
                prefixIcon: Icons.storefront_outlined,
                validator: (v) =>
                    v?.isEmpty == true ? 'Enter restaurant name' : null,
              ),

              const SizedBox(height: 16),

              TextField(
                controller: _descCtrl,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: 'Description',
                  hintText: 'Describe your restaurant...',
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
                controller: _locationCtrl,
                label: 'Location / Address',
                hint: 'e.g. Gulberg III, Lahore',
                prefixIcon: Icons.location_on_outlined,
                validator: (v) =>
                    v?.isEmpty == true ? 'Enter location' : null,
              ),

              const SizedBox(height: 16),

              CustomTextField(
                controller: _phoneCtrl,
                label: 'Phone Number',
                hint: '0300-1234567',
                keyboardType: TextInputType.phone,
                prefixIcon: Icons.phone_outlined,
              ),

              const SizedBox(height: 32),

              Consumer<HotelProvider>(
                builder: (_, hp, __) => LoadingButton(
                  isLoading: hp.isLoading,
                  label: _isEditing ? 'Update Restaurant' : 'Create Restaurant',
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
