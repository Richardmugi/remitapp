import 'package:flutter_bloc/flutter_bloc.dart';
import 'recipients_bloc.dart';
import '../../domain/entities/recipient_entity.dart';

class RecipientsBloc extends Bloc<RecipientsEvent, RecipientsState> {
  RecipientsBloc() : super(const RecipientsInitial()) {
    on<RecipientsLoad>(_onLoad);
    on<RecipientsSearch>(_onSearch);
    on<RecipientsAddNew>(_onAddNew);
    on<RecipientsToggleFavorite>(_onToggleFavorite);
    on<RecipientsDelete>(_onDelete);
  }

  // Convenience methods for UI
  void loadRecipients() => add(const RecipientsLoad());
  void searchRecipients(String q) => add(RecipientsSearch(query: q));
  void toggleFavorite(String id) =>
      add(RecipientsToggleFavorite(recipientId: id));
  void deleteRecipient(String id) => add(RecipientsDelete(recipientId: id));

  void addRecipient({
    required String firstName,
    required String lastName,
    String? email,
    required String countryCode,
    required String countryName,
    required String deliveryMethod,
    String? bankName,
    String? bankAccountNumber,
    String? bankRoutingNumber,
    String? mobileMoneyProvider,
    String? mobileMoneyNumber,
  }) {
    final recipient = RecipientEntity(
      id: 'r${DateTime.now().millisecondsSinceEpoch}',
      firstName: firstName,
      lastName: lastName,
      email: email,
      countryCode: countryCode,
      countryName: countryName,
      deliveryMethod: deliveryMethod,
      bankName: bankName,
      bankAccountNumber: bankAccountNumber,
      bankRoutingNumber: bankRoutingNumber,
      mobileMoneyProvider: mobileMoneyProvider,
      mobileMoneyNumber: mobileMoneyNumber,
      createdAt: DateTime.now(),
    );
    add(RecipientsAddNew(recipient: recipient));
  }

  Future<void> _onLoad(
    RecipientsLoad event,
    Emitter<RecipientsState> emit,
  ) async {
    emit(const RecipientsLoading());
    await Future.delayed(const Duration(milliseconds: 800));
    final recipients = _mockRecipients();
    emit(RecipientsLoaded(recipients: recipients, filtered: recipients));
  }

  void _onSearch(RecipientsSearch event, Emitter<RecipientsState> emit) {
    if (state is! RecipientsLoaded) return;
    final current = state as RecipientsLoaded;
    final filtered = event.query.isEmpty
        ? current.recipients
        : current.recipients.where((r) {
            final q = event.query.toLowerCase();
            return r.fullName.toLowerCase().contains(q) ||
                r.countryName.toLowerCase().contains(q) ||
                (r.bankName?.toLowerCase().contains(q) ?? false);
          }).toList();
    emit(
      RecipientsLoaded(
        recipients: current.recipients,
        filtered: filtered,
        searchQuery: event.query,
      ),
    );
  }

  void _onAddNew(RecipientsAddNew event, Emitter<RecipientsState> emit) {
    if (state is! RecipientsLoaded) return;
    final current = state as RecipientsLoaded;
    final updated = [event.recipient, ...current.recipients];
    emit(RecipientsLoaded(recipients: updated, filtered: updated));
  }

  void _onToggleFavorite(
    RecipientsToggleFavorite event,
    Emitter<RecipientsState> emit,
  ) {
    if (state is! RecipientsLoaded) return;
    final current = state as RecipientsLoaded;
    final updated = current.recipients.map((r) {
      if (r.id == event.recipientId) {
        return RecipientEntity(
          id: r.id,
          firstName: r.firstName,
          lastName: r.lastName,
          email: r.email,
          phoneNumber: r.phoneNumber,
          countryCode: r.countryCode,
          countryName: r.countryName,
          bankName: r.bankName,
          bankAccountNumber: r.bankAccountNumber,
          deliveryMethod: r.deliveryMethod,
          createdAt: r.createdAt,
          isFavorite: !r.isFavorite,
        );
      }
      return r;
    }).toList();
    emit(
      RecipientsLoaded(
        recipients: updated,
        filtered: updated,
        searchQuery: current.searchQuery,
      ),
    );
  }

  void _onDelete(RecipientsDelete event, Emitter<RecipientsState> emit) {
    if (state is! RecipientsLoaded) return;
    final current = state as RecipientsLoaded;
    final updated = current.recipients
        .where((r) => r.id != event.recipientId)
        .toList();
    emit(RecipientsLoaded(recipients: updated, filtered: updated));
  }

  List<RecipientEntity> _mockRecipients() {
    return [
      RecipientEntity(
        id: 'r001',
        firstName: 'Chioma',
        lastName: 'Okafor',
        phoneNumber: '+234 801 234 5678',
        countryCode: 'NG',
        countryName: 'Nigeria',
        bankName: 'First Bank of Nigeria',
        bankAccountNumber: '3012345678',
        deliveryMethod: 'bank_transfer',
        createdAt: DateTime(2024, 3, 10),
        isFavorite: true,
      ),
      RecipientEntity(
        id: 'r002',
        firstName: 'James',
        lastName: 'Mwangi',
        phoneNumber: '+254 712 345 678',
        countryCode: 'KE',
        countryName: 'Kenya',
        mobileMoneyProvider: 'M-Pesa',
        mobileMoneyNumber: '+254 712 345 678',
        deliveryMethod: 'mobile_money',
        createdAt: DateTime(2024, 2, 20),
        isFavorite: false,
      ),
      RecipientEntity(
        id: 'r003',
        firstName: 'Kwame',
        lastName: 'Asante',
        email: 'kwame.asante@email.com',
        phoneNumber: '+233 244 123 456',
        countryCode: 'GH',
        countryName: 'Ghana',
        bankName: 'GCB Bank',
        bankAccountNumber: '1234567890',
        deliveryMethod: 'bank_transfer',
        createdAt: DateTime(2024, 1, 5),
        isFavorite: true,
      ),
      RecipientEntity(
        id: 'r004',
        firstName: 'Priya',
        lastName: 'Sharma',
        email: 'priya.sharma@email.com',
        countryCode: 'IN',
        countryName: 'India',
        bankName: 'HDFC Bank',
        bankAccountNumber: '50100123456789',
        bankRoutingNumber: 'HDFC0001234',
        deliveryMethod: 'bank_transfer',
        createdAt: DateTime(2023, 12, 18),
        isFavorite: false,
      ),
      RecipientEntity(
        id: 'r005',
        firstName: 'Maria',
        lastName: 'Santos',
        phoneNumber: '+63 917 123 4567',
        countryCode: 'PH',
        countryName: 'Philippines',
        mobileMoneyProvider: 'GCash',
        mobileMoneyNumber: '+63 917 123 4567',
        deliveryMethod: 'mobile_money',
        createdAt: DateTime(2023, 11, 30),
        isFavorite: false,
      ),
    ];
  }
}
