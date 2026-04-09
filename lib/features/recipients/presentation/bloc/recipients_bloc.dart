import 'package:equatable/equatable.dart';
import '../../domain/entities/recipient_entity.dart';

abstract class RecipientsEvent extends Equatable {
  const RecipientsEvent();
  @override
  List<Object?> get props => [];
}

class RecipientsLoad extends RecipientsEvent {
  const RecipientsLoad();
}

class RecipientsSearch extends RecipientsEvent {
  final String query;
  const RecipientsSearch({required this.query});
  @override
  List<Object?> get props => [query];
}

class RecipientsAddNew extends RecipientsEvent {
  final RecipientEntity recipient;
  const RecipientsAddNew({required this.recipient});
  @override
  List<Object?> get props => [recipient];
}

class RecipientsToggleFavorite extends RecipientsEvent {
  final String recipientId;
  const RecipientsToggleFavorite({required this.recipientId});
  @override
  List<Object?> get props => [recipientId];
}

class RecipientsDelete extends RecipientsEvent {
  final String recipientId;
  const RecipientsDelete({required this.recipientId});
  @override
  List<Object?> get props => [recipientId];
}

abstract class RecipientsState extends Equatable {
  const RecipientsState();
  @override
  List<Object?> get props => [];
}

class RecipientsInitial extends RecipientsState {
  const RecipientsInitial();
}

class RecipientsLoading extends RecipientsState {
  const RecipientsLoading();
}

class RecipientsLoaded extends RecipientsState {
  final List<RecipientEntity> recipients;
  final List<RecipientEntity> filtered;
  final String searchQuery;

  const RecipientsLoaded({
    required this.recipients,
    required this.filtered,
    this.searchQuery = '',
  });

  @override
  List<Object?> get props => [recipients, filtered, searchQuery];
}

class RecipientsError extends RecipientsState {
  final String message;
  const RecipientsError({required this.message});
  @override
  List<Object?> get props => [message];
}
