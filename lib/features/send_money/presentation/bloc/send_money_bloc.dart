import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/transfer_entity.dart';
import 'send_money_event.dart';
import 'send_money_state.dart';

class SendMoneyBloc extends Bloc<SendMoneyEvent, SendMoneyState> {
  // Mock exchange rates (base: USD)
  static const Map<String, double> _exchangeRates = {
    'NGN': 1620.50,
    'KES': 128.75,
    'GHS': 12.45,
    'ZAR': 18.92,
    'UGX': 3720.00,
    'TZS': 2580.00,
    'XOF': 605.50,
    'XAF': 605.50,
    'INR': 83.25,
    'PHP': 56.80,
    'MXN': 17.15,
    'GBP': 0.79,
    'EUR': 0.92,
    'CAD': 1.36,
    'AUD': 1.53,
    'RWF': 1285.00,
    'ETB': 54.25,
    'BDT': 110.50,
    'PKR': 278.30,
    'USD': 1.0,
  };

  static const Map<String, double> _fees = {
    'bank_transfer': 2.99,
    'mobile_money': 1.99,
    'cash_pickup': 3.99,
    'wallet': 0.99,
  };

  SendMoneyBloc() : super(const SendMoneyInitial()) {
    on<SendMoneySelectCountry>(_onSelectCountry);
    on<SendMoneyAmountChanged>(_onAmountChanged);
    on<SendMoneySelectDeliveryMethod>(_onSelectDeliveryMethod);
    on<SendMoneySelectRecipient>(_onSelectRecipient);
    on<SendMoneySelectPaymentMethod>(_onSelectPaymentMethod);
    on<SendMoneyNoteChanged>(_onNoteChanged);
    on<SendMoneyConfirmTransfer>(_onConfirmTransfer);
    on<SendMoneyReset>(_onReset);
    on<SendMoneyLoadExchangeRate>(_onLoadExchangeRate);
  }

  void _onSelectCountry(
    SendMoneySelectCountry event,
    Emitter<SendMoneyState> emit,
  ) {
    final current = state is SendMoneyInProgress
        ? (state as SendMoneyInProgress)
        : const SendMoneyInProgress();

    final rate = _exchangeRates[event.country.currencyCode] ?? 1.0;
    final fee = _fees[current.deliveryMethod] ?? 2.99;
    final receiveAmount = current.sendAmount * rate;

    emit(
      current.copyWith(
        selectedCountry: event.country,
        exchangeRate: rate,
        receiveAmount: receiveAmount,
        fee: fee,
      ),
    );
  }

  void _onAmountChanged(
    SendMoneyAmountChanged event,
    Emitter<SendMoneyState> emit,
  ) {
    final current = state is SendMoneyInProgress
        ? (state as SendMoneyInProgress)
        : const SendMoneyInProgress();

    final rate = current.exchangeRate > 0 ? current.exchangeRate : 1.0;
    final receiveAmount = event.amount * rate;
    final fee = _fees[current.deliveryMethod] ?? 2.99;

    emit(
      current.copyWith(
        sendAmount: event.amount,
        receiveAmount: receiveAmount,
        fee: fee,
      ),
    );
  }

  void _onSelectDeliveryMethod(
    SendMoneySelectDeliveryMethod event,
    Emitter<SendMoneyState> emit,
  ) {
    final current = state is SendMoneyInProgress
        ? (state as SendMoneyInProgress)
        : const SendMoneyInProgress();

    final fee = _fees[event.method] ?? 2.99;
    emit(current.copyWith(deliveryMethod: event.method, fee: fee));
  }

  void _onSelectRecipient(
    SendMoneySelectRecipient event,
    Emitter<SendMoneyState> emit,
  ) {
    final current = state is SendMoneyInProgress
        ? (state as SendMoneyInProgress)
        : const SendMoneyInProgress();

    emit(current.copyWith(selectedRecipient: event.recipient));
  }

  void _onSelectPaymentMethod(
    SendMoneySelectPaymentMethod event,
    Emitter<SendMoneyState> emit,
  ) {
    final current = state is SendMoneyInProgress
        ? (state as SendMoneyInProgress)
        : const SendMoneyInProgress();

    emit(current.copyWith(paymentMethod: event.method));
  }

  void _onNoteChanged(
    SendMoneyNoteChanged event,
    Emitter<SendMoneyState> emit,
  ) {
    final current = state is SendMoneyInProgress
        ? (state as SendMoneyInProgress)
        : const SendMoneyInProgress();

    emit(current.copyWith(note: event.note));
  }

  Future<void> _onLoadExchangeRate(
    SendMoneyLoadExchangeRate event,
    Emitter<SendMoneyState> emit,
  ) async {
    final current = state is SendMoneyInProgress
        ? (state as SendMoneyInProgress)
        : const SendMoneyInProgress();

    emit(current.copyWith(isLoadingRate: true));
    await Future.delayed(const Duration(milliseconds: 800));

    final rate = _exchangeRates[event.toCurrency] ?? 1.0;
    emit(current.copyWith(isLoadingRate: false, exchangeRate: rate));
  }

  Future<void> _onConfirmTransfer(
    SendMoneyConfirmTransfer event,
    Emitter<SendMoneyState> emit,
  ) async {
    final current = state as SendMoneyInProgress;
    emit(const SendMoneyLoading());
    await Future.delayed(const Duration(milliseconds: 2000));

    final transfer = TransferEntity(
      destinationCountry: current.selectedCountry!,
      sendAmount: current.sendAmount,
      sendCurrency: current.sendCurrency,
      receiveAmount: current.receiveAmount,
      receiveCurrency: current.selectedCountry!.currencyCode,
      exchangeRate: current.exchangeRate,
      fee: current.fee,
      total: current.total,
      deliveryMethod: current.deliveryMethod,
      paymentMethod: current.paymentMethod,
      recipient: current.selectedRecipient,
      note: current.note,
    );

    emit(
      SendMoneySuccess(
        transfer: transfer,
        transactionId:
            'TXN${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
      ),
    );
  }

  void _onReset(SendMoneyReset event, Emitter<SendMoneyState> emit) {
    emit(const SendMoneyInitial());
  }
}
