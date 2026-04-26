// lib/models/food_item_model.dart
// Re-exports FoodItemModel which is defined in category_model.dart for convenience.
// FoodItemModel is co-located with CategoryModel because they share the same
// Firestore collection context.
export 'category_model.dart' show FoodItemModel, CategoryModel;
