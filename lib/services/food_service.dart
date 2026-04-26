import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:uuid/uuid.dart';
import '../models/category_model.dart';
import '../utils/app_constants.dart';

class FoodService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final _uuid = const Uuid();

  // ─── Add Food Item ─────────────────────────────────────────────────────────

  Future<FoodItemModel> addFoodItem({
    required String hotelId,
    required String categoryId,
    required String name,
    required String description,
    required double price,
    required String hotelName,
    File? imageFile,
  }) async {
    String? imageUrl;
    if (imageFile != null) {
      imageUrl = await _uploadFoodImage(imageFile);
    }

    final data = {
      'hotelId': hotelId,
      'categoryId': categoryId,
      'name': name,
      'nameLower': name.toLowerCase(),
      'description': description,
      'price': price,
      'imageUrl': imageUrl,
      'rating': 0.0,
      'reviewCount': 0,
      'isAvailable': true,
      'hotelName': hotelName,
      'createdAt': FieldValue.serverTimestamp(),
    };

    final doc = await _firestore
        .collection(AppConstants.foodItemsCollection)
        .add(data);

    // Update category item count
    await _firestore
        .collection(AppConstants.categoriesCollection)
        .doc(categoryId)
        .update({'itemCount': FieldValue.increment(1)});

    return FoodItemModel.fromMap({...data, 'createdAt': Timestamp.now()}, doc.id);
  }

  // ─── Update Food Item ──────────────────────────────────────────────────────

  Future<void> updateFoodItem({
    required String foodId,
    required Map<String, dynamic> data,
    File? imageFile,
  }) async {
    if (imageFile != null) {
      data['imageUrl'] = await _uploadFoodImage(imageFile);
    }
    if (data.containsKey('name')) {
      data['nameLower'] = (data['name'] as String).toLowerCase();
    }

    await _firestore
        .collection(AppConstants.foodItemsCollection)
        .doc(foodId)
        .update(data);
  }

  // ─── Delete Food Item ──────────────────────────────────────────────────────

  Future<void> deleteFoodItem(String foodId, String categoryId) async {
    await _firestore
        .collection(AppConstants.foodItemsCollection)
        .doc(foodId)
        .delete();

    await _firestore
        .collection(AppConstants.categoriesCollection)
        .doc(categoryId)
        .update({'itemCount': FieldValue.increment(-1)});
  }

  // ─── Queries ───────────────────────────────────────────────────────────────

  Stream<List<FoodItemModel>> getFoodItemsByHotel(String hotelId) {
    return _firestore
        .collection(AppConstants.foodItemsCollection)
        .where('hotelId', isEqualTo: hotelId)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => FoodItemModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  Stream<List<FoodItemModel>> getFoodItemsByCategory(
      String hotelId, String categoryId) {
    return _firestore
        .collection(AppConstants.foodItemsCollection)
        .where('hotelId', isEqualTo: hotelId)
        .where('categoryId', isEqualTo: categoryId)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => FoodItemModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  Future<List<FoodItemModel>> getFeaturedItems({int limit = 8}) async {
    final snap = await _firestore
        .collection(AppConstants.foodItemsCollection)
        .where('isAvailable', isEqualTo: true)
        .orderBy('rating', descending: true)
        .limit(limit)
        .get();

    return snap.docs
        .map((doc) => FoodItemModel.fromMap(doc.data(), doc.id))
        .toList();
  }

  Future<List<FoodItemModel>> searchFoodItems(String query) async {
    // Firestore doesn't support full-text search natively.
    // We store 'nameLower' and do prefix matching.
    final queryLower = query.toLowerCase().trim();

    if (queryLower.isEmpty) return [];

    final snap = await _firestore
        .collection(AppConstants.foodItemsCollection)
        .where('nameLower', isGreaterThanOrEqualTo: queryLower)
        .where('nameLower', isLessThanOrEqualTo: '$queryLower\uf8ff')
        .get();

    return snap.docs
        .map((doc) => FoodItemModel.fromMap(doc.data(), doc.id))
        .toList();
  }

  Future<FoodItemModel?> getFoodItemById(String foodId) async {
    final doc = await _firestore
        .collection(AppConstants.foodItemsCollection)
        .doc(foodId)
        .get();

    if (!doc.exists) return null;
    return FoodItemModel.fromMap(doc.data()!, doc.id);
  }

  // ─── Storage ───────────────────────────────────────────────────────────────

  Future<String> _uploadFoodImage(File file) async {
    final ref =
        _storage.ref('${AppConstants.foodImagesPath}/${_uuid.v4()}');
    final task = await ref.putFile(file);
    return await task.ref.getDownloadURL();
  }
}
