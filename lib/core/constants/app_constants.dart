class AppSpacing {
  // Base spacing unit
  static const double unit = 8.0;

  // Spacing values
  static const double xs = 4.0; // 0.5x
  static const double sm = 8.0; // 1x
  static const double md = 16.0; // 2x
  static const double lg = 24.0; // 3x
  static const double xl = 32.0; // 4x
  static const double xxl = 48.0; // 6x
  static const double xxxl = 64.0; // 8x

  // Border radius values
  static const double radiusSmall = 8.0;
  static const double radiusMedium = 12.0;
  static const double radiusLarge = 16.0;
  static const double radiusXL = 20.0;
  static const double radiusRound = 24.0;

  // Icon sizes
  static const double iconSmall = 16.0;
  static const double iconMedium = 24.0;
  static const double iconLarge = 32.0;
  static const double iconXL = 48.0;

  // Button sizes
  static const double buttonHeight = 48.0;
  static const double buttonHeightSmall = 40.0;
  static const double buttonHeightLarge = 56.0;

  // Image heights
  static const double imageSmall = 80.0;
  static const double imageMedium = 120.0;
  static const double imageLarge = 200.0;
  static const double imageXL = 300.0;

  // Card heights
  static const double cardHeightSmall = 100.0;
  static const double cardHeightMedium = 160.0;
  static const double cardHeightLarge = 240.0;

  // Shadows
  static const double shadowSmall = 4.0;
  static const double shadowMedium = 8.0;
  static const double shadowLarge = 16.0;
  static const double shadowXL = 24.0;
}

class AppDurations {
  static const Duration instant = Duration(milliseconds: 100);
  static const Duration fast = Duration(milliseconds: 200);
  static const Duration normal = Duration(milliseconds: 300);
  static const Duration slow = Duration(milliseconds: 500);
  static const Duration verySlow = Duration(milliseconds: 800);
  static const Duration slowest = Duration(milliseconds: 1200);
}

class AppStrings {
  // App Branding
  static const String appName = 'Ohho';
  static const String appTagline = 'Premium Food Delivery';

  // Onboarding
  static const String onboardingTitle1 = 'Welcome to Ohho';
  static const String onboardingDesc1 =
      'Experience premium food delivery with futuristic technology';
  static const String onboardingTitle2 = 'Fast Delivery';
  static const String onboardingDesc2 =
      'Get your favorite food in minutes with real-time tracking';
  static const String onboardingTitle3 = 'Exclusive Deals';
  static const String onboardingDesc3 =
      'Enjoy loyalty rewards and special discounts';

  // Authentication
  static const String login = 'Login';
  static const String signup = 'Sign Up';
  static const String email = 'Email';
  static const String password = 'Password';
  static const String forgotPassword = 'Forgot Password?';
  static const String dontHaveAccount = 'Don\'t have an account?';
  static const String alreadyHaveAccount = 'Already have an account?';

  // Navigation
  static const String home = 'Home';
  static const String search = 'Search';
  static const String cart = 'Cart';
  static const String orders = 'Orders';
  static const String profile = 'Profile';

  // Home
  static const String selectFranchise = 'Select Your Franchise';
  static const String nearYou = 'Near You';
  static const String featured = 'Featured';
  static const String categories = 'Categories';
  static const String viewAll = 'View All';
  static const String specialOffers = 'Special Offers';

  // Menu
  static const String burger = 'Burger';
  static const String pizza = 'Pizza';
  static const String dessert = 'Dessert';
  static const String beverage = 'Beverage';
  static const String addToCart = 'Add to Cart';
  static const String inStock = 'In Stock';
  static const String outOfStock = 'Out of Stock';

  // Cart
  static const String yourCart = 'Your Cart';
  static const String emptyCart = 'Your cart is empty';
  static const String subtotal = 'Subtotal';
  static const String tax = 'Tax';
  static const String deliveryFee = 'Delivery Fee';
  static const String total = 'Total';
  static const String checkout = 'Checkout';
  static const String continueShopping = 'Continue Shopping';

  // Payment
  static const String selectPayment = 'Select Payment Method';
  static const String upi = 'UPI';
  static const String creditCard = 'Credit Card';
  static const String debitCard = 'Debit Card';
  static const String wallet = 'Wallet';
  static const String promoCode = 'Promo Code';
  static const String loyaltyPoints = 'Loyalty Points';

  // Orders
  static const String orderHistory = 'Order History';
  static const String activeOrders = 'Active Orders';
  static const String completedOrders = 'Completed Orders';
  static const String orderNo = 'Order No.';
  static const String preparing = 'Preparing';
  static const String pickedUp = 'Picked Up';
  static const String outForDelivery = 'Out for Delivery';
  static const String delivered = 'Delivered';
  static const String cancelled = 'Cancelled';

  // Profile
  static const String myProfile = 'My Profile';
  static const String myAddresses = 'My Addresses';
  static const String settings = 'Settings';
  static const String helpSupport = 'Help & Support';
  static const String aboutApp = 'About App';
  static const String logout = 'Logout';
  static const String editProfile = 'Edit Profile';

  // Admin
  static const String adminDashboard = 'Admin Dashboard';
  static const String toggleShop = 'Toggle Shop Status';
  static const String inventory = 'Inventory';
  static const String dailySales = 'Daily Sales';
  static const String incomingOrders = 'Incoming Orders';
  static const String analytics = 'Analytics';

  // Common
  static const String loading = 'Loading...';
  static const String success = 'Success';
  static const String error = 'Error';
  static const String tryAgain = 'Try Again';
  static const String cancel = 'Cancel';
  static const String confirm = 'Confirm';
  static const String save = 'Save';
  static const String delete = 'Delete';
  static const String edit = 'Edit';
  static const String done = 'Done';
  static const String next = 'Next';
  static const String previous = 'Previous';
  static const String skip = 'Skip';
}

class AppConfigs {
  // Replace these with your own values in secure runtime config for production.
  static const String razorpayTestKey = String.fromEnvironment(
    'RAZORPAY_KEY_ID',
    defaultValue: '',
  );
  static const String upiReceiverId = String.fromEnvironment(
    'UPI_RECEIVER_ID',
    defaultValue: 'merchant@upi',
  );
  static const String upiReceiverName = String.fromEnvironment(
    'UPI_RECEIVER_NAME',
    defaultValue: 'Ohho Foods',
  );
}
