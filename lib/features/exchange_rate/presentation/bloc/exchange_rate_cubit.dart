import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// States
abstract class ExchangeRateState extends Equatable {
  const ExchangeRateState();
  @override
  List<Object?> get props => [];
}

class ExchangeRateInitial extends ExchangeRateState {
  const ExchangeRateInitial();
}

class ExchangeRateLoading extends ExchangeRateState {
  const ExchangeRateLoading();
}

class ExchangeRateLoaded extends ExchangeRateState {
  final List<ExchangeRateModel> rates;
  final List<ExchangeRateModel> filtered;
  final String baseCurrency;
  final DateTime updatedAt;
  final double calculatorAmount;
  final String calculatorToCode;

  const ExchangeRateLoaded({
    required this.rates,
    required this.filtered,
    required this.baseCurrency,
    required this.updatedAt,
    this.calculatorAmount = 100,
    this.calculatorToCode = 'NGN',
  });

  ExchangeRateLoaded copyWith({
    List<ExchangeRateModel>? rates,
    List<ExchangeRateModel>? filtered,
    String? baseCurrency,
    DateTime? updatedAt,
    double? calculatorAmount,
    String? calculatorToCode,
  }) {
    return ExchangeRateLoaded(
      rates: rates ?? this.rates,
      filtered: filtered ?? this.filtered,
      baseCurrency: baseCurrency ?? this.baseCurrency,
      updatedAt: updatedAt ?? this.updatedAt,
      calculatorAmount: calculatorAmount ?? this.calculatorAmount,
      calculatorToCode: calculatorToCode ?? this.calculatorToCode,
    );
  }

  @override
  List<Object?> get props => [
    rates,
    filtered,
    baseCurrency,
    updatedAt,
    calculatorAmount,
    calculatorToCode,
  ];
}

class ExchangeRateError extends ExchangeRateState {
  final String message;
  const ExchangeRateError({required this.message});
  @override
  List<Object?> get props => [message];
}

// Model
class ExchangeRateModel extends Equatable {
  final String countryName;
  final String countryFlag;
  final String currencyCode;
  final String currencySymbol;
  final double ratePerUSD;
  final double change24h; // percentage

  const ExchangeRateModel({
    required this.countryName,
    required this.countryFlag,
    required this.currencyCode,
    required this.currencySymbol,
    required this.ratePerUSD,
    required this.change24h,
  });

  bool get isPositive => change24h >= 0;

  @override
  List<Object?> get props => [currencyCode, ratePerUSD];
}

// Cubit
class ExchangeRateCubit extends Cubit<ExchangeRateState> {
  ExchangeRateCubit() : super(const ExchangeRateInitial());

  Future<void> load() async {
    emit(const ExchangeRateLoading());
    await Future.delayed(const Duration(milliseconds: 900));
    final rates = _mockRates();
    emit(
      ExchangeRateLoaded(
        rates: rates,
        filtered: rates,
        baseCurrency: 'USD',
        updatedAt: DateTime.now(),
      ),
    );
  }

  void search(String query) {
    if (state is! ExchangeRateLoaded) return;
    final current = state as ExchangeRateLoaded;
    final filtered = query.isEmpty
        ? current.rates
        : current.rates.where((r) {
            final q = query.toLowerCase();
            return r.countryName.toLowerCase().contains(q) ||
                r.currencyCode.toLowerCase().contains(q);
          }).toList();
    emit(current.copyWith(filtered: filtered));
  }

  void updateCalculator({double? amount, String? toCode}) {
    if (state is! ExchangeRateLoaded) return;
    final current = state as ExchangeRateLoaded;
    emit(current.copyWith(calculatorAmount: amount, calculatorToCode: toCode));
  }

  List<ExchangeRateModel> _mockRates() {
    return [
      const ExchangeRateModel(
        countryName: 'Nigeria',
        countryFlag: '🇳🇬',
        currencyCode: 'NGN',
        currencySymbol: '₦',
        ratePerUSD: 1620.50,
        change24h: 0.8,
      ),
      const ExchangeRateModel(
        countryName: 'Kenya',
        countryFlag: '🇰🇪',
        currencyCode: 'KES',
        currencySymbol: 'KES',
        ratePerUSD: 128.75,
        change24h: -0.3,
      ),
      const ExchangeRateModel(
        countryName: 'Ghana',
        countryFlag: '🇬🇭',
        currencyCode: 'GHS',
        currencySymbol: 'GH₵',
        ratePerUSD: 12.45,
        change24h: 1.2,
      ),
      const ExchangeRateModel(
        countryName: 'South Africa',
        countryFlag: '🇿🇦',
        currencyCode: 'ZAR',
        currencySymbol: 'R',
        ratePerUSD: 18.60,
        change24h: -0.5,
      ),
      const ExchangeRateModel(
        countryName: 'India',
        countryFlag: '🇮🇳',
        currencyCode: 'INR',
        currencySymbol: '₹',
        ratePerUSD: 83.25,
        change24h: 0.1,
      ),
      const ExchangeRateModel(
        countryName: 'Philippines',
        countryFlag: '🇵🇭',
        currencyCode: 'PHP',
        currencySymbol: '₱',
        ratePerUSD: 56.80,
        change24h: -0.2,
      ),
      const ExchangeRateModel(
        countryName: 'Mexico',
        countryFlag: '🇲🇽',
        currencyCode: 'MXN',
        currencySymbol: 'MX\$',
        ratePerUSD: 17.15,
        change24h: 0.4,
      ),
      const ExchangeRateModel(
        countryName: 'United Kingdom',
        countryFlag: '🇬🇧',
        currencyCode: 'GBP',
        currencySymbol: '£',
        ratePerUSD: 0.79,
        change24h: 0.2,
      ),
      const ExchangeRateModel(
        countryName: 'Germany',
        countryFlag: '🇩🇪',
        currencyCode: 'EUR',
        currencySymbol: '€',
        ratePerUSD: 0.92,
        change24h: -0.1,
      ),
      const ExchangeRateModel(
        countryName: 'Canada',
        countryFlag: '🇨🇦',
        currencyCode: 'CAD',
        currencySymbol: 'C\$',
        ratePerUSD: 1.35,
        change24h: 0.3,
      ),
      const ExchangeRateModel(
        countryName: 'Australia',
        countryFlag: '🇦🇺',
        currencyCode: 'AUD',
        currencySymbol: 'A\$',
        ratePerUSD: 1.52,
        change24h: -0.4,
      ),
      const ExchangeRateModel(
        countryName: 'Bangladesh',
        countryFlag: '🇧🇩',
        currencyCode: 'BDT',
        currencySymbol: '৳',
        ratePerUSD: 110.00,
        change24h: 0.6,
      ),
      const ExchangeRateModel(
        countryName: 'Pakistan',
        countryFlag: '🇵🇰',
        currencyCode: 'PKR',
        currencySymbol: '₨',
        ratePerUSD: 278.50,
        change24h: 1.5,
      ),
      const ExchangeRateModel(
        countryName: 'Uganda',
        countryFlag: '🇺🇬',
        currencyCode: 'UGX',
        currencySymbol: 'UGX',
        ratePerUSD: 3750.00,
        change24h: 0.2,
      ),
      const ExchangeRateModel(
        countryName: 'Tanzania',
        countryFlag: '🇹🇿',
        currencyCode: 'TZS',
        currencySymbol: 'TZS',
        ratePerUSD: 2520.00,
        change24h: -0.1,
      ),
      const ExchangeRateModel(
        countryName: 'Rwanda',
        countryFlag: '🇷🇼',
        currencyCode: 'RWF',
        currencySymbol: 'RWF',
        ratePerUSD: 1280.00,
        change24h: 0.3,
      ),
      const ExchangeRateModel(
        countryName: 'Ethiopia',
        countryFlag: '🇪🇹',
        currencyCode: 'ETB',
        currencySymbol: 'ETB',
        ratePerUSD: 56.50,
        change24h: -0.6,
      ),
    ];
  }
}
