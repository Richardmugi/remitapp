import 'package:equatable/equatable.dart';
import 'country_entity.dart';
import '../../../recipients/domain/entities/recipient_entity.dart';

class TransferEntity extends Equatable {
  final CountryEntity destinationCountry;
  final double sendAmount;
  final String sendCurrency;
  final double receiveAmount;
  final String receiveCurrency;
  final double exchangeRate;
  final double fee;
  final double total;
  final String deliveryMethod;
  final String paymentMethod;
  final RecipientEntity? recipient;
  final String? note;

  const TransferEntity({
    required this.destinationCountry,
    required this.sendAmount,
    required this.sendCurrency,
    required this.receiveAmount,
    required this.receiveCurrency,
    required this.exchangeRate,
    required this.fee,
    required this.total,
    required this.deliveryMethod,
    required this.paymentMethod,
    this.recipient,
    this.note,
  });

  TransferEntity copyWith({
    CountryEntity? destinationCountry,
    double? sendAmount,
    String? sendCurrency,
    double? receiveAmount,
    String? receiveCurrency,
    double? exchangeRate,
    double? fee,
    double? total,
    String? deliveryMethod,
    String? paymentMethod,
    RecipientEntity? recipient,
    String? note,
  }) {
    return TransferEntity(
      destinationCountry: destinationCountry ?? this.destinationCountry,
      sendAmount: sendAmount ?? this.sendAmount,
      sendCurrency: sendCurrency ?? this.sendCurrency,
      receiveAmount: receiveAmount ?? this.receiveAmount,
      receiveCurrency: receiveCurrency ?? this.receiveCurrency,
      exchangeRate: exchangeRate ?? this.exchangeRate,
      fee: fee ?? this.fee,
      total: total ?? this.total,
      deliveryMethod: deliveryMethod ?? this.deliveryMethod,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      recipient: recipient ?? this.recipient,
      note: note ?? this.note,
    );
  }

  @override
  List<Object?> get props => [
    destinationCountry,
    sendAmount,
    receiveAmount,
    exchangeRate,
    fee,
    deliveryMethod,
    paymentMethod,
    recipient,
  ];
}
