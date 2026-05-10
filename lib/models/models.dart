class User {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String profileImage;
  final List<String> addresses;
  final String defaultAddress;
  final int loyaltyPoints;
  final double wallet;
  final List<String> paymentMethods;
  final String loyaltyTier;
  final bool isAdmin;
  final DateTime createdAt;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.profileImage,
    required this.addresses,
    required this.defaultAddress,
    this.loyaltyPoints = 0,
    this.wallet = 0,
    this.paymentMethods = const [],
    this.loyaltyTier = 'bronze',
    this.isAdmin = false,
    required this.createdAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      profileImage: json['profileImage'] ?? '',
      addresses: List<String>.from(json['addresses'] ?? []),
      defaultAddress: json['defaultAddress'] ?? '',
      loyaltyPoints: json['loyaltyPoints'] ?? 0,
      wallet: (json['wallet'] ?? 0).toDouble(),
      paymentMethods: List<String>.from(json['paymentMethods'] ?? const []),
      loyaltyTier: json['loyaltyTier'] ?? 'bronze',
      isAdmin: json['isAdmin'] ?? false,
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toString()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'profileImage': profileImage,
      'addresses': addresses,
      'defaultAddress': defaultAddress,
      'loyaltyPoints': loyaltyPoints,
      'wallet': wallet,
      'paymentMethods': paymentMethods,
      'loyaltyTier': loyaltyTier,
      'isAdmin': isAdmin,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}

class FoodItem {
  final String id;
  final String name;
  final String description;
  final double price;
  final String category;
  final String imageUrl;
  final double rating;
  final int reviews;
  final bool inStock;
  final int preparationTime; // in minutes
  final List<String> tags;
  final List<String> ingredients;
  final int calories;
  final String franchiseId;

  FoodItem({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.category,
    required this.imageUrl,
    this.rating = 4.5,
    this.reviews = 0,
    this.inStock = true,
    this.preparationTime = 20,
    this.tags = const [],
    this.ingredients = const [],
    this.calories = 0,
    required this.franchiseId,
  });

  factory FoodItem.fromJson(Map<String, dynamic> json) {
    return FoodItem(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      price: (json['price'] ?? 0).toDouble(),
      category: json['category'] ?? '',
      imageUrl: json['imageUrl'] ?? '',
      rating: (json['rating'] ?? 4.5).toDouble(),
      reviews: json['reviews'] ?? 0,
      inStock: json['inStock'] ?? true,
      preparationTime: json['preparationTime'] ?? 20,
      tags: List<String>.from(json['tags'] ?? []),
      ingredients: List<String>.from(json['ingredients'] ?? []),
      calories: json['calories'] ?? 0,
      franchiseId: json['franchiseId'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'category': category,
      'imageUrl': imageUrl,
      'rating': rating,
      'reviews': reviews,
      'inStock': inStock,
      'preparationTime': preparationTime,
      'tags': tags,
      'ingredients': ingredients,
      'calories': calories,
      'franchiseId': franchiseId,
    };
  }
}

class CartItem {
  final FoodItem food;
  final int quantity;
  final List<String> selectedToppings;
  final String specialInstructions;

  CartItem({
    required this.food,
    required this.quantity,
    this.selectedToppings = const [],
    this.specialInstructions = '',
  });

  double get subtotal => food.price * quantity;

  double getToppingsCost() {
    return selectedToppings.length * 2.0; // Dummy pricing
  }

  double get totalPrice => subtotal + getToppingsCost();
}

class Franchise {
  final String id;
  final String name;
  final String address;
  final double latitude;
  final double longitude;
  final String phone;
  final bool isOpen;
  final String imageUrl;
  final double rating;
  final int reviews;
  final List<String> cuisines;
  final int minDeliveryTime;
  final int maxDeliveryTime;
  final double deliveryFee;
  final int prepareTimeMultiplier;

  Franchise({
    required this.id,
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.phone,
    required this.isOpen,
    required this.imageUrl,
    this.rating = 4.5,
    this.reviews = 0,
    this.cuisines = const [],
    this.minDeliveryTime = 20,
    this.maxDeliveryTime = 45,
    this.deliveryFee = 50.0,
    this.prepareTimeMultiplier = 1,
  });

  factory Franchise.fromJson(Map<String, dynamic> json) {
    return Franchise(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      address: json['address'] ?? '',
      latitude: (json['latitude'] ?? 0.0).toDouble(),
      longitude: (json['longitude'] ?? 0.0).toDouble(),
      phone: json['phone'] ?? '',
      isOpen: json['isOpen'] ?? true,
      imageUrl: json['imageUrl'] ?? '',
      rating: (json['rating'] ?? 4.5).toDouble(),
      reviews: json['reviews'] ?? 0,
      cuisines: List<String>.from(json['cuisines'] ?? []),
      minDeliveryTime: json['minDeliveryTime'] ?? 20,
      maxDeliveryTime: json['maxDeliveryTime'] ?? 45,
      deliveryFee: (json['deliveryFee'] ?? 50.0).toDouble(),
      prepareTimeMultiplier: json['prepareTimeMultiplier'] ?? 1,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'phone': phone,
      'isOpen': isOpen,
      'imageUrl': imageUrl,
      'rating': rating,
      'reviews': reviews,
      'cuisines': cuisines,
      'minDeliveryTime': minDeliveryTime,
      'maxDeliveryTime': maxDeliveryTime,
      'deliveryFee': deliveryFee,
      'prepareTimeMultiplier': prepareTimeMultiplier,
    };
  }
}

class Order {
  final String id;
  final String userId;
  final String franchiseId;
  final List<CartItem> items;
  final double subtotal;
  final double tax;
  final double deliveryFee;
  final double discount;
  final double total;
  final String
  status; // preparing, pickedUp, outForDelivery, delivered, cancelled
  final String deliveryAddress;
  final String deliveryPartnerName;
  final String deliveryPartnerPhone;
  final double deliveryPartnerLatitude;
  final double deliveryPartnerLongitude;
  final double deliveryPartnerRating;
  final String paymentMethod;
  final String promoCode;
  final int loyaltyPointsEarned;
  final String paymentStatus;
  final String paymentTransactionId;
  final DateTime createdAt;
  final DateTime? estimatedDeliveryTime;
  final DateTime? deliveredAt;

  Order({
    required this.id,
    required this.userId,
    required this.franchiseId,
    required this.items,
    required this.subtotal,
    required this.tax,
    required this.deliveryFee,
    required this.discount,
    required this.total,
    required this.status,
    required this.deliveryAddress,
    this.deliveryPartnerName = '',
    this.deliveryPartnerPhone = '',
    this.deliveryPartnerLatitude = 0,
    this.deliveryPartnerLongitude = 0,
    this.deliveryPartnerRating = 0,
    required this.paymentMethod,
    this.promoCode = '',
    this.loyaltyPointsEarned = 0,
    this.paymentStatus = 'pending',
    this.paymentTransactionId = '',
    required this.createdAt,
    this.estimatedDeliveryTime,
    this.deliveredAt,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id'] ?? '',
      userId: json['userId'] ?? '',
      franchiseId: json['franchiseId'] ?? '',
      items:
          (json['items'] as List?)?.map((item) {
            // Parse CartItem from JSON
            return CartItem(
              food: FoodItem.fromJson(item['food']),
              quantity: item['quantity'] ?? 1,
              selectedToppings: List<String>.from(
                item['selectedToppings'] ?? [],
              ),
              specialInstructions: item['specialInstructions'] ?? '',
            );
          }).toList() ??
          [],
      subtotal: (json['subtotal'] ?? 0).toDouble(),
      tax: (json['tax'] ?? 0).toDouble(),
      deliveryFee: (json['deliveryFee'] ?? 0).toDouble(),
      discount: (json['discount'] ?? 0).toDouble(),
      total: (json['total'] ?? 0).toDouble(),
      status: json['status'] ?? 'preparing',
      deliveryAddress: json['deliveryAddress'] ?? '',
      deliveryPartnerName: json['deliveryPartnerName'] ?? '',
      deliveryPartnerPhone: json['deliveryPartnerPhone'] ?? '',
      deliveryPartnerLatitude: (json['deliveryPartnerLatitude'] ?? 0)
          .toDouble(),
      deliveryPartnerLongitude: (json['deliveryPartnerLongitude'] ?? 0)
          .toDouble(),
      deliveryPartnerRating: (json['deliveryPartnerRating'] ?? 0).toDouble(),
      paymentMethod: json['paymentMethod'] ?? '',
      promoCode: json['promoCode'] ?? '',
      loyaltyPointsEarned: json['loyaltyPointsEarned'] ?? 0,
      paymentStatus: json['paymentStatus'] ?? 'pending',
      paymentTransactionId: json['paymentTransactionId'] ?? '',
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toString()),
      estimatedDeliveryTime: json['estimatedDeliveryTime'] != null
          ? DateTime.parse(json['estimatedDeliveryTime'])
          : null,
      deliveredAt: json['deliveredAt'] != null
          ? DateTime.parse(json['deliveredAt'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'franchiseId': franchiseId,
      'items': items
          .map(
            (item) => {
              'food': item.food.toJson(),
              'quantity': item.quantity,
              'selectedToppings': item.selectedToppings,
              'specialInstructions': item.specialInstructions,
            },
          )
          .toList(),
      'subtotal': subtotal,
      'tax': tax,
      'deliveryFee': deliveryFee,
      'discount': discount,
      'total': total,
      'status': status,
      'deliveryAddress': deliveryAddress,
      'deliveryPartnerName': deliveryPartnerName,
      'deliveryPartnerPhone': deliveryPartnerPhone,
      'deliveryPartnerLatitude': deliveryPartnerLatitude,
      'deliveryPartnerLongitude': deliveryPartnerLongitude,
      'deliveryPartnerRating': deliveryPartnerRating,
      'paymentMethod': paymentMethod,
      'promoCode': promoCode,
      'loyaltyPointsEarned': loyaltyPointsEarned,
      'paymentStatus': paymentStatus,
      'paymentTransactionId': paymentTransactionId,
      'createdAt': createdAt.toIso8601String(),
      'estimatedDeliveryTime': estimatedDeliveryTime?.toIso8601String(),
      'deliveredAt': deliveredAt?.toIso8601String(),
    };
  }
}

class Review {
  final String id;
  final String userId;
  final String orderId;
  final int rating;
  final String comment;
  final String? imageUrl;
  final DateTime createdAt;

  Review({
    required this.id,
    required this.userId,
    required this.orderId,
    required this.rating,
    required this.comment,
    this.imageUrl,
    required this.createdAt,
  });

  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      id: json['id'] ?? '',
      userId: json['userId'] ?? '',
      orderId: json['orderId'] ?? '',
      rating: json['rating'] ?? 0,
      comment: json['comment'] ?? '',
      imageUrl: json['imageUrl'],
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toString()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'orderId': orderId,
      'rating': rating,
      'comment': comment,
      'imageUrl': imageUrl,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
