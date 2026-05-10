import 'dart:async';
import 'dart:typed_data';

import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:get/get.dart';

import '../models/models.dart';
import '../services/auth/auth_service.dart';
import '../services/database/firestore_service.dart';
import '../services/location/location_service.dart';
import '../services/storage/storage_service.dart';

class CartController extends GetxController {
  CartController({FirestoreService? firestoreService})
    : _firestoreService = firestoreService ?? FirestoreService();

  final FirestoreService _firestoreService;
  final RxList<CartItem> cartItems = <CartItem>[].obs;
  final RxString appliedPromoCode = ''.obs;
  final RxDouble promoDiscount = 0.0.obs;
  final RxnString syncedUserId = RxnString();

  static const int maxQuantityPerItem = 20;

  Future<void> bindUserCart(String userId) async {
    syncedUserId.value = userId;
    try {
      cartItems.value = await _firestoreService.getCart(userId: userId);
    } catch (_) {
      // Keep local cart when backend is unavailable.
    }
  }

  void addToCart(FoodItem food, {int quantity = 1}) {
    final existingIndex = cartItems.indexWhere(
      (item) => item.food.id == food.id,
    );
    final normalizedQuantity = quantity.clamp(1, maxQuantityPerItem);

    if (existingIndex != -1) {
      final existingItem = cartItems[existingIndex];
      final updatedQuantity = (existingItem.quantity + normalizedQuantity)
          .clamp(1, maxQuantityPerItem);

      cartItems[existingIndex] = CartItem(
        food: food,
        quantity: updatedQuantity,
        selectedToppings: existingItem.selectedToppings,
        specialInstructions: existingItem.specialInstructions,
      );
      unawaited(_persistCartIfBound());
      return;
    }

    cartItems.add(CartItem(food: food, quantity: normalizedQuantity));
    unawaited(_persistCartIfBound());
  }

  void removeFromCart(String foodId) {
    cartItems.removeWhere((item) => item.food.id == foodId);
    unawaited(_persistCartIfBound());
  }

  void updateQuantity(String foodId, int quantity) {
    final index = cartItems.indexWhere((item) => item.food.id == foodId);
    if (index == -1) {
      return;
    }

    if (quantity <= 0) {
      cartItems.removeAt(index);
      unawaited(_persistCartIfBound());
      return;
    }

    final item = cartItems[index];
    cartItems[index] = CartItem(
      food: item.food,
      quantity: quantity.clamp(1, maxQuantityPerItem),
      selectedToppings: item.selectedToppings,
      specialInstructions: item.specialInstructions,
    );
    unawaited(_persistCartIfBound());
  }

  void updateToppings(String foodId, List<String> toppings) {
    final index = cartItems.indexWhere((item) => item.food.id == foodId);
    if (index == -1) {
      return;
    }

    final item = cartItems[index];
    cartItems[index] = CartItem(
      food: item.food,
      quantity: item.quantity,
      selectedToppings: toppings,
      specialInstructions: item.specialInstructions,
    );
    unawaited(_persistCartIfBound());
  }

  void updateSpecialInstructions(String foodId, String instructions) {
    final index = cartItems.indexWhere((item) => item.food.id == foodId);
    if (index == -1) {
      return;
    }

    final item = cartItems[index];
    cartItems[index] = CartItem(
      food: item.food,
      quantity: item.quantity,
      selectedToppings: item.selectedToppings,
      specialInstructions: instructions,
    );
    unawaited(_persistCartIfBound());
  }

  bool applyPromoCode(String code) {
    final normalized = code.trim().toUpperCase();
    final discount = switch (normalized) {
      'OHHO50' => 50.0,
      'WELCOME10' => subtotal * 0.10,
      'FREESHIP' => deliveryFee,
      _ => 0.0,
    };

    if (discount <= 0) {
      appliedPromoCode.value = '';
      promoDiscount.value = 0.0;
      return false;
    }

    appliedPromoCode.value = normalized;
    promoDiscount.value = discount;
    return true;
  }

  void clearPromoCode() {
    appliedPromoCode.value = '';
    promoDiscount.value = 0.0;
  }

  void clearCart() {
    cartItems.clear();
    clearPromoCode();
    unawaited(_persistCartIfBound());
  }

  double get subtotal =>
      cartItems.fold(0, (sum, item) => sum + item.totalPrice);

  double get tax => subtotal * 0.05;

  double get deliveryFee => subtotal > 500 ? 0 : 50;

  double get totalBeforeDiscount => subtotal + tax + deliveryFee;

  double get total =>
      (totalBeforeDiscount - promoDiscount.value).clamp(0, double.infinity);

  int get itemCount => cartItems.fold(0, (sum, item) => sum + item.quantity);

  bool get isEmpty => cartItems.isEmpty;

  Future<void> _persistCartIfBound() async {
    final userId = syncedUserId.value;
    if (userId == null || userId.isEmpty) {
      return;
    }

    try {
      await _firestoreService.saveCart(
        userId: userId,
        items: cartItems.toList(),
      );
    } catch (_) {
      // Best-effort persistence.
    }
  }
}

class MenuController extends GetxController {
  MenuController({FirestoreService? firestoreService})
    : _firestoreService = firestoreService ?? FirestoreService();

  final FirestoreService _firestoreService;

  final RxList<FoodItem> foodItems = <FoodItem>[].obs;
  final RxList<String> categories = <String>[].obs;
  final RxString selectedCategory = 'All'.obs;
  final RxBool isLoading = false.obs;
  final RxString searchQuery = ''.obs;
  final RxnString errorMessage = RxnString();
  final RxString selectedFranchiseId = ''.obs;

  StreamSubscription<List<FoodItem>>? _menuSubscription;

  @override
  void onInit() {
    super.onInit();
    categories.value = ['All', 'Burgers', 'Pizza', 'Desserts', 'Beverages'];
    loadFoodItems();
  }

  Future<void> loadFoodItems({String? franchiseId}) async {
    if (franchiseId != null && franchiseId.isNotEmpty) {
      selectedFranchiseId.value = franchiseId;
    }

    isLoading.value = true;
    errorMessage.value = null;

    try {
      if (selectedFranchiseId.value.isNotEmpty) {
        final remoteItems = await _firestoreService.getMenuItems(
          franchiseId: selectedFranchiseId.value,
        );

        if (remoteItems.isNotEmpty) {
          foodItems.value = remoteItems;
          _refreshCategories(remoteItems);
          isLoading.value = false;
          return;
        }
      }

      foodItems.value = _mockFoodItems();
      _refreshCategories(foodItems);
    } catch (_) {
      foodItems.value = _mockFoodItems();
      _refreshCategories(foodItems);
      errorMessage.value = 'Using offline menu data.';
    } finally {
      isLoading.value = false;
    }
  }

  void enableRealtimeStockUpdates({required String franchiseId}) {
    _menuSubscription?.cancel();
    selectedFranchiseId.value = franchiseId;

    _menuSubscription = _firestoreService
        .watchMenuItems(franchiseId: franchiseId)
        .listen((items) {
          if (items.isNotEmpty) {
            foodItems.value = items;
            _refreshCategories(items);
          }
        });
  }

  void disableRealtimeStockUpdates() {
    _menuSubscription?.cancel();
    _menuSubscription = null;
  }

  void filterByCategory(String category) {
    selectedCategory.value = category;
  }

  void searchFood(String query) {
    searchQuery.value = query;
  }

  List<FoodItem> get filteredItems {
    var items = foodItems.toList();

    if (selectedCategory.value != 'All') {
      items = items
          .where((item) => item.category == selectedCategory.value)
          .toList();
    }

    if (searchQuery.value.isNotEmpty) {
      final query = searchQuery.value.toLowerCase();
      items = items
          .where(
            (item) =>
                item.name.toLowerCase().contains(query) ||
                item.description.toLowerCase().contains(query),
          )
          .toList();
    }

    return items;
  }

  FoodItem? getFoodById(String id) {
    try {
      return foodItems.firstWhere((item) => item.id == id);
    } catch (_) {
      return null;
    }
  }

  void _refreshCategories(List<FoodItem> items) {
    final dynamicCategories =
        items.map((item) => item.category).toSet().toList()..sort();
    categories.value = ['All', ...dynamicCategories];

    if (!categories.contains(selectedCategory.value)) {
      selectedCategory.value = 'All';
    }
  }

  List<FoodItem> _mockFoodItems() {
    return [
      FoodItem(
        id: '1',
        name: 'Classic Burger',
        description: 'Juicy beef patty with fresh lettuce and tomato',
        price: 299,
        category: 'Burgers',
        imageUrl:
            'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=400&h=300&fit=crop',
        rating: 4.8,
        reviews: 245,
        inStock: true,
        preparationTime: 15,
        franchiseId: 'f1',
      ),
      FoodItem(
        id: '2',
        name: 'Spicy Chicken Burger',
        description: 'Crispy fried chicken with spicy mayo',
        price: 329,
        category: 'Burgers',
        imageUrl:
            'https://images.unsplash.com/photo-1562547256-f8f2191e0ebc?w=400&h=300&fit=crop',
        rating: 4.6,
        reviews: 189,
        inStock: true,
        preparationTime: 18,
        franchiseId: 'f1',
      ),
      FoodItem(
        id: '3',
        name: 'Margherita Pizza',
        description: 'Fresh mozzarella, tomato, and basil',
        price: 399,
        category: 'Pizza',
        imageUrl:
            'https://images.unsplash.com/photo-1604068549290-dea0e4a305ca?w=400&h=300&fit=crop',
        rating: 4.7,
        reviews: 312,
        inStock: true,
        preparationTime: 25,
        franchiseId: 'f1',
      ),
      FoodItem(
        id: '4',
        name: 'Chocolate Cake',
        description: 'Rich chocolate layer cake with cream',
        price: 199,
        category: 'Desserts',
        imageUrl:
            'https://images.unsplash.com/photo-1578985545062-69928b1d9587?w=400&h=300&fit=crop',
        rating: 4.9,
        reviews: 428,
        inStock: true,
        preparationTime: 5,
        franchiseId: 'f1',
      ),
      FoodItem(
        id: '5',
        name: 'Iced Coffee',
        description: 'Chilled coffee with milk and ice',
        price: 129,
        category: 'Beverages',
        imageUrl:
            'https://images.unsplash.com/photo-1461023058943-07fcbe16d735?w=400&h=300&fit=crop',
        rating: 4.5,
        reviews: 567,
        inStock: true,
        preparationTime: 3,
        franchiseId: 'f1',
      ),
    ];
  }

  @override
  void onClose() {
    _menuSubscription?.cancel();
    super.onClose();
  }
}

class FranchiseController extends GetxController {
  FranchiseController({
    FirestoreService? firestoreService,
    LocationService? locationService,
  }) : _firestoreService = firestoreService ?? FirestoreService(),
       _locationService = locationService ?? LocationService();

  final FirestoreService _firestoreService;
  final LocationService _locationService;

  final RxList<Franchise> franchises = <Franchise>[].obs;
  final Rx<Franchise?> selectedFranchise = Rx<Franchise?>(null);
  final RxBool isLoading = false.obs;
  final RxnString errorMessage = RxnString();

  @override
  void onInit() {
    super.onInit();
    loadFranchises();
  }

  Future<void> loadFranchises({bool onlyOpen = false, String? cuisine}) async {
    isLoading.value = true;
    errorMessage.value = null;

    try {
      final remote = await _firestoreService.getFranchises(
        onlyOpen: onlyOpen,
        cuisine: cuisine,
      );

      franchises.value = remote.isEmpty ? _mockFranchises() : remote;
    } catch (_) {
      franchises.value = _mockFranchises();
      errorMessage.value = 'Using offline franchise data.';
    } finally {
      isLoading.value = false;
    }
  }

  void selectFranchise(Franchise franchise) {
    selectedFranchise.value = franchise;
  }

  Franchise? getFranchiseById(String id) {
    try {
      return franchises.firstWhere((item) => item.id == id);
    } catch (_) {
      return null;
    }
  }

  List<Franchise> getOpenFranchises() {
    return franchises.where((f) => f.isOpen).toList();
  }

  List<Franchise> filterByCuisine(String cuisine) {
    return franchises.where((f) => f.cuisines.contains(cuisine)).toList();
  }

  Future<List<Franchise>> filterByLocation({
    required double userLatitude,
    required double userLongitude,
    double maxDistanceKm = 10,
  }) async {
    final nearby = <Franchise>[];

    for (final franchise in franchises) {
      final isWithinRange = _locationService.isWithinRadiusKm(
        centerLatitude: userLatitude,
        centerLongitude: userLongitude,
        targetLatitude: franchise.latitude,
        targetLongitude: franchise.longitude,
        radiusKm: maxDistanceKm,
      );
      if (isWithinRange) {
        nearby.add(franchise);
      }
    }

    return nearby;
  }

  Future<List<Franchise>> getNearbyFranchises({
    double maxDistanceKm = 10,
  }) async {
    final position = await _locationService.getCurrentLocation();
    return filterByLocation(
      userLatitude: position.latitude,
      userLongitude: position.longitude,
      maxDistanceKm: maxDistanceKm,
    );
  }

  List<Franchise> _mockFranchises() {
    return [
      Franchise(
        id: 'f1',
        name: 'Ohho Downtown',
        address: '123 Main Street, City Center',
        latitude: 28.6139,
        longitude: 77.2090,
        phone: '+91-9876543210',
        isOpen: true,
        imageUrl:
            'https://images.unsplash.com/photo-1567521464027-f127ff144326?w=600&h=400&fit=crop',
        rating: 4.8,
        reviews: 1250,
        cuisines: ['Burgers', 'Pizza', 'Desserts'],
        minDeliveryTime: 20,
        maxDeliveryTime: 45,
        deliveryFee: 50,
        prepareTimeMultiplier: 1,
      ),
      Franchise(
        id: 'f2',
        name: 'Ohho North',
        address: '456 North Avenue, Sector 5',
        latitude: 28.6200,
        longitude: 77.2100,
        phone: '+91-9876543211',
        isOpen: true,
        imageUrl:
            'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=600&h=400&fit=crop',
        rating: 4.6,
        reviews: 890,
        cuisines: ['Burgers', 'Beverages'],
        minDeliveryTime: 25,
        maxDeliveryTime: 50,
        deliveryFee: 60,
        prepareTimeMultiplier: 1,
      ),
      Franchise(
        id: 'f3',
        name: 'Ohho South',
        address: '789 South Road, Sector 10',
        latitude: 28.6050,
        longitude: 77.2050,
        phone: '+91-9876543212',
        isOpen: false,
        imageUrl:
            'https://images.unsplash.com/photo-1555939594-58d7cb561296?w=600&h=400&fit=crop',
        rating: 4.7,
        reviews: 756,
        cuisines: ['Pizza', 'Desserts'],
        minDeliveryTime: 30,
        maxDeliveryTime: 55,
        deliveryFee: 70,
        prepareTimeMultiplier: 1,
      ),
    ];
  }
}

class OrderController extends GetxController {
  OrderController({FirestoreService? firestoreService})
    : _firestoreService = firestoreService ?? FirestoreService();

  final FirestoreService _firestoreService;

  final RxList<Order> orders = <Order>[].obs;
  final Rx<Order?> currentOrder = Rx<Order?>(null);
  final RxBool isLoading = false.obs;
  final RxnString errorMessage = RxnString();

  StreamSubscription<Order?>? _orderSubscription;

  Future<Order> createOrder(Order order) async {
    isLoading.value = true;
    errorMessage.value = null;

    try {
      final created = await _firestoreService.createOrder(order);
      _insertOrReplaceOrder(created);
      currentOrder.value = created;
      return created;
    } catch (_) {
      _insertOrReplaceOrder(order);
      currentOrder.value = order;
      errorMessage.value = 'Unable to sync order right now. Saved locally.';
      return order;
    } finally {
      isLoading.value = false;
    }
  }

  void addOrder(Order order) {
    _insertOrReplaceOrder(order);
    currentOrder.value = order;
  }

  Future<void> updateOrderStatus(String orderId, String newStatus) async {
    final index = orders.indexWhere((order) => order.id == orderId);
    if (index != -1) {
      final existingOrder = orders[index];
      orders[index] = Order(
        id: existingOrder.id,
        userId: existingOrder.userId,
        franchiseId: existingOrder.franchiseId,
        items: existingOrder.items,
        subtotal: existingOrder.subtotal,
        tax: existingOrder.tax,
        deliveryFee: existingOrder.deliveryFee,
        discount: existingOrder.discount,
        total: existingOrder.total,
        status: newStatus,
        deliveryAddress: existingOrder.deliveryAddress,
        deliveryPartnerName: existingOrder.deliveryPartnerName,
        deliveryPartnerPhone: existingOrder.deliveryPartnerPhone,
        deliveryPartnerLatitude: existingOrder.deliveryPartnerLatitude,
        deliveryPartnerLongitude: existingOrder.deliveryPartnerLongitude,
        deliveryPartnerRating: existingOrder.deliveryPartnerRating,
        paymentMethod: existingOrder.paymentMethod,
        promoCode: existingOrder.promoCode,
        loyaltyPointsEarned: existingOrder.loyaltyPointsEarned,
        paymentStatus: existingOrder.paymentStatus,
        paymentTransactionId: existingOrder.paymentTransactionId,
        createdAt: existingOrder.createdAt,
        estimatedDeliveryTime: existingOrder.estimatedDeliveryTime,
        deliveredAt: existingOrder.deliveredAt,
      );
    }

    try {
      await _firestoreService.updateOrderStatus(
        orderId: orderId,
        status: newStatus,
      );
    } catch (_) {
      errorMessage.value = 'Status updated locally. Sync pending.';
    }
  }

  void ensureDeliveryPartnerInfo(String orderId) {
    final index = orders.indexWhere((order) => order.id == orderId);
    if (index == -1) {
      return;
    }

    final existingOrder = orders[index];
    if (existingOrder.deliveryPartnerName.isNotEmpty) {
      return;
    }

    orders[index] = Order(
      id: existingOrder.id,
      userId: existingOrder.userId,
      franchiseId: existingOrder.franchiseId,
      items: existingOrder.items,
      subtotal: existingOrder.subtotal,
      tax: existingOrder.tax,
      deliveryFee: existingOrder.deliveryFee,
      discount: existingOrder.discount,
      total: existingOrder.total,
      status: existingOrder.status,
      deliveryAddress: existingOrder.deliveryAddress,
      deliveryPartnerName: 'Aarav Singh',
      deliveryPartnerPhone: '+91-9876543210',
      deliveryPartnerLatitude: existingOrder.deliveryPartnerLatitude == 0
          ? 28.6139
          : existingOrder.deliveryPartnerLatitude,
      deliveryPartnerLongitude: existingOrder.deliveryPartnerLongitude == 0
          ? 77.2090
          : existingOrder.deliveryPartnerLongitude,
      deliveryPartnerRating: 4.8,
      paymentMethod: existingOrder.paymentMethod,
      promoCode: existingOrder.promoCode,
      loyaltyPointsEarned: existingOrder.loyaltyPointsEarned,
      paymentStatus: existingOrder.paymentStatus,
      paymentTransactionId: existingOrder.paymentTransactionId,
      createdAt: existingOrder.createdAt,
      estimatedDeliveryTime: existingOrder.estimatedDeliveryTime,
      deliveredAt: existingOrder.deliveredAt,
    );
    currentOrder.value = orders[index];
  }

  Future<void> loadOrderHistory(String userId) async {
    isLoading.value = true;
    errorMessage.value = null;

    try {
      orders.value = await _firestoreService.getOrderHistory(userId: userId);
    } catch (_) {
      errorMessage.value = 'Unable to fetch orders. Showing local data.';
    } finally {
      isLoading.value = false;
    }
  }

  void trackOrderRealtime(String orderId) {
    _orderSubscription?.cancel();
    _orderSubscription = _firestoreService.watchOrderStatus(orderId).listen((
      order,
    ) {
      if (order == null) {
        return;
      }
      _insertOrReplaceOrder(order);
      currentOrder.value = order;
    });
  }

  void stopRealtimeTracking() {
    _orderSubscription?.cancel();
    _orderSubscription = null;
  }

  List<Order> getActiveOrders() {
    return orders
        .where(
          (order) => order.status != 'delivered' && order.status != 'cancelled',
        )
        .toList();
  }

  List<Order> getCompletedOrders() {
    return orders
        .where(
          (order) => order.status == 'delivered' || order.status == 'cancelled',
        )
        .toList();
  }

  void _insertOrReplaceOrder(Order order) {
    final index = orders.indexWhere((entry) => entry.id == order.id);
    if (index == -1) {
      orders.add(order);
    } else {
      orders[index] = order;
    }
  }

  @override
  void onClose() {
    _orderSubscription?.cancel();
    super.onClose();
  }
}

class AuthController extends GetxController {
  AuthController({AuthService? authService, FirestoreService? firestoreService})
    : _authService = authService ?? AuthService(),
      _firestoreService = firestoreService ?? FirestoreService();

  final AuthService _authService;
  final FirestoreService _firestoreService;

  final RxBool isLoading = false.obs;
  final RxBool isAuthenticated = false.obs;
  final RxnString currentUserId = RxnString();
  final RxnString currentUserEmail = RxnString();
  final RxnString errorMessage = RxnString();

  StreamSubscription<firebase_auth.User?>? _authSubscription;

  @override
  void onInit() {
    super.onInit();
    _syncAuthState(_authService.currentUser);
    _authSubscription = _authService.authStateChanges().listen(_syncAuthState);
  }

  Future<void> signUp({
    required String name,
    required String email,
    required String password,
    String phone = '',
  }) async {
    isLoading.value = true;
    errorMessage.value = null;

    try {
      final credential = await _authService.signUpWithEmailPassword(
        email: email,
        password: password,
      );

      final authUser = credential.user;
      if (authUser != null) {
        final profile = User(
          id: authUser.uid,
          name: name,
          email: email,
          phone: phone,
          profileImage: '',
          addresses: const [],
          defaultAddress: '',
          createdAt: DateTime.now(),
        );
        await _firestoreService.saveUserProfile(profile);
        await _authService.sendEmailVerification();
      }
    } catch (error) {
      errorMessage.value = error.toString();
      rethrow;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> login({required String email, required String password}) async {
    isLoading.value = true;
    errorMessage.value = null;

    try {
      await _authService.loginWithEmailPassword(
        email: email,
        password: password,
      );
    } catch (error) {
      errorMessage.value = error.toString();
      rethrow;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loginWithGoogle() async {
    isLoading.value = true;
    errorMessage.value = null;

    try {
      final credential = await _authService.signInWithGoogle();
      final authUser = credential.user;
      if (authUser != null) {
        final existingUser = await _firestoreService.getUserProfile(
          authUser.uid,
        );
        if (existingUser == null) {
          final profile = User(
            id: authUser.uid,
            name: authUser.displayName ?? 'Ohho User',
            email: authUser.email ?? '',
            phone: authUser.phoneNumber ?? '',
            profileImage: authUser.photoURL ?? '',
            addresses: const [],
            defaultAddress: '',
            createdAt: DateTime.now(),
          );
          await _firestoreService.saveUserProfile(profile);
        }
      }
    } catch (error) {
      errorMessage.value = error.toString();
      rethrow;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout() async {
    isLoading.value = true;
    errorMessage.value = null;

    try {
      await _authService.logout();
    } catch (error) {
      errorMessage.value = error.toString();
      rethrow;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> sendPasswordReset(String email) async {
    try {
      await _authService.sendPasswordResetEmail(email);
    } catch (error) {
      errorMessage.value = error.toString();
      rethrow;
    }
  }

  Future<void> sendEmailVerification() async {
    try {
      await _authService.sendEmailVerification();
    } catch (error) {
      errorMessage.value = error.toString();
      rethrow;
    }
  }

  void _syncAuthState(firebase_auth.User? authUser) {
    if (authUser == null) {
      isAuthenticated.value = false;
      currentUserId.value = null;
      currentUserEmail.value = null;
      if (Get.isRegistered<CartController>()) {
        Get.find<CartController>().syncedUserId.value = null;
      }
      return;
    }

    isAuthenticated.value = true;
    currentUserId.value = authUser.uid;
    currentUserEmail.value = authUser.email;
    if (Get.isRegistered<CartController>()) {
      unawaited(Get.find<CartController>().bindUserCart(authUser.uid));
    }
  }

  @override
  void onClose() {
    _authSubscription?.cancel();
    super.onClose();
  }
}

class UserController extends GetxController {
  UserController({
    FirestoreService? firestoreService,
    StorageService? storageService,
  }) : _firestoreService = firestoreService ?? FirestoreService(),
       _storageService = storageService ?? StorageService();

  final FirestoreService _firestoreService;
  final StorageService _storageService;

  final Rxn<User> profile = Rxn<User>();
  final RxBool isLoading = false.obs;
  final RxnString errorMessage = RxnString();

  double get walletBalance => profile.value?.wallet ?? 0;
  List<String> get paymentMethods => profile.value?.paymentMethods ?? const [];
  String get loyaltyTier => profile.value?.loyaltyTier ?? 'bronze';

  Future<void> loadProfile(String userId) async {
    isLoading.value = true;
    errorMessage.value = null;

    try {
      profile.value = await _firestoreService.getUserProfile(userId);
    } catch (_) {
      errorMessage.value = 'Unable to load profile right now.';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updateProfile(User user) async {
    isLoading.value = true;
    errorMessage.value = null;

    try {
      await _firestoreService.saveUserProfile(user);
      profile.value = user;
    } catch (_) {
      errorMessage.value = 'Failed to update profile.';
      rethrow;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> uploadAvatar({
    required String userId,
    required Uint8List imageBytes,
    String extension = 'jpg',
  }) async {
    final current = profile.value;
    if (current == null) {
      return;
    }

    try {
      final avatarUrl = await _storageService.uploadUserAvatar(
        userId: userId,
        bytes: imageBytes,
        extension: extension,
      );

      final updated = User(
        id: current.id,
        name: current.name,
        email: current.email,
        phone: current.phone,
        profileImage: avatarUrl,
        addresses: current.addresses,
        defaultAddress: current.defaultAddress,
        loyaltyPoints: current.loyaltyPoints,
        wallet: current.wallet,
        paymentMethods: current.paymentMethods,
        loyaltyTier: current.loyaltyTier,
        isAdmin: current.isAdmin,
        createdAt: current.createdAt,
      );

      await updateProfile(updated);
    } catch (_) {
      errorMessage.value = 'Unable to upload profile image.';
      rethrow;
    }
  }

  Future<void> addAddress(String address) async {
    final current = profile.value;
    if (current == null || address.trim().isEmpty) {
      return;
    }

    final addresses = [...current.addresses];
    addresses.add(address.trim());

    final updated = User(
      id: current.id,
      name: current.name,
      email: current.email,
      phone: current.phone,
      profileImage: current.profileImage,
      addresses: addresses,
      defaultAddress: current.defaultAddress.isEmpty
          ? address.trim()
          : current.defaultAddress,
      loyaltyPoints: current.loyaltyPoints,
      wallet: current.wallet,
      paymentMethods: current.paymentMethods,
      loyaltyTier: current.loyaltyTier,
      isAdmin: current.isAdmin,
      createdAt: current.createdAt,
    );

    await updateProfile(updated);
  }

  Future<void> setDefaultAddress(String address) async {
    final current = profile.value;
    if (current == null) {
      return;
    }

    final updated = User(
      id: current.id,
      name: current.name,
      email: current.email,
      phone: current.phone,
      profileImage: current.profileImage,
      addresses: current.addresses,
      defaultAddress: address,
      loyaltyPoints: current.loyaltyPoints,
      wallet: current.wallet,
      paymentMethods: current.paymentMethods,
      loyaltyTier: current.loyaltyTier,
      isAdmin: current.isAdmin,
      createdAt: current.createdAt,
    );

    await updateProfile(updated);
  }

  Future<void> updateLoyaltyPoints(int pointsToAdd) async {
    final current = profile.value;
    if (current == null) {
      return;
    }

    final updated = User(
      id: current.id,
      name: current.name,
      email: current.email,
      phone: current.phone,
      profileImage: current.profileImage,
      addresses: current.addresses,
      defaultAddress: current.defaultAddress,
      loyaltyPoints: (current.loyaltyPoints + pointsToAdd).clamp(0, 1000000),
      wallet: current.wallet,
      paymentMethods: current.paymentMethods,
      loyaltyTier: _resolveLoyaltyTier(
        (current.loyaltyPoints + pointsToAdd).clamp(0, 1000000),
      ),
      isAdmin: current.isAdmin,
      createdAt: current.createdAt,
    );

    await updateProfile(updated);
  }

  Future<void> removeAddress(String address) async {
    final current = profile.value;
    if (current == null) {
      return;
    }

    final addresses = [...current.addresses]..remove(address);
    final defaultAddress = current.defaultAddress == address
        ? (addresses.isNotEmpty ? addresses.first : '')
        : current.defaultAddress;

    final updated = User(
      id: current.id,
      name: current.name,
      email: current.email,
      phone: current.phone,
      profileImage: current.profileImage,
      addresses: addresses,
      defaultAddress: defaultAddress,
      loyaltyPoints: current.loyaltyPoints,
      wallet: current.wallet,
      paymentMethods: current.paymentMethods,
      loyaltyTier: current.loyaltyTier,
      isAdmin: current.isAdmin,
      createdAt: current.createdAt,
    );

    await updateProfile(updated);
  }

  Future<void> addPaymentMethod(String method) async {
    final current = profile.value;
    if (current == null || method.trim().isEmpty) {
      return;
    }

    final sanitized = method.trim();
    final methods = [...current.paymentMethods];
    if (!methods.contains(sanitized)) {
      methods.add(sanitized);
    }

    final updated = User(
      id: current.id,
      name: current.name,
      email: current.email,
      phone: current.phone,
      profileImage: current.profileImage,
      addresses: current.addresses,
      defaultAddress: current.defaultAddress,
      loyaltyPoints: current.loyaltyPoints,
      wallet: current.wallet,
      paymentMethods: methods,
      loyaltyTier: current.loyaltyTier,
      isAdmin: current.isAdmin,
      createdAt: current.createdAt,
    );

    await updateProfile(updated);
  }

  Future<void> removePaymentMethod(String method) async {
    final current = profile.value;
    if (current == null) {
      return;
    }

    final methods = [...current.paymentMethods]..remove(method);
    final updated = User(
      id: current.id,
      name: current.name,
      email: current.email,
      phone: current.phone,
      profileImage: current.profileImage,
      addresses: current.addresses,
      defaultAddress: current.defaultAddress,
      loyaltyPoints: current.loyaltyPoints,
      wallet: current.wallet,
      paymentMethods: methods,
      loyaltyTier: current.loyaltyTier,
      isAdmin: current.isAdmin,
      createdAt: current.createdAt,
    );

    await updateProfile(updated);
  }

  Future<void> creditWallet(double amount) async {
    final current = profile.value;
    if (current == null || amount <= 0) {
      return;
    }

    final updated = User(
      id: current.id,
      name: current.name,
      email: current.email,
      phone: current.phone,
      profileImage: current.profileImage,
      addresses: current.addresses,
      defaultAddress: current.defaultAddress,
      loyaltyPoints: current.loyaltyPoints,
      wallet: current.wallet + amount,
      paymentMethods: current.paymentMethods,
      loyaltyTier: current.loyaltyTier,
      isAdmin: current.isAdmin,
      createdAt: current.createdAt,
    );

    await updateProfile(updated);
  }

  Future<void> debitWallet(double amount) async {
    final current = profile.value;
    if (current == null || amount <= 0) {
      return;
    }

    final updated = User(
      id: current.id,
      name: current.name,
      email: current.email,
      phone: current.phone,
      profileImage: current.profileImage,
      addresses: current.addresses,
      defaultAddress: current.defaultAddress,
      loyaltyPoints: current.loyaltyPoints,
      wallet: (current.wallet - amount).clamp(0, double.infinity),
      paymentMethods: current.paymentMethods,
      loyaltyTier: current.loyaltyTier,
      isAdmin: current.isAdmin,
      createdAt: current.createdAt,
    );

    await updateProfile(updated);
  }

  Future<void> redeemPoints({
    required int points,
    required double walletCredit,
  }) async {
    final current = profile.value;
    if (current == null || points <= 0 || walletCredit <= 0) {
      return;
    }

    if (current.loyaltyPoints < points) {
      throw Exception('Not enough loyalty points.');
    }

    final remainingPoints = current.loyaltyPoints - points;
    final updated = User(
      id: current.id,
      name: current.name,
      email: current.email,
      phone: current.phone,
      profileImage: current.profileImage,
      addresses: current.addresses,
      defaultAddress: current.defaultAddress,
      loyaltyPoints: remainingPoints,
      wallet: current.wallet + walletCredit,
      paymentMethods: current.paymentMethods,
      loyaltyTier: _resolveLoyaltyTier(remainingPoints),
      isAdmin: current.isAdmin,
      createdAt: current.createdAt,
    );

    await updateProfile(updated);
  }

  String _resolveLoyaltyTier(int points) {
    if (points >= 5000) {
      return 'platinum';
    }
    if (points >= 2500) {
      return 'gold';
    }
    if (points >= 1000) {
      return 'silver';
    }
    return 'bronze';
  }
}
