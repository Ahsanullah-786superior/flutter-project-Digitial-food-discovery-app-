import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import '../../models/hotel_model.dart';
import '../../providers/review_provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/app_theme.dart';
import '../../widgets/loading_button.dart';

class ReviewScreen extends StatefulWidget {
  final HotelModel hotel;

  const ReviewScreen({super.key, required this.hotel});

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  double _rating = 0;
  final _commentCtrl = TextEditingController();

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  Future<void> _submitReview() async {
    if (_rating == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a rating')),
      );
      return;
    }
    if (_commentCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please write a comment')),
      );
      return;
    }

    final auth = context.read<AuthProvider>();
    final rp = context.read<ReviewProvider>();

    final alreadyReviewed =
        await rp.hasUserReviewed(widget.hotel.hotelId, auth.user!.userId);

    if (!mounted) return;

    if (alreadyReviewed) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('You have already reviewed this restaurant')),
      );
      return;
    }

    final success = await rp.addReview(
      hotelId: widget.hotel.hotelId,
      userId: auth.user!.userId,
      userName: auth.user!.name,
      userImage: auth.user!.profileImage,
      rating: _rating,
      comment: _commentCtrl.text.trim(),
    );

    if (!mounted) return;

    if (success) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Review submitted! Thank you.'),
          backgroundColor: AppTheme.successGreen,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.warmCream,
      appBar: AppBar(
        title: const Text('Write a Review'),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hotel name
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryOrange.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child:
                        const Center(child: Text('🏪', style: TextStyle(fontSize: 24))),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(widget.hotel.hotelName,
                            style: Theme.of(context).textTheme.titleLarge),
                        Text(widget.hotel.location,
                            style: Theme.of(context).textTheme.bodyMedium),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),

            Text('Your Rating',
                style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 16),

            Center(
              child: RatingBar.builder(
                initialRating: _rating,
                minRating: 1,
                itemSize: 48,
                itemBuilder: (_, __) => const Icon(
                  Icons.star_rounded,
                  color: AppTheme.accentYellow,
                ),
                onRatingUpdate: (r) => setState(() => _rating = r),
              ),
            ),

            if (_rating > 0) ...[
              const SizedBox(height: 12),
              Center(
                child: Text(
                  _ratingLabel(_rating),
                  style: TextStyle(
                    color: AppTheme.primaryOrange,
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
              ),
            ],

            const SizedBox(height: 28),

            Text('Your Review',
                style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 12),

            TextField(
              controller: _commentCtrl,
              maxLines: 5,
              decoration: InputDecoration(
                hintText:
                    'Share your experience about the food and service...',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide:
                      const BorderSide(color: AppTheme.primaryOrange, width: 2),
                ),
              ),
            ),

            const SizedBox(height: 32),

            Consumer<ReviewProvider>(
              builder: (_, rp, __) => LoadingButton(
                isLoading: rp.isLoading,
                label: 'Submit Review',
                onPressed: _submitReview,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _ratingLabel(double rating) {
    if (rating <= 1) return 'Poor 😞';
    if (rating <= 2) return 'Fair 😐';
    if (rating <= 3) return 'Good 😊';
    if (rating <= 4) return 'Very Good 😄';
    return 'Excellent! 🤩';
  }
}
