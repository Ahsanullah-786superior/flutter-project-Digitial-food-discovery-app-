import 'package:cloud_firestore/cloud_firestore.dart';

class CategoryModel {
  final String categoryId;
  final String hotelId;
  final String categoryName;
  final String? icon;
  final int itemCount;

  CategoryModel({
    required this.categoryId,
    required this.hotelId,
    required this.categoryName,
    this.icon,
    this.itemCount = 0,
  });

  factory CategoryModel.fromMap(Map<String, dynamic> map, String id) {
    return CategoryModel(
      categoryId: id,
      hotelId: map['hotelId'] ?? '',
      categoryName: map['categoryName'] ?? '',
      icon: map['icon'],
      itemCount: map['itemCount'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'hotelId': hotelId,
      'categoryName': categoryName,
      'icon': icon,
      'itemCount': itemCount,
    };
  }
}

class FoodItemModel {
  final String foodId;
  final String hotelId;
  final String categoryId;
  final String name;
  final String description;
  final double price;
  final String? imageUrl;
  final double rating;
  final int reviewCount;
  final bool isAvailable;
  final String? hotelName; // denormalized for search
  final DateTime createdAt;

  FoodItemModel({
    required this.foodId,
    required this.hotelId,
    required this.categoryId,
    required this.name,
    required this.description,
    required this.price,
    this.imageUrl,
    this.rating = 0.0,
    this.reviewCount = 0,
    this.isAvailable = true,
    this.hotelName,
    required this.createdAt,
  });

  factory FoodItemModel.fromMap(Map<String, dynamic> map, String id) {
    return FoodItemModel(
      foodId: id,
      hotelId: map['hotelId'] ?? '',
      categoryId: map['categoryId'] ?? '',
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      price: (map['price'] ?? 0.0).toDouble(),
      imageUrl: map['imageUrl'],
      rating: (map['rating'] ?? 0.0).toDouble(),
      reviewCount: map['reviewCount'] ?? 0,
      isAvailable: map['isAvailable'] ?? true,
      hotelName: map['hotelName'],
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'hotelId': hotelId,
      'categoryId': categoryId,
      'name': name,
      'description': description,
      'price': price,
      'imageUrl': imageUrl,
      'rating': rating,
      'reviewCount': reviewCount,
      'isAvailable': isAvailable,
      'hotelName': hotelName,
      'createdAt': Timestamp.fromDate(createdAt),
      // For full-text search simulation
      'nameLower': name.toLowerCase(),
    };
  }

  FoodItemModel copyWith({
    String? categoryId,
    String? name,
    String? description,
    double? price,
    String? imageUrl,
    bool? isAvailable,
  }) {
    return FoodItemModel(
      foodId: foodId,
      hotelId: hotelId,
      categoryId: categoryId ?? this.categoryId,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      imageUrl: imageUrl ?? this.imageUrl,
      rating: rating,
      reviewCount: reviewCount,
      isAvailable: isAvailable ?? this.isAvailable,
      hotelName: hotelName,
      createdAt: createdAt,
    );
  }
}
