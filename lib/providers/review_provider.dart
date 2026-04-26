import 'package:flutter/material.dart';
import '../models/review_model.dart';
import '../services/review_service.dart';
import '../services/hotel_service.dart';

class ReviewProvider extends ChangeNotifier {
  final ReviewService _reviewService = ReviewService();
  final HotelService _hotelService = HotelService();

  List<ReviewModel> _reviews = [];
  bool _isLoading = false;
  String? _error;

  List<ReviewModel> get reviews => _reviews;
  bool get isLoading => _isLoading;
  String? get error => _error;

  void listenToReviews(String hotelId) {
    _reviewService.getReviewsStream(hotelId).listen((reviews) {
      _reviews = reviews;
      notifyListeners();
    });
  }

  Future<bool> addReview({
    required String hotelId,
    required String userId,
    required String userName,
    String? userImage,
    required double rating,
    required String comment,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final review = await _reviewService.addReview(
        hotelId: hotelId,
        userId: userId,
        userName: userName,
        userImage: userImage,
        rating: rating,
        comment: comment,
      );
      _reviews.insert(0, review);

      // Recalculate hotel rating
      await _hotelService.recalculateHotelRating(hotelId);

      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> hasUserReviewed(String hotelId, String userId) async {
    return await _reviewService.hasUserReviewed(hotelId, userId);
  }
}
