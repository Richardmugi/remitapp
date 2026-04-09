import 'package:equatable/equatable.dart';
import '../../domain/entities/transaction_entity.dart';

abstract class TransactionsEvent extends Equatable {
  const TransactionsEvent();
  @override
  List<Object?> get props => [];
}

class TransactionsLoad extends TransactionsEvent {
  const TransactionsLoad();
}

class TransactionsFilterByStatus extends TransactionsEvent {
  final String? status;
  const TransactionsFilterByStatus({this.status});
  @override
  List<Object?> get props => [status];
}

abstract class TransactionsState extends Equatable {
  const TransactionsState();
  @override
  List<Object?> get props => [];
}

class TransactionsInitial extends TransactionsState {
  const TransactionsInitial();
}

class TransactionsLoading extends TransactionsState {
  const TransactionsLoading();
}

class TransactionsLoaded extends TransactionsState {
  final List<TransactionEntity> transactions;
  final List<TransactionEntity> filtered;
  final String? activeFilter;

  const TransactionsLoaded({
    required this.transactions,
    required this.filtered,
    this.activeFilter,
  });

  @override
  List<Object?> get props => [transactions, filtered, activeFilter];
}

class TransactionsError extends TransactionsState {
  final String message;
  const TransactionsError({required this.message});
  @override
  List<Object?> get props => [message];
}
