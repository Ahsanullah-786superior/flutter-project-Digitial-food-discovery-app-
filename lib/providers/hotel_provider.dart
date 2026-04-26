import 'dart:io';
import 'package:flutter/material.dart';
import '../models/hotel_model.dart';
import '../models/category_model.dart';
import '../services/hotel_service.dart';

class HotelProvider extends ChangeNotifier {
  final HotelService _hotelService = HotelService();

  HotelModel? _myHotel;
  List<HotelModel> _popularHotels = [];
  List<CategoryModel> _categories = [];
  bool _isLoading = false;
  String? _error;

  HotelModel? get myHotel => _myHotel;
  List<HotelModel> get popularHotels => _popularHotels;
  List<CategoryModel> get categories => _categories;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadMyHotel(String ownerId) async {
    _isLoading = true;
    notifyListeners();

    try {
      _myHotel = await _hotelService.getHotelByOwnerId(ownerId);
      if (_myHotel != null) {
        await loadCategories(_myHotel!.hotelId);
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadPopularHotels() async {
    try {
      _popularHotels = await _hotelService.getPopularHotels();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
    }
  }

  Future<bool> createHotel({
    required String ownerId,
    required String hotelName,
    required String description,
    required String location,
    String? phone,
    File? imageFile,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      _myHotel = await _hotelService.createHotel(
        ownerId: ownerId,
        hotelName: hotelName,
        description: description,
        location: location,
        phone: phone,
        imageFile: imageFile,
      );
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateHotel({
    required String hotelId,
    required Map<String, dynamic> data,
    File? imageFile,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _hotelService.updateHotel(
          hotelId: hotelId, data: data, imageFile: imageFile);
      _myHotel = await _hotelService.getHotelById(hotelId);
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadCategories(String hotelId) async {
    try {
      _categories = await _hotelService.getCategories(hotelId);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
    }
  }

  Future<bool> addCategory(String hotelId, String name) async {
    try {
      final cat = await _hotelService.addCategory(
          hotelId: hotelId, categoryName: name);
      _categories.add(cat);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    }
  }

  Future<bool> updateCategory(String categoryId, String newName) async {
    try {
      await _hotelService.updateCategory(categoryId, newName);
      final idx = _categories.indexWhere((c) => c.categoryId == categoryId);
      if (idx != -1) {
        _categories[idx] = CategoryModel(
          categoryId: categoryId,
          hotelId: _categories[idx].hotelId,
          categoryName: newName,
        );
        notifyListeners();
      }
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    }
  }

  Future<bool> deleteCategory(String categoryId) async {
    try {
      await _hotelService.deleteCategory(categoryId);
      _categories.removeWhere((c) => c.categoryId == categoryId);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
