import 'package:cloud_firestore/cloud_firestore.dart';

class HotelModel {
  final String hotelId;
  final String ownerId;
  final String hotelName;
  final String description;
  final String location;
  final String? imageUrl;
  final String? phone;
  final double rating;
  final int reviewCount;
  final bool isOpen;
  final DateTime createdAt;

  HotelModel({
    required this.hotelId,
    required this.ownerId,
    required this.hotelName,
    required this.description,
    required this.location,
    this.imageUrl,
    this.phone,
    this.rating = 0.0,
    this.reviewCount = 0,
    this.isOpen = true,
    required this.createdAt,
  });

  factory HotelModel.fromMap(Map<String, dynamic> map, String id) {
    return HotelModel(
      hotelId: id,
      ownerId: map['ownerId'] ?? '',
      hotelName: map['hotelName'] ?? '',
      description: map['description'] ?? '',
      location: map['location'] ?? '',
      imageUrl: map['imageUrl'],
      phone: map['phone'],
      rating: (map['rating'] ?? 0.0).toDouble(),
      reviewCount: map['reviewCount'] ?? 0,
      isOpen: map['isOpen'] ?? true,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'ownerId': ownerId,
      'hotelName': hotelName,
      'description': description,
      'location': location,
      'imageUrl': imageUrl,
      'phone': phone,
      'rating': rating,
      'reviewCount': reviewCount,
      'isOpen': isOpen,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  HotelModel copyWith({
    String? hotelName,
    String? description,
    String? location,
    String? imageUrl,
    String? phone,
    double? rating,
    int? reviewCount,
    bool? isOpen,
  }) {
    return HotelModel(
      hotelId: hotelId,
      ownerId: ownerId,
      hotelName: hotelName ?? this.hotelName,
      description: description ?? this.description,
      location: location ?? this.location,
      imageUrl: imageUrl ?? this.imageUrl,
      phone: phone ?? this.phone,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      isOpen: isOpen ?? this.isOpen,
      createdAt: createdAt,
    );
  }
}
