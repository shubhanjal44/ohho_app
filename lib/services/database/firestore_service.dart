import 'package:cloud_firestore/cloud_firestore.dart' hide Order;
import 'package:firebase_core/firebase_core.dart';

import '../../models/models.dart';
import 'queries.dart';

class FirestoreService {
  FirestoreService({FirebaseFirestore? firestore})
    : _firestore =
          firestore ??
          (Firebase.apps.isNotEmpty ? FirebaseFirestore.instance : null);

  final FirebaseFirestore? _firestore;

  FirebaseFirestore get _requiredFirestore {
    final firestore = _firestore;
    if (firestore != null) {
      return firestore;
    }
    throw Exception('Firebase is not initialized.');
  }

  Future<List<Franchise>> getFranchises({
    bool onlyOpen = false,
    String? cuisine,
  }) async {
    final snapshot = await FirestoreQueries.franchises(
      firestore: _requiredFirestore,
      onlyOpen: onlyOpen,
      cuisine: cuisine,
    ).get();

    return snapshot.docs
        .map((doc) => Franchise.fromJson(_normalizedDocument(doc)))
        .toList();
  }

  Stream<List<Franchise>> watchFranchises({
    bool onlyOpen = false,
    String? cuisine,
  }) {
    return FirestoreQueries.franchises(
      firestore: _requiredFirestore,
      onlyOpen: onlyOpen,
      cuisine: cuisine,
    ).snapshots().map(
      (snapshot) => snapshot.docs
          .map((doc) => Franchise.fromJson(_normalizedDocument(doc)))
          .toList(),
    );
  }

  Future<List<FoodItem>> getMenuItems({
    required String franchiseId,
    String? category,
    String? searchQuery,
    bool onlyInStock = false,
  }) async {
    final snapshot = await FirestoreQueries.menuItems(
      firestore: _requiredFirestore,
      franchiseId: franchiseId,
      category: category,
      onlyInStock: onlyInStock,
    ).get();

    var items = snapshot.docs
        .map((doc) => FoodItem.fromJson(_normalizedDocument(doc)))
        .toList();

    final query = searchQuery?.trim().toLowerCase();
    if (query != null && query.isNotEmpty) {
      items = items
          .where((item) => item.name.toLowerCase().contains(query))
          .toList();
    }

    return items;
  }

  Stream<List<FoodItem>> watchMenuItems({
    required String franchiseId,
    String? category,
    bool onlyInStock = false,
  }) {
    return FirestoreQueries.menuItems(
      firestore: _requiredFirestore,
      franchiseId: franchiseId,
      category: category,
      onlyInStock: onlyInStock,
    ).snapshots().map(
      (snapshot) => snapshot.docs
          .map((doc) => FoodItem.fromJson(_normalizedDocument(doc)))
          .toList(),
    );
  }

  Future<Order> createOrder(Order order) async {
    final collection = _requiredFirestore.collection('orders');
    final document = order.id.isNotEmpty
        ? collection.doc(order.id)
        : collection.doc();

    final Map<String, dynamic> payload = <String, dynamic>{
      ...order.toJson(),
      'id': document.id,
      'createdAt': FieldValue.serverTimestamp(),
    };

    await document.set(payload, SetOptions(merge: true));

    final snapshot = await document.get();
    return Order.fromJson(_normalizedDocument(snapshot));
  }

  Future<void> saveCart({
    required String userId,
    required List<CartItem> items,
  }) async {
    final cartRef = _requiredFirestore
        .collection('users')
        .doc(userId)
        .collection('private')
        .doc('cart');

    final payload = <String, dynamic>{
      'items': items
          .map(
            (item) => <String, dynamic>{
              'food': item.food.toJson(),
              'quantity': item.quantity,
              'selectedToppings': item.selectedToppings,
              'specialInstructions': item.specialInstructions,
            },
          )
          .toList(),
      'updatedAt': FieldValue.serverTimestamp(),
    };

    await cartRef.set(payload, SetOptions(merge: true));
  }

  Future<List<CartItem>> getCart({required String userId}) async {
    final cartRef = _requiredFirestore
        .collection('users')
        .doc(userId)
        .collection('private')
        .doc('cart');

    final snapshot = await cartRef.get();
    final data = snapshot.data();
    if (data == null) {
      return <CartItem>[];
    }

    final rawItems = (data['items'] as List?) ?? const [];
    return rawItems
        .whereType<Map>()
        .map((entry) => _cartItemFromMap(Map<String, dynamic>.from(entry)))
        .toList();
  }

  Future<void> updateOrderStatus({
    required String orderId,
    required String status,
  }) async {
    await _requiredFirestore.collection('orders').doc(orderId).update({
      'status': status,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<List<Order>> getOrderHistory({
    required String userId,
    int limit = 30,
  }) async {
    final snapshot = await FirestoreQueries.orderHistory(
      firestore: _requiredFirestore,
      userId: userId,
      limit: limit,
    ).get();

    return snapshot.docs
        .map((doc) => Order.fromJson(_normalizedDocument(doc)))
        .toList();
  }

  Stream<Order?> watchOrderStatus(String orderId) {
    return _requiredFirestore.collection('orders').doc(orderId).snapshots().map(
      (doc) {
        if (!doc.exists || doc.data() == null) {
          return null;
        }
        return Order.fromJson(_normalizedDocument(doc));
      },
    );
  }

  Future<void> saveUserProfile(User user) async {
    await FirestoreQueries.userProfile(
      firestore: _requiredFirestore,
      userId: user.id,
    ).set(user.toJson(), SetOptions(merge: true));
  }

  Future<User?> getUserProfile(String userId) async {
    final snapshot = await FirestoreQueries.userProfile(
      firestore: _requiredFirestore,
      userId: userId,
    ).get();

    if (!snapshot.exists || snapshot.data() == null) {
      return null;
    }

    return User.fromJson(_normalizedDocument(snapshot));
  }

  Future<List<Review>> getReviews({
    String? orderId,
    String? franchiseId,
    int limit = 20,
  }) async {
    final snapshot = await FirestoreQueries.reviews(
      firestore: _requiredFirestore,
      orderId: orderId,
      franchiseId: franchiseId,
      limit: limit,
    ).get();

    return snapshot.docs
        .map((doc) => Review.fromJson(_normalizedDocument(doc)))
        .toList();
  }

  Future<void> submitReview(Review review) async {
    final collection = _requiredFirestore.collection('reviews');
    final document = review.id.isNotEmpty
        ? collection.doc(review.id)
        : collection.doc();

    final Map<String, dynamic> payload = <String, dynamic>{
      ...review.toJson(),
      'id': document.id,
      'createdAt': FieldValue.serverTimestamp(),
    };

    await document.set(payload, SetOptions(merge: true));
  }

  Map<String, dynamic> _normalizedDocument(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final source = doc.data() ?? <String, dynamic>{};
    final normalized = _normalizeMap(source);
    normalized.putIfAbsent('id', () => doc.id);
    return normalized;
  }

  Map<String, dynamic> _normalizeMap(Map<String, dynamic> map) {
    return map.map((key, value) => MapEntry(key, _normalizeValue(value)));
  }

  dynamic _normalizeValue(dynamic value) {
    if (value is Timestamp) {
      return value.toDate().toIso8601String();
    }
    if (value is GeoPoint) {
      return {'latitude': value.latitude, 'longitude': value.longitude};
    }
    if (value is Map<String, dynamic>) {
      return _normalizeMap(value);
    }
    if (value is List) {
      return value.map(_normalizeValue).toList();
    }
    return value;
  }

  CartItem _cartItemFromMap(Map<String, dynamic> item) {
    final rawFood = item['food'];
    final foodMap = rawFood is Map<String, dynamic>
        ? rawFood
        : rawFood is Map
        ? Map<String, dynamic>.from(rawFood)
        : <String, dynamic>{};

    return CartItem(
      food: FoodItem.fromJson(foodMap),
      quantity: (item['quantity'] as num?)?.toInt() ?? 1,
      selectedToppings: List<String>.from(
        (item['selectedToppings'] as List?) ?? const [],
      ),
      specialInstructions: item['specialInstructions'] as String? ?? '',
    );
  }
}
