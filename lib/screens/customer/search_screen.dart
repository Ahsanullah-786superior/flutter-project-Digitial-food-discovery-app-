import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../providers/food_provider.dart';
import '../../utils/app_theme.dart';
import '../../widgets/food_card.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _searchCtrl = TextEditingController();
  String _selectedSort = '';
  double? _maxPrice;

  static const List<Map<String, String>> _sortOptions = [
    {'key': 'rating', 'label': 'Top Rated'},
    {'key': 'price_low', 'label': 'Price: Low → High'},
    {'key': 'price_high', 'label': 'Price: High → Low'},
  ];

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    context.read<FoodProvider>().searchFoodItems(query);
  }

  void _applyFilters() {
    context.read<FoodProvider>().applyFilters(
          sortBy: _selectedSort.isEmpty ? null : _selectedSort,
          maxPrice: _maxPrice,
        );
  }

  void _showFilterSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => StatefulBuilder(
        builder: (_, setModalState) => Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Filters',
                      style: Theme.of(context).textTheme.headlineMedium),
                  TextButton(
                    onPressed: () {
                      setModalState(() {
                        _selectedSort = '';
                        _maxPrice = null;
                      });
                    },
                    child: const Text('Reset'),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              Text('Sort By',
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 12),

              Wrap(
                spacing: 8,
                children: _sortOptions.map((opt) {
                  final isSelected = _selectedSort == opt['key'];
                  return GestureDetector(
                    onTap: () =>
                        setModalState(() => _selectedSort = opt['key']!),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppTheme.primaryOrange
                            : AppTheme.lightGray,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        opt['label']!,
                        style: GoogleFonts.nunito(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: isSelected
                              ? Colors.white
                              : AppTheme.textDark,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 24),

              Text('Max Price (Rs.)',
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),

              Slider(
                value: _maxPrice ?? 2000,
                min: 100,
                max: 3000,
                divisions: 29,
                activeColor: AppTheme.primaryOrange,
                label: _maxPrice == null
                    ? 'Any'
                    : 'Rs. ${_maxPrice!.toInt()}',
                onChanged: (v) => setModalState(() => _maxPrice = v),
              ),

              Text(
                _maxPrice == null
                    ? 'Any price'
                    : 'Up to Rs. ${_maxPrice!.toInt()}',
                style: Theme.of(context).textTheme.bodyMedium,
              ),

              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    _applyFilters();
                    Navigator.pop(context);
                  },
                  child: const Text('Apply Filters'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.warmCream,
      appBar: AppBar(
        backgroundColor: AppTheme.warmCream,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Text('Search Food',
            style: Theme.of(context).textTheme.headlineMedium),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchCtrl,
                    onChanged: _onSearchChanged,
                    autofocus: false,
                    decoration: InputDecoration(
                      hintText: 'Search Biryani, Karahi, BBQ...',
                      prefixIcon: const Icon(Icons.search,
                          color: AppTheme.textLight, size: 20),
                      suffixIcon: _searchCtrl.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear,
                                  color: AppTheme.textLight, size: 18),
                              onPressed: () {
                                _searchCtrl.clear();
                                context.read<FoodProvider>().clearSearch();
                              },
                            )
                          : null,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                GestureDetector(
                  onTap: _showFilterSheet,
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryOrange,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.tune, color: Colors.white, size: 20),
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: Consumer<FoodProvider>(
              builder: (_, fp, __) {
                if (fp.isSearching) {
                  return const Center(
                    child: CircularProgressIndicator(
                        color: AppTheme.primaryOrange),
                  );
                }

                if (_searchCtrl.text.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('🔍', style: TextStyle(fontSize: 56)),
                        const SizedBox(height: 16),
                        Text(
                          'Search for your favourite food',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Try "Biryani", "Burger" or "Karahi"',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  );
                }

                if (fp.searchResults.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('😕', style: TextStyle(fontSize: 56)),
                        const SizedBox(height: 16),
                        Text(
                          'No results found',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Try searching for something else',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  );
                }

                return GridView.builder(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.75,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                  ),
                  itemCount: fp.searchResults.length,
                  itemBuilder: (_, i) => FoodCard(food: fp.searchResults[i]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
