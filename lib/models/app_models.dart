import 'package:cloud_firestore/cloud_firestore.dart';

class Restaurant {
  final String id;
  final String name;
  final String address;
  final String imageUrl;
  final double rating;
  final double distanceKm;

  Restaurant({
    required this.id,
    required this.name,
    required this.address,
    required this.imageUrl,
    required this.rating,
    required this.distanceKm,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'address': address,
      'imageUrl': imageUrl,
      'rating': rating,
      'distanceKm': distanceKm,
    };
  }

  factory Restaurant.fromMap(String id, Map<String, dynamic> map) {
    return Restaurant(
      id: id,
      name: map['name'] ?? '',
      address: map['address'] ?? '',
      imageUrl: map['imageUrl'] ?? '',
      rating: (map['rating'] ?? 0).toDouble(),
      distanceKm: (map['distanceKm'] ?? 0).toDouble(),
    );
  }
}

class SurpriseBag {
  final String id;
  final String restaurantId;
  final String restaurantName;
  final String title;
  final double originalPrice;
  final double discountedPrice;
  final int quantity;
  final String pickupStartTime;
  final String pickupEndTime;

  SurpriseBag({
    required this.id,
    required this.restaurantId,
    required this.restaurantName,
    required this.title,
    required this.originalPrice,
    required this.discountedPrice,
    required this.quantity,
    required this.pickupStartTime,
    required this.pickupEndTime,
  });

  Map<String, dynamic> toMap() {
    return {
      'restaurantId': restaurantId,
      'restaurantName': restaurantName,
      'title': title,
      'originalPrice': originalPrice,
      'discountedPrice': discountedPrice,
      'quantity': quantity,
      'pickupStartTime': pickupStartTime,
      'pickupEndTime': pickupEndTime,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  factory SurpriseBag.fromMap(String id, Map<String, dynamic> map) {
    return SurpriseBag(
      id: id,
      restaurantId: map['restaurantId'] ?? '',
      restaurantName: map['restaurantName'] ?? '',
      title: map['title'] ?? '',
      originalPrice: (map['originalPrice'] ?? 0).toDouble(),
      discountedPrice: (map['discountedPrice'] ?? 0).toDouble(),
      quantity: (map['quantity'] ?? 0).toInt(),
      pickupStartTime: map['pickupStartTime'] ?? '',
      pickupEndTime: map['pickupEndTime'] ?? '',
    );
  }
}

class Order {
  final String id;
  final String userId;
  final String bagId;
  final String restaurantName;
  final double amountPaid;
  final String status; // 'pending_pickup', 'completed'

  Order({
    required this.id,
    required this.userId,
    required this.bagId,
    required this.restaurantName,
    required this.amountPaid,
    required this.status,
  });

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'bagId': bagId,
      'restaurantName': restaurantName,
      'amountPaid': amountPaid,
      'status': status,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  factory Order.fromMap(String id, Map<String, dynamic> map) {
    return Order(
      id: id,
      userId: map['userId'] ?? '',
      bagId: map['bagId'] ?? '',
      restaurantName: map['restaurantName'] ?? '',
      amountPaid: (map['amountPaid'] ?? 0).toDouble(),
      status: map['status'] ?? 'pending_pickup',
    );
  }
}
