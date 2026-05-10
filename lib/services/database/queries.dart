import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreQueries {
  FirestoreQueries._();

  static Query<Map<String, dynamic>> franchises({
    required FirebaseFirestore firestore,
    bool onlyOpen = false,
    String? cuisine,
  }) {
    Query<Map<String, dynamic>> query = firestore
        .collection('franchises')
        .orderBy('rating', descending: true);

    if (onlyOpen) {
      query = query.where('isOpen', isEqualTo: true);
    }
    if (cuisine != null && cuisine.isNotEmpty) {
      query = query.where('cuisines', arrayContains: cuisine);
    }
    return query;
  }

  static Query<Map<String, dynamic>> menuItems({
    required FirebaseFirestore firestore,
    required String franchiseId,
    String? category,
    bool onlyInStock = false,
  }) {
    Query<Map<String, dynamic>> query = firestore
        .collection('menuItems')
        .where('franchiseId', isEqualTo: franchiseId)
        .orderBy('name');

    if (category != null && category.isNotEmpty && category != 'All') {
      query = query.where('category', isEqualTo: category);
    }
    if (onlyInStock) {
      query = query.where('inStock', isEqualTo: true);
    }
    return query;
  }

  static Query<Map<String, dynamic>> orderHistory({
    required FirebaseFirestore firestore,
    required String userId,
    int limit = 30,
  }) {
    return firestore
        .collection('orders')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .limit(limit);
  }

  static Query<Map<String, dynamic>> activeOrders({
    required FirebaseFirestore firestore,
    required String userId,
    int limit = 10,
  }) {
    return firestore
        .collection('orders')
        .where('userId', isEqualTo: userId)
        .where('status', whereIn: ['preparing', 'pickedUp', 'outForDelivery'])
        .orderBy('createdAt', descending: true)
        .limit(limit);
  }

  static Query<Map<String, dynamic>> reviews({
    required FirebaseFirestore firestore,
    String? orderId,
    String? franchiseId,
    int limit = 20,
  }) {
    Query<Map<String, dynamic>> query = firestore
        .collection('reviews')
        .orderBy('createdAt', descending: true)
        .limit(limit);

    if (orderId != null && orderId.isNotEmpty) {
      query = query.where('orderId', isEqualTo: orderId);
    }
    if (franchiseId != null && franchiseId.isNotEmpty) {
      query = query.where('franchiseId', isEqualTo: franchiseId);
    }
    return query;
  }

  static DocumentReference<Map<String, dynamic>> userProfile({
    required FirebaseFirestore firestore,
    required String userId,
  }) {
    return firestore.collection('users').doc(userId);
  }
}
