import 'package:flutter_bloc/flutter_bloc.dart';
import 'transactions_bloc.dart';
import '../../domain/entities/transaction_entity.dart';

class TransactionsCubit extends Cubit<TransactionsState> {
  TransactionsCubit() : super(const TransactionsInitial());

  Future<void> load() async {
    emit(const TransactionsLoading());
    await Future.delayed(const Duration(milliseconds: 900));
    final txns = _mockTransactions();
    emit(TransactionsLoaded(transactions: txns, filtered: txns));
  }

  void filterByStatus(String? status) {
    if (state is! TransactionsLoaded) return;
    final current = state as TransactionsLoaded;
    final filtered = status == null
        ? current.transactions
        : current.transactions.where((t) => t.status == status).toList();
    emit(
      TransactionsLoaded(
        transactions: current.transactions,
        filtered: filtered,
        activeFilter: status,
      ),
    );
  }

  List<TransactionEntity> _mockTransactions() {
    return [
      TransactionEntity(
        id: 'txn_001',
        senderId: 'user_001',
        recipientId: 'r001',
        recipientName: 'Chioma Okafor',
        recipientCountry: 'Nigeria',
        recipientCountryFlag: '🇳🇬',
        sentAmount: 200.00,
        sentCurrency: 'USD',
        receivedAmount: 324100.00,
        receivedCurrency: 'NGN',
        exchangeRate: 1620.50,
        fee: 2.99,
        status: 'completed',
        deliveryMethod: 'bank_transfer',
        paymentMethod: 'card',
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
        completedAt: DateTime.now().subtract(const Duration(hours: 1)),
        referenceNumber: 'REF20240407001',
        trackingNumber: 'TRK001234',
      ),
      TransactionEntity(
        id: 'txn_002',
        senderId: 'user_001',
        recipientId: 'r002',
        recipientName: 'James Mwangi',
        recipientCountry: 'Kenya',
        recipientCountryFlag: '🇰🇪',
        sentAmount: 150.00,
        sentCurrency: 'USD',
        receivedAmount: 19312.50,
        receivedCurrency: 'KES',
        exchangeRate: 128.75,
        fee: 1.99,
        status: 'processing',
        deliveryMethod: 'mobile_money',
        paymentMethod: 'bank_account',
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
        referenceNumber: 'REF20240406002',
      ),
      TransactionEntity(
        id: 'txn_003',
        senderId: 'user_001',
        recipientId: 'r003',
        recipientName: 'Kwame Asante',
        recipientCountry: 'Ghana',
        recipientCountryFlag: '🇬🇭',
        sentAmount: 500.00,
        sentCurrency: 'USD',
        receivedAmount: 6225.00,
        receivedCurrency: 'GHS',
        exchangeRate: 12.45,
        fee: 2.99,
        status: 'completed',
        deliveryMethod: 'bank_transfer',
        paymentMethod: 'card',
        createdAt: DateTime.now().subtract(const Duration(days: 3)),
        completedAt: DateTime.now().subtract(const Duration(days: 3, hours: 2)),
        referenceNumber: 'REF20240404003',
        trackingNumber: 'TRK003456',
      ),
      TransactionEntity(
        id: 'txn_004',
        senderId: 'user_001',
        recipientId: 'r004',
        recipientName: 'Priya Sharma',
        recipientCountry: 'India',
        recipientCountryFlag: '🇮🇳',
        sentAmount: 300.00,
        sentCurrency: 'USD',
        receivedAmount: 24975.00,
        receivedCurrency: 'INR',
        exchangeRate: 83.25,
        fee: 2.99,
        status: 'failed',
        deliveryMethod: 'bank_transfer',
        paymentMethod: 'card',
        createdAt: DateTime.now().subtract(const Duration(days: 5)),
        referenceNumber: 'REF20240402004',
        failureReason: 'Bank account verification failed',
      ),
      TransactionEntity(
        id: 'txn_005',
        senderId: 'user_001',
        recipientId: 'r005',
        recipientName: 'Maria Santos',
        recipientCountry: 'Philippines',
        recipientCountryFlag: '🇵🇭',
        sentAmount: 100.00,
        sentCurrency: 'USD',
        receivedAmount: 5680.00,
        receivedCurrency: 'PHP',
        exchangeRate: 56.80,
        fee: 1.99,
        status: 'completed',
        deliveryMethod: 'mobile_money',
        paymentMethod: 'wallet_balance',
        createdAt: DateTime.now().subtract(const Duration(days: 7)),
        completedAt: DateTime.now().subtract(const Duration(days: 7, hours: 1)),
        referenceNumber: 'REF20240331005',
        trackingNumber: 'TRK005678',
      ),
      TransactionEntity(
        id: 'txn_006',
        senderId: 'user_001',
        recipientId: 'r001',
        recipientName: 'Chioma Okafor',
        recipientCountry: 'Nigeria',
        recipientCountryFlag: '🇳🇬',
        sentAmount: 75.00,
        sentCurrency: 'USD',
        receivedAmount: 121537.50,
        receivedCurrency: 'NGN',
        exchangeRate: 1620.50,
        fee: 2.99,
        status: 'pending',
        deliveryMethod: 'bank_transfer',
        paymentMethod: 'card',
        createdAt: DateTime.now().subtract(const Duration(minutes: 30)),
        referenceNumber: 'REF20240407006',
      ),
    ];
  }
}
