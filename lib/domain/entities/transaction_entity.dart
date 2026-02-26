import 'package:equatable/equatable.dart';

/// Transaction Entity - Represents a financial transaction in the domain layer.
/// This file is part of the Domain Layer.
class TransactionEntity extends Equatable {
  final String id;
  final double amount;
  final String note;
  final String type; // 'credit' or 'debit'
  final String categoryId;
  final String? categoryName; // JOIN field
  final DateTime timestamp;
  final bool isSynced;
  final bool isDeleted;

  const TransactionEntity({
    required this.id,
    required this.amount,
    required this.note,
    required this.type,
    required this.categoryId,
    this.categoryName,
    required this.timestamp,
    this.isSynced = false,
    this.isDeleted = false,
  });

  @override
  List<Object?> get props => [
        id,
        amount,
        note,
        type,
        categoryId,
        categoryName,
        timestamp,
        isSynced,
        isDeleted,
      ];
}
