class AppConstants {
  // Firestore Collections
  static const String usersCollection = 'users';
  static const String hotelsCollection = 'hotels';
  static const String categoriesCollection = 'categories';
  static const String foodItemsCollection = 'food_items';
  static const String reviewsCollection = 'reviews';
  static const String favoritesCollection = 'favorites';

  // User Roles
  static const String roleCustomer = 'customer';
  static const String roleHotel = 'hotel';

  // Storage Paths
  static const String hotelImagesPath = 'hotel_images';
  static const String foodImagesPath = 'food_images';
  static const String profileImagesPath = 'profile_images';

  // Default Categories
  static const List<String> defaultCategories = [
    'Breakfast',
    'BBQ',
    'Desi',
    'Fast Food',
    'Biryani',
    'Desserts',
    'Drinks',
    'Snacks',
  ];

  // Price Ranges
  static const List<String> priceRanges = [
    'All',
    'Under Rs. 200',
    'Rs. 200 - 500',
    'Rs. 500 - 1000',
    'Above Rs. 1000',
  ];
}

class AppStrings {
  static const String appName = 'Khapa.com';
  static const String tagline = 'Discover Delicious Food Near You';
  static const String loginTitle = 'Welcome Back!';
  static const String signupTitle = 'Create Account';
  static const String roleSelectionTitle = 'Who Are You?';
  static const String customerRole = 'Food Explorer';
  static const String hotelRole = 'Restaurant Owner';
  static const String customerDesc = 'Discover amazing food around you';
  static const String hotelDesc = 'Manage your restaurant menu digitally';
}
