import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import '../../models/hotel_model.dart';
import '../../models/category_model.dart';
import '../../providers/food_provider.dart';
import '../../providers/review_provider.dart';

import '../../services/hotel_service.dart';
import '../../utils/app_theme.dart';
import '../../widgets/food_card.dart';
import '../../widgets/review_tile.dart';
import 'review_screen.dart';

class HotelDetailsScreen extends StatefulWidget {
  final HotelModel hotel;

  const HotelDetailsScreen({super.key, required this.hotel});

  @override
  State<HotelDetailsScreen> createState() => _HotelDetailsScreenState();
}

class _HotelDetailsScreenState extends State<HotelDetailsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<CategoryModel> _categories = [];
  String _selectedCategoryId = '';
  bool _loadingCategories = true;
  final HotelService _hotelService = HotelService();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadData();
  }

  Future<void> _loadData() async {
    final cats = await _hotelService.getCategories(widget.hotel.hotelId);
    if (mounted) {
      setState(() {
        _categories = cats;
        _loadingCategories = false;
        if (cats.isNotEmpty) _selectedCategoryId = cats.first.categoryId;
      });
    }
    if (!mounted) return;
    context.read<FoodProvider>().loadHotelFoodItemsStream(widget.hotel.hotelId);
    context.read<ReviewProvider>().listenToReviews(widget.hotel.hotelId);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hotel = widget.hotel;

    return Scaffold(
      backgroundColor: AppTheme.warmCream,
      body: CustomScrollView(
        slivers: [
          // Hero Image App Bar
          SliverAppBar(
            expandedHeight: 260,
            pinned: true,
            backgroundColor: AppTheme.darkBrown,
            leading: Padding(
              padding: const EdgeInsets.all(8),
              child: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.9),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.arrow_back_ios_new,
                      size: 18, color: AppTheme.textDark),
                ),
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.all(8),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.9),
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.share_outlined,
                        size: 18, color: AppTheme.textDark),
                    onPressed: () {},
                  ),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  hotel.imageUrl != null
                      ? CachedNetworkImage(
                          imageUrl: hotel.imageUrl!,
                          fit: BoxFit.cover,
                          errorWidget: (_, __, ___) => Container(
                            color: AppTheme.primaryOrange.withValues(alpha: 0.15),
                            child: const Center(
                                child: Text('🏪', style: TextStyle(fontSize: 72))),
                          ),
                        )
                      : Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                AppTheme.primaryOrange.withValues(alpha: 0.3),
                                AppTheme.accentYellow.withValues(alpha: 0.2),
                              ],
                            ),
                          ),
                          child: const Center(
                              child: Text('🏪', style: TextStyle(fontSize: 72))),
                        ),
                  // Gradient overlay
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.5),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Container(
              color: Colors.white,
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Hotel Name + Status
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          hotel.hotelName,
                          style: Theme.of(context).textTheme.displayMedium,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: hotel.isOpen
                              ? AppTheme.successGreen.withValues(alpha: 0.1)
                              : AppTheme.errorRed.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          hotel.isOpen ? '● Open' : '● Closed',
                          style: GoogleFonts.nunito(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: hotel.isOpen
                                ? AppTheme.successGreen
                                : AppTheme.errorRed,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  // Rating
                  Row(
                    children: [
                      RatingBarIndicator(
                        rating: hotel.rating,
                        itemBuilder: (_, __) => const Icon(
                            Icons.star_rounded,
                            color: AppTheme.accentYellow),
                        itemSize: 18,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${hotel.rating.toStringAsFixed(1)} (${hotel.reviewCount} reviews)',
                        style: GoogleFonts.nunito(
                          fontSize: 13,
                          color: AppTheme.textMedium,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // Location & Phone
                  Row(
                    children: [
                      const Icon(Icons.location_on_outlined,
                          color: AppTheme.textLight, size: 16),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          hotel.location,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                    ],
                  ),

                  if (hotel.phone != null) ...[
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.phone_outlined,
                            color: AppTheme.textLight, size: 16),
                        const SizedBox(width: 4),
                        Text(hotel.phone!,
                            style: Theme.of(context).textTheme.bodyMedium),
                      ],
                    ),
                  ],

                  const SizedBox(height: 16),

                  // Description
                  Text(
                    hotel.description,
                    style: Theme.of(context)
                        .textTheme
                        .bodyLarge
                        ?.copyWith(height: 1.5),
                  ),
                ],
              ),
            ),
          ),

          // Tab Bar
          SliverPersistentHeader(
            pinned: true,
            delegate: _SliverTabBarDelegate(
              TabBar(
                controller: _tabController,
                labelColor: AppTheme.primaryOrange,
                unselectedLabelColor: AppTheme.textLight,
                indicatorColor: AppTheme.primaryOrange,
                indicatorWeight: 3,
                labelStyle: GoogleFonts.nunito(
                    fontWeight: FontWeight.w700, fontSize: 15),
                tabs: const [
                  Tab(text: 'Menu'),
                  Tab(text: 'Reviews'),
                ],
              ),
            ),
          ),

          // Tab Content
          SliverFillRemaining(
            child: TabBarView(
              controller: _tabController,
              children: [
                _MenuTab(
                  categories: _categories,
                  selectedCategoryId: _selectedCategoryId,
                  onCategorySelected: (id) =>
                      setState(() => _selectedCategoryId = id),
                  loadingCategories: _loadingCategories,
                  hotelId: hotel.hotelId,
                ),
                _ReviewsTab(hotel: hotel),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuTab extends StatelessWidget {
  final List<CategoryModel> categories;
  final String selectedCategoryId;
  final ValueChanged<String> onCategorySelected;
  final bool loadingCategories;
  final String hotelId;

  const _MenuTab({
    required this.categories,
    required this.selectedCategoryId,
    required this.onCategorySelected,
    required this.loadingCategories,
    required this.hotelId,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<FoodProvider>(
      builder: (_, fp, __) {
        final items = fp.hotelFoodItems
            .where((f) =>
                selectedCategoryId.isEmpty ||
                f.categoryId == selectedCategoryId)
            .toList();

        return Column(
          children: [
            if (categories.isNotEmpty) ...[
              const SizedBox(height: 12),
              SizedBox(
                height: 40,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: categories.length,
                  itemBuilder: (_, i) {
                    final cat = categories[i];
                    final isSelected = cat.categoryId == selectedCategoryId;
                    return GestureDetector(
                      onTap: () => onCategorySelected(cat.categoryId),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        margin: const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppTheme.primaryOrange
                              : Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isSelected
                                ? AppTheme.primaryOrange
                                : const Color(0xFFE0E0E0),
                          ),
                        ),
                        child: Text(
                          cat.categoryName,
                          style: GoogleFonts.nunito(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: isSelected
                                ? Colors.white
                                : AppTheme.textMedium,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],

            const SizedBox(height: 12),

            Expanded(
              child: items.isEmpty
                  ? const Center(child: Text('No items in this category'))
                  : GridView.builder(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        childAspectRatio: 0.75,
                        crossAxisSpacing: 14,
                        mainAxisSpacing: 14,
                      ),
                      itemCount: items.length,
                      itemBuilder: (_, i) => FoodCard(food: items[i]),
                    ),
            ),
          ],
        );
      },
    );
  }
}

class _ReviewsTab extends StatelessWidget {
  final HotelModel hotel;

  const _ReviewsTab({required this.hotel});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ReviewScreen(hotel: hotel),
                ),
              ),
              icon: const Icon(Icons.rate_review_outlined),
              label: const Text('Write a Review'),
            ),
          ),
        ),
        Expanded(
          child: Consumer<ReviewProvider>(
            builder: (_, rp, __) {
              if (rp.reviews.isEmpty) {
                return const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('⭐', style: TextStyle(fontSize: 48)),
                      SizedBox(height: 12),
                      Text('No reviews yet. Be the first!'),
                    ],
                  ),
                );
              }
              return ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: rp.reviews.length,
                itemBuilder: (_, i) => ReviewTile(review: rp.reviews[i]),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _SliverTabBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;

  _SliverTabBarDelegate(this.tabBar);

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(color: Colors.white, child: tabBar);
  }

  @override
  double get maxExtent => tabBar.preferredSize.height;

  @override
  double get minExtent => tabBar.preferredSize.height;

  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) =>
      false;
}
