import 'dart:io';
import 'package:flutter/material.dart';
import '../models/category_model.dart';
import '../services/food_service.dart';

class FoodProvider extends ChangeNotifier {
  final FoodService _foodService = FoodService();

  List<FoodItemModel> _featuredItems = [];
  List<FoodItemModel> _searchResults = [];
  List<FoodItemModel> _hotelFoodItems = [];
  bool _isLoading = false;
  bool _isSearching = false;
  String? _error;

  List<FoodItemModel> get featuredItems => _featuredItems;
  List<FoodItemModel> get searchResults => _searchResults;
  List<FoodItemModel> get hotelFoodItems => _hotelFoodItems;
  bool get isLoading => _isLoading;
  bool get isSearching => _isSearching;
  String? get error => _error;

  Future<void> loadFeaturedItems() async {
    try {
      _featuredItems = await _foodService.getFeaturedItems();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
    }
  }

  Future<void> searchFoodItems(String query) async {
    if (query.trim().isEmpty) {
      _searchResults = [];
      notifyListeners();
      return;
    }

    _isSearching = true;
    notifyListeners();

    try {
      _searchResults = await _foodService.searchFoodItems(query);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isSearching = false;
      notifyListeners();
    }
  }

  void applyFilters({
    String? sortBy,
    String? categoryId,
    double? minPrice,
    double? maxPrice,
  }) {
    List<FoodItemModel> filtered = List.from(_searchResults);

    if (categoryId != null && categoryId.isNotEmpty) {
      filtered = filtered.where((f) => f.categoryId == categoryId).toList();
    }

    if (minPrice != null) {
      filtered = filtered.where((f) => f.price >= minPrice).toList();
    }

    if (maxPrice != null) {
      filtered = filtered.where((f) => f.price <= maxPrice).toList();
    }

    if (sortBy == 'price_low') {
      filtered.sort((a, b) => a.price.compareTo(b.price));
    } else if (sortBy == 'price_high') {
      filtered.sort((a, b) => b.price.compareTo(a.price));
    } else if (sortBy == 'rating') {
      filtered.sort((a, b) => b.rating.compareTo(a.rating));
    }

    _searchResults = filtered;
    notifyListeners();
  }

  void loadHotelFoodItemsStream(String hotelId) {
    _foodService.getFoodItemsByHotel(hotelId).listen((items) {
      _hotelFoodItems = items;
      notifyListeners();
    });
  }

  Future<bool> addFoodItem({
    required String hotelId,
    required String categoryId,
    required String name,
    required String description,
    required double price,
    required String hotelName,
    File? imageFile,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final item = await _foodService.addFoodItem(
        hotelId: hotelId,
        categoryId: categoryId,
        name: name,
        description: description,
        price: price,
        hotelName: hotelName,
        imageFile: imageFile,
      );
      _hotelFoodItems.add(item);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateFoodItem({
    required String foodId,
    required Map<String, dynamic> data,
    File? imageFile,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _foodService.updateFoodItem(
          foodId: foodId, data: data, imageFile: imageFile);
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> deleteFoodItem(String foodId, String categoryId) async {
    try {
      await _foodService.deleteFoodItem(foodId, categoryId);
      _hotelFoodItems.removeWhere((f) => f.foodId == foodId);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    }
  }

  void clearSearch() {
    _searchResults = [];
    notifyListeners();
  }
}
