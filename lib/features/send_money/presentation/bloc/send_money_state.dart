import 'package:equatable/equatable.dart';
import '../../domain/entities/country_entity.dart';
import '../../domain/entities/transfer_entity.dart';
import '../../../recipients/domain/entities/recipient_entity.dart';

abstract class SendMoneyState extends Equatable {
  const SendMoneyState();

  @override
  List<Object?> get props => [];
}

class SendMoneyInitial extends SendMoneyState {
  const SendMoneyInitial();
}

class SendMoneyInProgress extends SendMoneyState {
  final CountryEntity? selectedCountry;
  final double sendAmount;
  final String sendCurrency;
  final double receiveAmount;
  final double exchangeRate;
  final double fee;
  final String deliveryMethod;
  final String paymentMethod;
  final RecipientEntity? selectedRecipient;
  final bool isLoadingRate;
  final String? note;

  const SendMoneyInProgress({
    this.selectedCountry,
    this.sendAmount = 0,
    this.sendCurrency = 'USD',
    this.receiveAmount = 0,
    this.exchangeRate = 0,
    this.fee = 0,
    this.deliveryMethod = 'bank_transfer',
    this.paymentMethod = 'card',
    this.selectedRecipient,
    this.isLoadingRate = false,
    this.note,
  });

  SendMoneyInProgress copyWith({
    CountryEntity? selectedCountry,
    double? sendAmount,
    String? sendCurrency,
    double? receiveAmount,
    double? exchangeRate,
    double? fee,
    String? deliveryMethod,
    String? paymentMethod,
    RecipientEntity? selectedRecipient,
    bool? isLoadingRate,
    String? note,
  }) {
    return SendMoneyInProgress(
      selectedCountry: selectedCountry ?? this.selectedCountry,
      sendAmount: sendAmount ?? this.sendAmount,
      sendCurrency: sendCurrency ?? this.sendCurrency,
      receiveAmount: receiveAmount ?? this.receiveAmount,
      exchangeRate: exchangeRate ?? this.exchangeRate,
      fee: fee ?? this.fee,
      deliveryMethod: deliveryMethod ?? this.deliveryMethod,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      selectedRecipient: selectedRecipient ?? this.selectedRecipient,
      isLoadingRate: isLoadingRate ?? this.isLoadingRate,
      note: note ?? this.note,
    );
  }

  double get total => sendAmount + fee;

  @override
  List<Object?> get props => [
    selectedCountry,
    sendAmount,
    receiveAmount,
    exchangeRate,
    fee,
    deliveryMethod,
    paymentMethod,
    selectedRecipient,
    isLoadingRate,
    note,
  ];
}

class SendMoneyLoading extends SendMoneyState {
  const SendMoneyLoading();
}

class SendMoneySuccess extends SendMoneyState {
  final TransferEntity transfer;
  final String transactionId;
  const SendMoneySuccess({required this.transfer, required this.transactionId});

  @override
  List<Object?> get props => [transfer, transactionId];
}

class SendMoneyError extends SendMoneyState {
  final String message;
  const SendMoneyError({required this.message});

  @override
  List<Object?> get props => [message];
}
