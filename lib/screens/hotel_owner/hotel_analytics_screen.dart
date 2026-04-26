import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../providers/hotel_provider.dart';
import '../../providers/food_provider.dart';
import '../../utils/app_theme.dart';
import '../../models/category_model.dart';
class HotelAnalyticsScreen extends StatelessWidget {
  const HotelAnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final hotel = context.watch<HotelProvider>().myHotel;
    final fp = context.watch<FoodProvider>();

    return Scaffold(
      backgroundColor: AppTheme.warmCream,
      appBar: AppBar(
        backgroundColor: AppTheme.warmCream,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Text('Analytics',
            style: Theme.of(context).textTheme.headlineMedium),
      ),
      body: hotel == null
          ? const Center(child: Text('Set up your restaurant first'))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Rating card
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppTheme.primaryOrange, AppTheme.deepOrange],
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              hotel.rating.toStringAsFixed(1),
                              style: GoogleFonts.playfairDisplay(
                                fontSize: 48,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              'Average Rating',
                              style: GoogleFonts.nunito(
                                color: Colors.white.withValues(alpha: 0.8),
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                        const Spacer(),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            const Text('⭐⭐⭐⭐⭐',
                                style: TextStyle(fontSize: 24)),
                            const SizedBox(height: 8),
                            Text(
                              '${hotel.reviewCount} reviews',
                              style: GoogleFonts.nunito(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Stats grid
                  Text('Overview',
                      style: Theme.of(context).textTheme.headlineMedium),
                  const SizedBox(height: 14),

                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.4,
                    children: [
                      _AnalyticsCard(
                        title: 'Total Items',
                        value: fp.hotelFoodItems.length.toString(),
                        icon: '🍽️',
                        color: const Color(0xFF667EEA),
                      ),
                      _AnalyticsCard(
                        title: 'Available',
                        value: fp.hotelFoodItems
                            .where((f) => f.isAvailable)
                            .length
                            .toString(),
                        icon: '✅',
                        color: AppTheme.successGreen,
                      ),
                      _AnalyticsCard(
                        title: 'Unavailable',
                        value: fp.hotelFoodItems
                            .where((f) => !f.isAvailable)
                            .length
                            .toString(),
                        icon: '⏸️',
                        color: Colors.grey,
                      ),
                      _AnalyticsCard(
                        title: 'Categories',
                        value: context
                            .read<HotelProvider>()
                            .categories
                            .length
                            .toString(),
                        icon: '📂',
                        color: AppTheme.accentYellow,
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Top items by price
                  Text('Menu Price Range',
                      style: Theme.of(context).textTheme.headlineMedium),
                  const SizedBox(height: 14),

                  if (fp.hotelFoodItems.isNotEmpty) ...[
                    _PriceRangeBar(items: fp.hotelFoodItems),
                  ] else
                    const Text('No items to analyze'),

                  const SizedBox(height: 32),
                ],
              ),
            ),
    );
  }
}

class _AnalyticsCard extends StatelessWidget {
  final String title;
  final String value;
  final String icon;
  final Color color;

  const _AnalyticsCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(icon, style: const TextStyle(fontSize: 28)),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: GoogleFonts.nunito(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
              ),
              Text(
                title,
                style: GoogleFonts.nunito(
                  fontSize: 12,
                  color: AppTheme.textMedium,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PriceRangeBar extends StatelessWidget {
  final List<FoodItemModel> items;

  const _PriceRangeBar({required this.items});

  @override
  Widget build(BuildContext context) {
    final prices = items.map((i) => i.price).toList()..sort();
    final min = prices.first;
    final max = prices.last;
    final avg = prices.reduce((a, b) => a + b) / prices.length;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _PriceStat(
                  label: 'Min', value: 'Rs. ${min.toStringAsFixed(0)}'),
              _PriceStat(
                  label: 'Avg',
                  value: 'Rs. ${avg.toStringAsFixed(0)}',
                  highlighted: true),
              _PriceStat(
                  label: 'Max', value: 'Rs. ${max.toStringAsFixed(0)}'),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: max > 0 ? avg / max : 0,
              backgroundColor: AppTheme.primaryOrange.withValues(alpha: 0.15),
              valueColor: const AlwaysStoppedAnimation(AppTheme.primaryOrange),
              minHeight: 8,
            ),
          ),
        ],
      ),
    );
  }
}

class _PriceStat extends StatelessWidget {
  final String label;
  final String value;
  final bool highlighted;

  const _PriceStat(
      {required this.label, required this.value, this.highlighted = false});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: GoogleFonts.nunito(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: highlighted ? AppTheme.primaryOrange : AppTheme.textDark,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.nunito(
            fontSize: 12,
            color: AppTheme.textMedium,
          ),
        ),
      ],
    );
  }
}
