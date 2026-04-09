import 'package:equatable/equatable.dart';
import '../../domain/entities/country_entity.dart';
import '../../../recipients/domain/entities/recipient_entity.dart';

abstract class SendMoneyEvent extends Equatable {
  const SendMoneyEvent();

  @override
  List<Object?> get props => [];
}

class SendMoneySelectCountry extends SendMoneyEvent {
  final CountryEntity country;
  const SendMoneySelectCountry({required this.country});

  @override
  List<Object?> get props => [country];
}

class SendMoneyAmountChanged extends SendMoneyEvent {
  final double amount;
  const SendMoneyAmountChanged({required this.amount});

  @override
  List<Object?> get props => [amount];
}

class SendMoneySelectDeliveryMethod extends SendMoneyEvent {
  final String method;
  const SendMoneySelectDeliveryMethod({required this.method});

  @override
  List<Object?> get props => [method];
}

class SendMoneySelectRecipient extends SendMoneyEvent {
  final RecipientEntity recipient;
  const SendMoneySelectRecipient({required this.recipient});

  @override
  List<Object?> get props => [recipient];
}

class SendMoneySelectPaymentMethod extends SendMoneyEvent {
  final String method;
  const SendMoneySelectPaymentMethod({required this.method});

  @override
  List<Object?> get props => [method];
}

class SendMoneyNoteChanged extends SendMoneyEvent {
  final String note;
  const SendMoneyNoteChanged({required this.note});

  @override
  List<Object?> get props => [note];
}

class SendMoneyConfirmTransfer extends SendMoneyEvent {
  const SendMoneyConfirmTransfer();
}

class SendMoneyReset extends SendMoneyEvent {
  const SendMoneyReset();
}

class SendMoneyLoadExchangeRate extends SendMoneyEvent {
  final String fromCurrency;
  final String toCurrency;
  const SendMoneyLoadExchangeRate({
    required this.fromCurrency,
    required this.toCurrency,
  });

  @override
  List<Object?> get props => [fromCurrency, toCurrency];
}
