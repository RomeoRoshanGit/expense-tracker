import 'package:equatable/equatable.dart';
import '../../../../domain/entities/transaction_entity.dart';

abstract class HomeState extends Equatable {
  @override
  List<Object?> get props => [];
}

class HomeInitial extends HomeState {}
class HomeLoading extends HomeState {}
class HomeLoaded extends HomeState {
  final List<TransactionEntity> recentTransactions;
  final double totalIncome;
  final double totalExpense;
  final double monthlyLimit;

  HomeLoaded({
    required this.recentTransactions,
    required this.totalIncome,
    required this.totalExpense,
    required this.monthlyLimit,
  });

  @override
  List<Object?> get props => [recentTransactions, totalIncome, totalExpense, monthlyLimit];
}
class HomeError extends HomeState {
  final String message;
  HomeError(this.message);
  @override
  List<Object?> get props => [message];
}
