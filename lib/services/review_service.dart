import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/review_model.dart';
import '../utils/app_constants.dart';

class ReviewService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<ReviewModel> addReview({
    required String hotelId,
    required String userId,
    required String userName,
    String? userImage,
    required double rating,
    required String comment,
  }) async {
    final data = {
      'hotelId': hotelId,
      'userId': userId,
      'userName': userName,
      'userImage': userImage,
      'rating': rating,
      'comment': comment,
      'createdAt': FieldValue.serverTimestamp(),
    };

    final doc = await _firestore
        .collection(AppConstants.reviewsCollection)
        .add(data);

    return ReviewModel.fromMap({...data, 'createdAt': Timestamp.now()}, doc.id);
  }

  Stream<List<ReviewModel>> getReviewsStream(String hotelId) {
    return _firestore
        .collection(AppConstants.reviewsCollection)
        .where('hotelId', isEqualTo: hotelId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => ReviewModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  Future<bool> hasUserReviewed(String hotelId, String userId) async {
    final query = await _firestore
        .collection(AppConstants.reviewsCollection)
        .where('hotelId', isEqualTo: hotelId)
        .where('userId', isEqualTo: userId)
        .limit(1)
        .get();

    return query.docs.isNotEmpty;
  }

  Future<void> deleteReview(String reviewId) async {
    await _firestore
        .collection(AppConstants.reviewsCollection)
        .doc(reviewId)
        .delete();
  }
}
