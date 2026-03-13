class AppConstants {
  static const String baseUrl =
      'http://10.253.167.91:8080'; // Physical device - machine LAN IP
  // Use 'http://10.0.2.2:8080' for Android emulator
  // Use 'http://localhost:8080' for iOS simulator

  // Auth endpoints
  static const String register = '/api/auth/register';
  static const String login = '/api/auth/login';
  static const String fcmToken = '/api/auth/fcm-token';

  // Restaurant endpoints
  static const String restaurants = '/api/restaurants';
  static const String categories = '/api/categories';

  // Cart endpoints
  static const String cart = '/api/cart';
  static const String cartItems = '/api/cart/items';

  // Order endpoints
  static const String orders = '/api/orders';

  // Payment endpoints
  static const String createRazorpayOrder = '/api/payments/razorpay/create';
  static const String verifyPayment = '/api/payments/razorpay/verify';

  // User endpoints
  static const String userProfile = '/api/users/me';
  static const String addresses = '/api/addresses';

  // GST Rate
  static const double gstRate = 0.05;
}
