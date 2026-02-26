import '../../domain/entities/transaction_entity.dart';

/// Transaction Model - Data Layer implementation of Transaction with JSON mapping and JOIN support.
class TransactionModel extends TransactionEntity {
  const TransactionModel({
    required super.id,
    required super.amount,
    required super.note,
    required super.type,
    required super.categoryId,
    super.categoryName,
    required super.timestamp,
    super.isSynced,
    super.isDeleted,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: json['id'],
      amount: (json['amount'] as num).toDouble(),
      note: json['note'],
      type: json['type'],
      categoryId: json['category_id'],
      categoryName: json['category_name'], // From SQL JOIN
      timestamp: DateTime.parse(json['timestamp']),
      isSynced: json['is_synced'] == 1,
      isDeleted: json['is_deleted'] == 1,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'amount': amount,
      'note': note,
      'type': type,
      'category_id': categoryId,
      'timestamp': timestamp.toIso8601String(),
      'is_synced': isSynced ? 1 : 0,
      'is_deleted': isDeleted ? 1 : 0,
    };
  }

  factory TransactionModel.fromEntity(TransactionEntity entity) {
    return TransactionModel(
      id: entity.id,
      amount: entity.amount,
      note: entity.note,
      type: entity.type,
      categoryId: entity.categoryId,
      categoryName: entity.categoryName,
      timestamp: entity.timestamp,
      isSynced: entity.isSynced,
      isDeleted: entity.isDeleted,
    );
  }

  TransactionEntity toEntity() {
    return TransactionEntity(
      id: id,
      amount: amount,
      note: note,
      type: type,
      categoryId: categoryId,
      categoryName: categoryName,
      timestamp: timestamp,
      isSynced: isSynced,
      isDeleted: isDeleted,
    );
  }
}
