import 'package:equatable/equatable.dart';
import '../../../../domain/entities/transaction_entity.dart';

abstract class TransactionsEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class GetAllTransactionsEvent extends TransactionsEvent {}

class AddTransactionEvent extends TransactionsEvent {
  final TransactionEntity transaction;
  AddTransactionEvent(this.transaction);
  @override
  List<Object?> get props => [transaction];
}

class DeleteTransactionEvent extends TransactionsEvent {
  final String id;
  DeleteTransactionEvent(this.id);
  @override
  List<Object?> get props => [id];
}
