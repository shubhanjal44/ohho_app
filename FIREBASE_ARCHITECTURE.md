# Ohho Backend Architecture & Firebase Integration Guide

## Overview

This document outlines the complete backend architecture for the Ohho Food Delivery app and provides step-by-step Firebase integration instructions.

## Architecture Diagram

```
┌─────────────────────────────────────────────────────────────┐
│                      Ohho Mobile App (Flutter)              │
└─────────────────────────────────────────────────────────────┘
                              │
                ┌─────────────┴─────────────┐
                │                           │
        ┌───────▼────────┐        ┌────────▼────────┐
        │  Authentication │        │  API Services   │
        │  Service        │        │  (REST/GraphQL) │
        └───────┬────────┘        └────────┬────────┘
                │                          │
        ┌───────▼──────────────────────────▼────────┐
        │      Firebase Cloud Platform              │
        ├─────────────────────────────────────────┤
        │                                          │
        │  ┌─────────────────────────────────┐    │
        │  │  Authentication (Firebase Auth) │    │
        │  └─────────────────────────────────┘    │
        │                                          │
        │  ┌─────────────────────────────────┐    │
        │  │  Realtime Database              │    │
        │  │  - Users                         │    │
        │  │  - Franchises                    │    │
        │  │  - Menu Items                    │    │
        │  │  - Orders                        │    │
        │  │  - Reviews                       │    │
        │  └─────────────────────────────────┘    │
        │                                          │
        │  ┌─────────────────────────────────┐    │
        │  │  Cloud Storage                   │    │
        │  │  - User Avatars                  │    │
        │  │  - Food Images                   │    │
        │  │  - Franchise Logos               │    │
        │  └─────────────────────────────────┘    │
        │                                          │
        │  ┌─────────────────────────────────┐    │
        │  │  Cloud Functions                │    │
        │  │  - Payment Processing            │    │
        │  │  - Order Notifications           │    │
        │  │  - Analytics                     │    │
        │  └─────────────────────────────────┘    │
        │                                          │
        └──────────────────────────────────────────┘
                            │
        ┌───────────────────┼───────────────────┐
        │                   │                   │
    ┌───▼───┐        ┌─────▼────┐        ┌────▼────┐
    │Razorpay│        │Twilio SMS │       │Google   │
    │Payment  │        │Notifications     │Maps API │
    │Gateway  │        │                  │         │
    └─────────┘        └──────────┘       └─────────┘
```

## Database Schema

### Firestore Collections

#### 1. Users Collection
```firestore
users/
  {userId}/
    - email: string
    - phone: string
    - name: string
    - avatar: string (storage URL)
    - address: {
        street: string
        city: string
        state: string
        pincode: string
        latitude: number
        longitude: number
      }
    - loyaltyPoints: number
    - walletBalance: number
    - tier: "bronze" | "silver" | "gold" | "platinum"
    - preferences: {
        notifications: boolean
        offers: boolean
        language: string
      }
    - createdAt: timestamp
    - updatedAt: timestamp
    - savedAddresses: [] // Reference to addresses subcollection
    - savedPaymentMethods: [] // Reference to payment methods
```

#### 2. Franchises Collection
```firestore
franchises/
  {franchiseId}/
    - name: string
    - logo: string (storage URL)
    - city: string
    - address: string
    - location: geopoint
    - rating: number (0-5)
    - reviewCount: number
    - deliveryTime: number (minutes)
    - deliveryFee: number
    - minOrder: number
    - maxDeliveryDistance: number (km)
    - operatingHours: {
        monday: { open: "09:00", close: "23:00", closed: false }
        tuesday: { open: "09:00", close: "23:00", closed: false }
        ... // for all 7 days
      }
    - isOpen: boolean
    - cuisine: [] // ["North Indian", "Fast Food", etc.]
    - images: [] // Array of image URLs
    - owner: {
        name: string
        email: string
        phone: string
      }
    - stats: {
        totalOrders: number
        totalRevenue: number
        averageRating: number
        totalReviews: number
      }
    - createdAt: timestamp
    - updatedAt: timestamp
```

#### 3. Menu Items Collection
```firestore
franchises/{franchiseId}/menuItems/
  {itemId}/
    - name: string
    - description: string
    - category: string
    - price: number
    - discountedPrice: number (optional)
    - discount: number (percentage, optional)
    - image: string (storage URL)
    - ingredients: []
    - calories: number
    - preparationTime: number (minutes)
    - spiceLevel: 1-5
    - vegetarian: boolean
    - vegan: boolean
    - gluten-free: boolean
    - rating: number (0-5)
    - reviewCount: number
    - stock: number
    - available: boolean
    - toppings: [
        {
          id: string
          name: string
          price: number
          available: boolean
        }
      ]
    - createdAt: timestamp
    - updatedAt: timestamp
```

#### 4. Orders Collection
```firestore
orders/
  {orderId}/
    - orderNumber: string
    - userId: string
    - franchiseId: string
    - items: [
        {
          itemId: string
          name: string
          quantity: number
          price: number
          selectedToppings: []
          specialInstructions: string
          subtotal: number
        }
      ]
    - deliveryAddress: {
        street: string
        city: string
        state: string
        pincode: string
        latitude: number
        longitude: number
      }
    - pricing: {
        subtotal: number
        tax: number (5% or applicable)
        deliveryFee: number
        discount: number
        total: number
      }
    - paymentMethod: "upi" | "card" | "wallet" | "cod"
    - paymentStatus: "pending" | "completed" | "failed" | "refunded"
    - status: "placed" | "preparing" | "picked_up" | "out_for_delivery" | "delivered" | "cancelled"
    - timeline: [
        {
          status: string
          timestamp: timestamp
          notes: string
        }
      ]
    - deliveryPartner: {
        id: string
        name: string
        rating: number
        phone: string
        vehicle: string
        location: geopoint
      }
    - specialInstructions: string
    - rating: {
        score: number (1-5)
        review: string
        timestamp: timestamp
      }
    - createdAt: timestamp
    - updatedAt: timestamp
    - estimatedDeliveryTime: timestamp
```

#### 5. Reviews & Ratings Collection
```firestore
reviews/
  {reviewId}/
    - userId: string
    - franchiseId: string
    - orderId: string
    - foodItems: [
        {
          itemId: string
          rating: number (1-5)
          comment: string
        }
      ]
    - overallRating: number (1-5)
    - overallComment: string
    - images: [] // Array of review image URLs
    - helpful: number (count of helpful votes)
    - createdAt: timestamp
    - verified: boolean (verified purchase)
```

#### 6. Promos & Coupons Collection
```firestore
promos/
  {promoId}/
    - code: string (unique)
    - title: string
    - description: string
    - discountType: "percentage" | "fixed"
    - discountValue: number
    - maxDiscount: number
    - minOrderAmount: number
    - usageLimit: number
    - usedCount: number
    - applicableTo: [] // franchise IDs or "all"
    - validFrom: timestamp
    - validUntil: timestamp
    - active: boolean
```

#### 7. Loyalty Rewards Collection
```firestore
users/{userId}/rewards/
  {rewardId}/
    - points: number
    - amount: number (in ₹)
    - source: "order" | "referral" | "review" | "bonus"
    - expiryDate: timestamp
    - redeemed: boolean
    - redeemedAt: timestamp
    - createdAt: timestamp
```

## Firebase Setup Steps

### Step 1: Create Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com)
2. Click "Add project"
3. Enter project name: "Ohho"
4. Enable Google Analytics (optional)
5. Click "Create project"

### Step 2: Register Android App

1. In Firebase Console, click "Add app" → Select "Android"
2. Enter package name: `com.ohho.fooddelivery`
3. Enter app nickname: "Ohho Android"
4. Download `google-services.json`
5. Place in `android/app/` directory
6. Add to `android/build.gradle`:

```gradle
dependencies {
    classpath 'com.google.gms:google-services:4.3.15'
}
```

7. Add to `android/app/build.gradle`:

```gradle
apply plugin: 'com.google.gms.google-services'

dependencies {
    implementation 'com.google.firebase:firebase-bom:32.2.3'
    implementation 'com.google.firebase:firebase-auth'
    implementation 'com.google.firebase:firebase-firestore'
    implementation 'com.google.firebase:firebase-storage'
    implementation 'com.google.firebase:firebase-messaging'
}
```

### Step 3: Register iOS App

1. In Firebase Console, click "Add app" → Select "iOS"
2. Enter bundle ID: `com.ohho.fooddelivery`
3. Download `GoogleService-Info.plist`
4. Open iOS project in Xcode
5. Add file to Runner project (check "Copy items if needed")

### Step 4: Enable Authentication

1. Go to Authentication in Firebase Console
2. Enable providers:
   - Email/Password
   - Google Sign-In
   - Phone Number
3. Configure authorized domains

### Step 5: Create Firestore Database

1. Go to Firestore Database
2. Click "Create Database"
3. Select region (asia-south1 for India)
4. Start in **test mode** (development)
5. Later, set up proper security rules

### Step 6: Set Security Rules

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    
    // Users - Only owner can read/write their own data
    match /users/{userId} {
      allow read, write: if request.auth.uid == userId;
      allow read: if request.auth.uid != null; // For public profile
    }
    
    // Franchises - Anyone can read, only admin can write
    match /franchises/{franchiseId} {
      allow read: if request.auth.uid != null;
      allow write: if isAdmin();
      
      // Menu items - Anyone can read
      match /menuItems/{itemId} {
        allow read: if request.auth.uid != null;
        allow write: if isAdmin();
      }
    }
    
    // Orders - User can read/write own orders
    match /orders/{orderId} {
      allow read, write: if request.auth.uid == resource.data.userId;
      allow write: if request.auth.uid != null && 
                     request.resource.data.userId == request.auth.uid &&
                     validateOrder();
    }
    
    // Reviews - Anyone can read, owner can write
    match /reviews/{reviewId} {
      allow read: if request.auth.uid != null;
      allow create: if request.auth.uid != null &&
                      request.resource.data.userId == request.auth.uid;
      allow update, delete: if request.auth.uid == resource.data.userId;
    }
    
    // Helper functions
    function isAdmin() {
      return request.auth.token.admin == true;
    }
    
    function validateOrder() {
      return request.resource.data.keys().hasAll(['userId', 'franchiseId', 'items', 'pricing'])
             && request.resource.data.items.size() > 0
             && request.resource.data.pricing.total > 0;
    }
  }
}
```

### Step 7: Configure Storage

1. Go to Cloud Storage
2. Click "Get Started"
3. Select location (asia-south1)
4. Create rules:

```
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    match /users/{userId}/{allPaths=**} {
      allow read, write: if request.auth.uid == userId;
    }
    match /franchises/{franchiseId}/{allPaths=**} {
      allow read: if request.auth != null;
      allow write: if isAdmin();
    }
    match /food/{franchiseId}/{allPaths=**} {
      allow read: if request.auth != null;
      allow write: if isAdmin();
    }
    match /reviews/{userId}/{allPaths=**} {
      allow read: if request.auth != null;
      allow write: if request.auth.uid == userId;
    }
  }
}
```

### Step 8: Setup Cloud Messaging

1. Go to Cloud Messaging
2. Upload Android Service Account private key
3. Configure sending in Cloud Functions

## Service Layer Implementation

### 1. Authentication Service

```dart
class AuthService {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  
  Future<UserModel?> signUp(String email, String password, String name) async {
    try {
      UserCredential result = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      // Create user document in Firestore
      await FirebaseFirestore.instance
          .collection('users')
          .doc(result.user!.uid)
          .set({
            'email': email,
            'name': name,
            'createdAt': FieldValue.serverTimestamp(),
            'walletBalance': 0,
            'loyaltyPoints': 0,
            'tier': 'bronze',
          });
      
      return UserModel.fromFirebase(result.user!);
    } catch (e) {
      throw AuthException(e.toString());
    }
  }
  
  Future<UserModel?> login(String email, String password) async {
    try {
      UserCredential result = await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return UserModel.fromFirebase(result.user!);
    } catch (e) {
      throw AuthException(e.toString());
    }
  }
  
  Future<void> logout() async {
    await _firebaseAuth.signOut();
  }
  
  Stream<UserModel?> get authStateChanges {
    return _firebaseAuth.authStateChanges().map((User? user) {
      return user != null ? UserModel.fromFirebase(user) : null;
    });
  }
}
```

### 2. Firestore Service

```dart
class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  
  // Franchises
  Future<List<FranchiseModel>> getFranchises() async {
    try {
      QuerySnapshot snapshot = await _db.collection('franchises').get();
      return snapshot.docs
          .map((doc) => FranchiseModel.fromJson(doc.data() as Map))
          .toList();
    } catch (e) {
      throw FirestoreException(e.toString());
    }
  }
  
  Future<FranchiseModel?> getFranchiseById(String id) async {
    try {
      DocumentSnapshot doc = await _db.collection('franchises').doc(id).get();
      return FranchiseModel.fromJson(doc.data() as Map);
    } catch (e) {
      throw FirestoreException(e.toString());
    }
  }
  
  // Menu Items
  Future<List<FoodItemModel>> getMenuItems(String franchiseId) async {
    try {
      QuerySnapshot snapshot = await _db
          .collection('franchises')
          .doc(franchiseId)
          .collection('menuItems')
          .get();
      return snapshot.docs
          .map((doc) => FoodItemModel.fromJson(doc.data() as Map))
          .toList();
    } catch (e) {
      throw FirestoreException(e.toString());
    }
  }
  
  // Orders
  Future<void> createOrder(OrderModel order) async {
    try {
      await _db.collection('orders').doc(order.id).set(order.toJson());
    } catch (e) {
      throw FirestoreException(e.toString());
    }
  }
  
  Stream<List<OrderModel>> getUserOrders(String userId) {
    try {
      return _db
          .collection('orders')
          .where('userId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .snapshots()
          .map((snapshot) => snapshot.docs
              .map((doc) => OrderModel.fromJson(doc.data()))
              .toList());
    } catch (e) {
      throw FirestoreException(e.toString());
    }
  }
}
```

### 3. Storage Service

```dart
class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;
  
  Future<String> uploadUserAvatar(String userId, File imageFile) async {
    try {
      final ref = _storage.ref('users/$userId/avatar.jpg');
      final uploadTask = ref.putFile(imageFile);
      final taskSnapshot = await uploadTask;
      return await taskSnapshot.ref.getDownloadURL();
    } catch (e) {
      throw StorageException(e.toString());
    }
  }
  
  Future<String> uploadFoodImage(String franchiseId, File imageFile) async {
    try {
      final filename = '${DateTime.now().millisecondsSinceEpoch}.jpg';
      final ref = _storage.ref('food/$franchiseId/$filename');
      final uploadTask = ref.putFile(imageFile);
      final taskSnapshot = await uploadTask;
      return await taskSnapshot.ref.getDownloadURL();
    } catch (e) {
      throw StorageException(e.toString());
    }
  }
}
```

## Payment Integration (Razorpay)

```dart
class PaymentService {
  final Razorpay _razorpay = Razorpay();
  
  void initializePayment() {
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }
  
  void processPayment({
    required double amount,
    required String orderId,
  }) {
    var options = {
      'key': 'rzp_live_YOUR_KEY_ID',
      'amount': (amount * 100).toInt(), // Amount in paise
      'currency': 'INR',
      'name': 'Ohho',
      'order_id': orderId,
      'description': 'Food Delivery Order',
      'prefill': {
        'contact': '9999999999',
        'email': 'customer@example.com'
      }
    };
    
    try {
      _razorpay.open(options);
    } catch (e) {
      print(e.toString());
    }
  }
  
  void _handlePaymentSuccess(PaymentSuccessResponse response) {
    // Update order status in Firebase
    FirebaseFirestore.instance
        .collection('orders')
        .doc(response.orderId)
        .update({
          'paymentStatus': 'completed',
          'paymentId': response.paymentId,
        });
  }
}
```

## Push Notifications (Firebase Cloud Messaging)

```dart
class NotificationService {
  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  
  Future<void> initialize() async {
    // Request permission on iOS
    await _firebaseMessaging.requestPermission();
    
    // Get FCM token and save to Firestore
    String? token = await _firebaseMessaging.getToken();
    if (token != null) {
      final userId = FirebaseAuth.instance.currentUser?.uid;
      await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .update({'fcmToken': token});
    }
    
    // Handle foreground messages
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      if (message.notification != null) {
        _showNotification(message);
      }
    });
    
    // Handle background messages
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  }
  
  void _showNotification(RemoteMessage message) {
    // Show local notification using flutter_local_notifications
  }
}
```

## Real-Time Order Updates

```dart
Stream<OrderModel> listenToOrderUpdates(String orderId) {
  return FirebaseFirestore.instance
      .collection('orders')
      .doc(orderId)
      .snapshots()
      .map((snapshot) => OrderModel.fromJson(snapshot.data()!));
}

Stream<List<OrderModel>> listenToUserOrders(String userId) {
  return FirebaseFirestore.instance
      .collection('orders')
      .where('userId', isEqualTo: userId)
      .orderBy('createdAt', descending: true)
      .limit(50)
      .snapshots()
      .map((snapshot) => snapshot.docs
          .map((doc) => OrderModel.fromJson(doc.data()))
          .toList());
}
```

## Deployment Checklist

- [ ] Firebase project created
- [ ] Android & iOS apps registered
- [ ] Google services JSON configured
- [ ] Firestore database created
- [ ] Security rules deployed
- [ ] Storage configured
- [ ] Authentication providers enabled
- [ ] Cloud Functions deployed
- [ ] Razorpay keys configured
- [ ] Firebase Cloud Messaging setup
- [ ] Google Maps API key configured
- [ ] Environment variables configured
- [ ] Staging environment tested
- [ ] Production deployment ready

## Cost Optimization

1. **Firestore**: Use document compression, batch writes
2. **Storage**: Compress images before upload, set retention policies
3. **Cloud Functions**: Minimize cold starts, optimize code
4. **Bandwidth**: Use CDN for static assets

---

**Next Steps**: Implement services following this architecture and integrate with controllers
