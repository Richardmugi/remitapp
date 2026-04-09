import 'package:equatable/equatable.dart';

class TransactionEntity extends Equatable {
  final String id;
  final String senderId;
  final String recipientId;
  final String recipientName;
  final String recipientCountry;
  final String recipientCountryFlag;
  final double sentAmount;
  final String sentCurrency;
  final double receivedAmount;
  final String receivedCurrency;
  final double exchangeRate;
  final double fee;
  final String status;
  final String deliveryMethod;
  final String paymentMethod;
  final DateTime createdAt;
  final DateTime? completedAt;
  final String? referenceNumber;
  final String? note;
  final String? trackingNumber;
  final String? failureReason;

  const TransactionEntity({
    required this.id,
    required this.senderId,
    required this.recipientId,
    required this.recipientName,
    required this.recipientCountry,
    required this.recipientCountryFlag,
    required this.sentAmount,
    required this.sentCurrency,
    required this.receivedAmount,
    required this.receivedCurrency,
    required this.exchangeRate,
    required this.fee,
    required this.status,
    required this.deliveryMethod,
    required this.paymentMethod,
    required this.createdAt,
    this.completedAt,
    this.referenceNumber,
    this.note,
    this.trackingNumber,
    this.failureReason,
  });

  double get totalSent => sentAmount + fee;
  bool get isCompleted => status == 'completed';
  bool get isPending => status == 'pending' || status == 'processing';
  bool get isFailed => status == 'failed' || status == 'cancelled';

  @override
  List<Object?> get props => [
    id,
    senderId,
    recipientId,
    sentAmount,
    sentCurrency,
    receivedAmount,
    receivedCurrency,
    status,
    createdAt,
  ];
}
