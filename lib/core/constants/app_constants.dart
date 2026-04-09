class AppConstants {
  AppConstants._();

  static const String appName = 'RemitApp';
  static const String appTagline = 'Send Money Globally';
  static const String appVersion = '1.0.0';

  // API (placeholders)
  static const String baseUrl = 'https://api.remitapp.com/v1';
  static const int connectionTimeout = 30000;
  static const int receiveTimeout = 30000;

  // Storage Keys
  static const String keyIsLoggedIn = 'is_logged_in';
  static const String keyUserToken = 'user_token';
  static const String keyUserId = 'user_id';
  static const String keyUserData = 'user_data';
  static const String keyPinHash = 'pin_hash';
  static const String keyBiometricEnabled = 'biometric_enabled';
  static const String keyOnboardingDone = 'onboarding_done';
  static const String keyNotificationsEnabled = 'notifications_enabled';
  static const String keyThemeMode = 'theme_mode';
  static const String keySelectedCurrency = 'selected_currency';
  static const String keyCurrency = 'default_currency';

  // Supported currencies
  static const List<Map<String, String>> supportedCurrencies = [
    {'code': 'USD', 'name': 'US Dollar', 'symbol': '\$'},
    {'code': 'EUR', 'name': 'Euro', 'symbol': '€'},
    {'code': 'GBP', 'name': 'British Pound', 'symbol': '£'},
    {'code': 'NGN', 'name': 'Nigerian Naira', 'symbol': '₦'},
    {'code': 'KES', 'name': 'Kenyan Shilling', 'symbol': 'KSh'},
    {'code': 'GHS', 'name': 'Ghanaian Cedi', 'symbol': '₵'},
    {'code': 'ZAR', 'name': 'South African Rand', 'symbol': 'R'},
    {'code': 'UGX', 'name': 'Ugandan Shilling', 'symbol': 'USh'},
    {'code': 'TZS', 'name': 'Tanzanian Shilling', 'symbol': 'TSh'},
    {'code': 'XOF', 'name': 'West African CFA', 'symbol': 'CFA'},
    {'code': 'CAD', 'name': 'Canadian Dollar', 'symbol': 'C\$'},
    {'code': 'AUD', 'name': 'Australian Dollar', 'symbol': 'A\$'},
    {'code': 'INR', 'name': 'Indian Rupee', 'symbol': '₹'},
    {'code': 'PHP', 'name': 'Philippine Peso', 'symbol': '₱'},
    {'code': 'MXN', 'name': 'Mexican Peso', 'symbol': 'MX\$'},
  ];

  // Delivery Methods
  static const String deliveryBankTransfer = 'bank_transfer';
  static const String deliveryMobileMoney = 'mobile_money';
  static const String deliveryCash = 'cash_pickup';
  static const String deliveryWallet = 'wallet';

  // Payment Methods
  static const String paymentCard = 'card';
  static const String paymentBankAccount = 'bank_account';
  static const String paymentWallet = 'wallet_balance';

  // Transaction Status
  static const String statusPending = 'pending';
  static const String statusProcessing = 'processing';
  static const String statusCompleted = 'completed';
  static const String statusFailed = 'failed';
  static const String statusCancelled = 'cancelled';
  static const String statusRefunded = 'refunded';

  // KYC Status
  static const String kycPending = 'pending';
  static const String kycSubmitted = 'submitted';
  static const String kycVerified = 'verified';
  static const String kycRejected = 'rejected';

  // Transfer limits
  static const double minTransferAmount = 5.0;
  static const double maxTransferAmountBasic = 999.0;
  static const double maxTransferAmountVerified = 9999.0;

  // PIN
  static const int pinLength = 6;
  static const int maxPinAttempts = 5;

  // OTP
  static const int otpLength = 6;
  static const int otpResendSeconds = 60;

  // Pagination
  static const int pageSize = 20;

  // Animation durations
  static const int animShort = 200;
  static const int animMedium = 350;
  static const int animLong = 500;
}
