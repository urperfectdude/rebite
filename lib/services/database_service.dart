import 'package:cloud_firestore/cloud_firestore.dart' hide Order;
import '../models/app_models.dart';

class DatabaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ── Surprise Bags ──────────────────────────────────────────────

  /// Get all available surprise bags (quantity > 0)
  Future<List<SurpriseBag>> getNearbyBags() async {
    final snapshot = await _firestore
        .collection('surpriseBags')
        .where('quantity', isGreaterThan: 0)
        .orderBy('quantity', descending: true)
        .get();

    return snapshot.docs
        .map((doc) => SurpriseBag.fromMap(doc.id, doc.data()))
        .toList();
  }

  /// Get bags listed by a specific restaurant
  Future<List<SurpriseBag>> getRestaurantBags(String restaurantId) async {
    final snapshot = await _firestore
        .collection('surpriseBags')
        .where('restaurantId', isEqualTo: restaurantId)
        .get();

    return snapshot.docs
        .map((doc) => SurpriseBag.fromMap(doc.id, doc.data()))
        .toList();
  }

  /// Add a new surprise bag (restaurant action)
  Future<void> addSurpriseBag(SurpriseBag bag) async {
    await _firestore.collection('surpriseBags').add(bag.toMap());
  }

  // ── Purchases & Orders ─────────────────────────────────────────

  /// Purchase a bag: decrement quantity and create an order
  Future<void> purchaseBag(String bagId, String userId, String restaurantName, double amountPaid) async {
    final bagRef = _firestore.collection('surpriseBags').doc(bagId);

    await _firestore.runTransaction((transaction) async {
      final bagSnapshot = await transaction.get(bagRef);
      if (!bagSnapshot.exists) throw Exception('Bag not found');

      final currentQty = (bagSnapshot.data()?['quantity'] ?? 0) as int;
      if (currentQty <= 0) throw Exception('Bag is sold out');

      // Decrement quantity
      transaction.update(bagRef, {'quantity': currentQty - 1});

      // Create order
      final orderRef = _firestore.collection('orders').doc();
      transaction.set(orderRef, {
        'userId': userId,
        'bagId': bagId,
        'restaurantName': restaurantName,
        'amountPaid': amountPaid,
        'status': 'pending_pickup',
        'createdAt': FieldValue.serverTimestamp(),
      });
    });
  }

  /// Get orders for a specific user
  Future<List<Order>> getMyOrders(String userId) async {
    final snapshot = await _firestore
        .collection('orders')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .get();

    return snapshot.docs
        .map((doc) => Order.fromMap(doc.id, doc.data()))
        .toList();
  }

  // ── Restaurant Dashboard ───────────────────────────────────────

  /// Get restaurant user profile data
  Future<Map<String, dynamic>?> getRestaurantProfile(String userId) async {
    final doc = await _firestore.collection('users').doc(userId).get();
    return doc.data();
  }

  /// Get order count and total revenue for a restaurant's bags
  Future<Map<String, dynamic>> getRestaurantMetrics(String restaurantId) async {
    // Get all bags for this restaurant
    final bagsSnapshot = await _firestore
        .collection('surpriseBags')
        .where('restaurantId', isEqualTo: restaurantId)
        .get();

    final bagIds = bagsSnapshot.docs.map((doc) => doc.id).toList();

    int totalOrders = 0;
    double totalRevenue = 0;

    if (bagIds.isNotEmpty) {
      // Firestore 'whereIn' supports max 30 items at a time
      for (var i = 0; i < bagIds.length; i += 30) {
        final chunk = bagIds.sublist(i, i + 30 > bagIds.length ? bagIds.length : i + 30);
        final ordersSnapshot = await _firestore
            .collection('orders')
            .where('bagId', whereIn: chunk)
            .get();

        totalOrders += ordersSnapshot.docs.length;
        for (final doc in ordersSnapshot.docs) {
          totalRevenue += (doc.data()['amountPaid'] ?? 0).toDouble();
        }
      }
    }

    return {
      'totalOrders': totalOrders,
      'totalRevenue': totalRevenue,
    };
  }
}
