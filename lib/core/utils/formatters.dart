import 'package:intl/intl.dart';

class AppFormatters {
  AppFormatters._();

  static String formatCurrency(double amount, String currencyCode) {
    final formatter = NumberFormat.currency(
      symbol: _getCurrencySymbol(currencyCode),
      decimalDigits: 2,
    );
    return formatter.format(amount);
  }

  static String formatCompactCurrency(double amount, String currencyCode) {
    final symbol = _getCurrencySymbol(currencyCode);
    if (amount >= 1000000) {
      return '$symbol${(amount / 1000000).toStringAsFixed(1)}M';
    } else if (amount >= 1000) {
      return '$symbol${(amount / 1000).toStringAsFixed(1)}K';
    }
    return formatCurrency(amount, currencyCode);
  }

  static String formatAmount(double amount) {
    final formatter = NumberFormat('#,##0.00');
    return formatter.format(amount);
  }

  static String formatExchangeRate(
    double rate,
    String fromCurrency,
    String toCurrency,
  ) {
    return '1 $fromCurrency = ${NumberFormat('#,##0.0000').format(rate)} $toCurrency';
  }

  static String formatDate(DateTime date) {
    return DateFormat('MMM dd, yyyy').format(date);
  }

  static String formatDateTime(DateTime date) {
    return DateFormat('MMM dd, yyyy • hh:mm a').format(date);
  }

  static String formatTime(DateTime date) {
    return DateFormat('hh:mm a').format(date);
  }

  static String formatRelativeDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inSeconds < 60) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return DateFormat('MMM dd').format(date);
  }

  static String maskCardNumber(String cardNumber) {
    if (cardNumber.length < 4) return cardNumber;
    return '•••• •••• •••• ${cardNumber.substring(cardNumber.length - 4)}';
  }

  static String maskPhoneNumber(String phone) {
    if (phone.length < 6) return phone;
    return '${phone.substring(0, 4)}****${phone.substring(phone.length - 2)}';
  }

  static String formatTransactionId(String id) {
    return '#${id.substring(0, 8).toUpperCase()}';
  }

  static String formatPercentage(double value) {
    return '${value >= 0 ? '+' : ''}${value.toStringAsFixed(2)}%';
  }

  static String _getCurrencySymbol(String code) {
    const symbols = {
      'USD': '\$',
      'EUR': '€',
      'GBP': '£',
      'NGN': '₦',
      'KES': 'KSh',
      'GHS': '₵',
      'ZAR': 'R',
      'UGX': 'USh',
      'TZS': 'TSh',
      'XOF': 'CFA',
      'CAD': 'C\$',
      'AUD': 'A\$',
      'INR': '₹',
      'PHP': '₱',
      'MXN': 'MX\$',
    };
    return symbols[code] ?? code;
  }
}

class AppValidators {
  AppValidators._();

  static String? requiredField(String? value, [String? fieldName]) {
    if (value == null || value.trim().isEmpty) {
      return '${fieldName ?? 'This field'} is required';
    }
    return null;
  }

  static String? email(String? value) {
    if (value == null || value.isEmpty) return 'Email is required';
    final regex = RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
    if (!regex.hasMatch(value)) return 'Enter a valid email address';
    return null;
  }

  static String? phone(String? value) {
    if (value == null || value.isEmpty) return 'Phone number is required';
    final cleaned = value.replaceAll(RegExp(r'[\s\-\(\)\+]'), '');
    if (cleaned.length < 8 || cleaned.length > 15)
      return 'Enter a valid phone number';
    return null;
  }

  static String? pin(String? value, {int length = 6}) {
    if (value == null || value.isEmpty) return 'PIN is required';
    if (value.length != length) return 'PIN must be $length digits';
    if (!RegExp(r'^\d+$').hasMatch(value))
      return 'PIN must contain only digits';
    return null;
  }

  static String? amount(String? value, {double? min, double? max}) {
    if (value == null || value.isEmpty) return 'Amount is required';
    final parsed = double.tryParse(value.replaceAll(',', ''));
    if (parsed == null) return 'Enter a valid amount';
    if (min != null && parsed < min)
      return 'Minimum amount is ${min.toStringAsFixed(2)}';
    if (max != null && parsed > max)
      return 'Maximum amount is ${max.toStringAsFixed(2)}';
    return null;
  }

  static String? cardNumber(String? value) {
    if (value == null || value.isEmpty) return 'Card number is required';
    final cleaned = value.replaceAll(' ', '');
    if (cleaned.length != 16) return 'Card number must be 16 digits';
    if (!RegExp(r'^\d+$').hasMatch(cleaned))
      return 'Card number must contain only digits';
    return null;
  }

  static String? cvv(String? value) {
    if (value == null || value.isEmpty) return 'CVV is required';
    if (!RegExp(r'^\d{3,4}$').hasMatch(value)) return 'Enter a valid CVV';
    return null;
  }

  static String? expiryDate(String? value) {
    if (value == null || value.isEmpty) return 'Expiry date is required';
    final regex = RegExp(r'^(0[1-9]|1[0-2])\/([0-9]{2})$');
    if (!regex.hasMatch(value)) return 'Enter date as MM/YY';
    return null;
  }

  static String? fullName(String? value) {
    if (value == null || value.trim().isEmpty) return 'Full name is required';
    if (value.trim().split(' ').length < 2) return 'Enter first and last name';
    if (value.trim().length < 3) return 'Name is too short';
    return null;
  }
}
