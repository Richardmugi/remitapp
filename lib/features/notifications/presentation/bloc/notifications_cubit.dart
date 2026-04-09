import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../notifications/domain/entities/notification_entity.dart';

// States
abstract class NotificationsState extends Equatable {
  const NotificationsState();
  @override
  List<Object?> get props => [];
}

class NotificationsInitial extends NotificationsState {
  const NotificationsInitial();
}

class NotificationsLoading extends NotificationsState {
  const NotificationsLoading();
}

class NotificationsLoaded extends NotificationsState {
  final List<NotificationEntity> notifications;
  final int unreadCount;

  const NotificationsLoaded({
    required this.notifications,
    required this.unreadCount,
  });

  @override
  List<Object?> get props => [notifications, unreadCount];
}

class NotificationsError extends NotificationsState {
  final String message;
  const NotificationsError({required this.message});
  @override
  List<Object?> get props => [message];
}

// Cubit
class NotificationsCubit extends Cubit<NotificationsState> {
  NotificationsCubit() : super(const NotificationsInitial());

  List<NotificationEntity> _all = [];

  Future<void> load() async {
    emit(const NotificationsLoading());
    await Future.delayed(const Duration(milliseconds: 700));
    _all = _mockNotifications();
    _emitLoaded();
  }

  void markAsRead(String id) {
    _all = _all.map((n) => n.id == id ? n.copyWith(isRead: true) : n).toList();
    _emitLoaded();
  }

  void markAllAsRead() {
    _all = _all.map((n) => n.copyWith(isRead: true)).toList();
    _emitLoaded();
  }

  void _emitLoaded() {
    emit(
      NotificationsLoaded(
        notifications: _all,
        unreadCount: _all.where((n) => !n.isRead).length,
      ),
    );
  }

  List<NotificationEntity> _mockNotifications() {
    return [
      NotificationEntity(
        id: 'n001',
        title: 'Transfer Successful',
        body: 'Your transfer of \$200 to Chioma Okafor has been completed.',
        type: 'transfer_success',
        createdAt: DateTime.now().subtract(const Duration(hours: 1)),
        isRead: false,
        data: {'transactionId': 'txn_001'},
      ),
      NotificationEntity(
        id: 'n002',
        title: 'Rate Alert',
        body: 'NGN rate has increased by 0.8%. Now: 1 USD = 1,620.50 NGN.',
        type: 'rate_alert',
        createdAt: DateTime.now().subtract(const Duration(hours: 3)),
        isRead: false,
      ),
      NotificationEntity(
        id: 'n003',
        title: 'KYC Verified',
        body:
            'Your identity has been verified. You can now send up to \$5,000.',
        type: 'kyc_update',
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
        isRead: true,
      ),
      NotificationEntity(
        id: 'n004',
        title: 'Transfer Processing',
        body: 'Your transfer of \$150 to James Mwangi is being processed.',
        type: 'transfer_processing',
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
        isRead: true,
        data: {'transactionId': 'txn_002'},
      ),
      NotificationEntity(
        id: 'n005',
        title: 'Security Alert',
        body: 'New login detected from iPhone 15 Pro in New York.',
        type: 'security',
        createdAt: DateTime.now().subtract(const Duration(days: 3)),
        isRead: true,
      ),
      NotificationEntity(
        id: 'n006',
        title: 'Promo: Zero Fees This Weekend',
        body: 'Send money with zero transfer fees this Saturday and Sunday!',
        type: 'promo',
        createdAt: DateTime.now().subtract(const Duration(days: 4)),
        isRead: false,
      ),
    ];
  }
}
