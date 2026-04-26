import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:uuid/uuid.dart';
import '../models/hotel_model.dart';
import '../models/category_model.dart';
import '../utils/app_constants.dart';

class HotelService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final _uuid = const Uuid();

  // ─── Hotel CRUD ───────────────────────────────────────────────────────────

  Future<HotelModel> createHotel({
    required String ownerId,
    required String hotelName,
    required String description,
    required String location,
    String? phone,
    File? imageFile,
  }) async {
    String? imageUrl;
    if (imageFile != null) {
      imageUrl = await _uploadImage(
          imageFile, '${AppConstants.hotelImagesPath}/${_uuid.v4()}');
    }

    final hotel = HotelModel(
      hotelId: '',
      ownerId: ownerId,
      hotelName: hotelName,
      description: description,
      location: location,
      phone: phone,
      imageUrl: imageUrl,
      createdAt: DateTime.now(),
    );

    await _firestore
        .collection(AppConstants.hotelsCollection)
        .add(hotel.toMap());

    return hotel.copyWith();
  }

  Future<void> updateHotel({
    required String hotelId,
    required Map<String, dynamic> data,
    File? imageFile,
  }) async {
    if (imageFile != null) {
      final imageUrl = await _uploadImage(
          imageFile, '${AppConstants.hotelImagesPath}/$hotelId');
      data['imageUrl'] = imageUrl;
    }

    await _firestore
        .collection(AppConstants.hotelsCollection)
        .doc(hotelId)
        .update(data);
  }

  Future<HotelModel?> getHotelByOwnerId(String ownerId) async {
    final query = await _firestore
        .collection(AppConstants.hotelsCollection)
        .where('ownerId', isEqualTo: ownerId)
        .limit(1)
        .get();

    if (query.docs.isEmpty) return null;
    final doc = query.docs.first;
    return HotelModel.fromMap(doc.data(), doc.id);
  }

  Future<HotelModel?> getHotelById(String hotelId) async {
    final doc = await _firestore
        .collection(AppConstants.hotelsCollection)
        .doc(hotelId)
        .get();

    if (!doc.exists) return null;
    return HotelModel.fromMap(doc.data()!, doc.id);
  }

  Stream<List<HotelModel>> getHotelsStream() {
    return _firestore
        .collection(AppConstants.hotelsCollection)
        .orderBy('rating', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => HotelModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  Future<List<HotelModel>> getPopularHotels({int limit = 6}) async {
    final snap = await _firestore
        .collection(AppConstants.hotelsCollection)
        .orderBy('rating', descending: true)
        .limit(limit)
        .get();

    return snap.docs
        .map((doc) => HotelModel.fromMap(doc.data(), doc.id))
        .toList();
  }

  // ─── Category CRUD ────────────────────────────────────────────────────────

  Future<CategoryModel> addCategory({
    required String hotelId,
    required String categoryName,
  }) async {
    final data = {
      'hotelId': hotelId,
      'categoryName': categoryName,
      'itemCount': 0,
    };

    final doc = await _firestore
        .collection(AppConstants.categoriesCollection)
        .add(data);

    return CategoryModel.fromMap(data, doc.id);
  }

  Future<void> updateCategory(String categoryId, String newName) async {
    await _firestore
        .collection(AppConstants.categoriesCollection)
        .doc(categoryId)
        .update({'categoryName': newName});
  }

  Future<void> deleteCategory(String categoryId) async {
    await _firestore
        .collection(AppConstants.categoriesCollection)
        .doc(categoryId)
        .delete();
  }

  Stream<List<CategoryModel>> getCategoriesStream(String hotelId) {
    return _firestore
        .collection(AppConstants.categoriesCollection)
        .where('hotelId', isEqualTo: hotelId)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => CategoryModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  Future<List<CategoryModel>> getCategories(String hotelId) async {
    final snap = await _firestore
        .collection(AppConstants.categoriesCollection)
        .where('hotelId', isEqualTo: hotelId)
        .get();

    return snap.docs
        .map((doc) => CategoryModel.fromMap(doc.data(), doc.id))
        .toList();
  }

  // ─── Storage Helper ───────────────────────────────────────────────────────

  Future<String> _uploadImage(File file, String path) async {
    final ref = _storage.ref(path);
    final task = await ref.putFile(file);
    return await task.ref.getDownloadURL();
  }

  // ─── Rating recalculation ─────────────────────────────────────────────────

  Future<void> recalculateHotelRating(String hotelId) async {
    final reviews = await _firestore
        .collection(AppConstants.reviewsCollection)
        .where('hotelId', isEqualTo: hotelId)
        .get();

    if (reviews.docs.isEmpty) return;

    final totalRating = reviews.docs
        .map((d) => (d.data()['rating'] as num).toDouble())
        .reduce((a, b) => a + b);

    final avgRating = totalRating / reviews.docs.length;

    await _firestore
        .collection(AppConstants.hotelsCollection)
        .doc(hotelId)
        .update({
      'rating': double.parse(avgRating.toStringAsFixed(1)),
      'reviewCount': reviews.docs.length,
    });
  }
}
