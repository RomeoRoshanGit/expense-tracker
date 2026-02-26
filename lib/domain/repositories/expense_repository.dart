import '../entities/transaction_entity.dart';
import '../entities/category_entity.dart';

/// Transaction Repository Interface - Defines the contract for transaction operations.
/// This file is part of the Domain Layer.
abstract class TransactionRepository {
  Future<List<TransactionEntity>> getTransactions();
  Future<void> addTransaction(TransactionEntity transaction);
  Future<void> updateTransaction(TransactionEntity transaction);
  Future<void> deleteTransaction(String id);
  Future<List<TransactionEntity>> getUnsyncedTransactions();
  Future<List<TransactionEntity>> getDeletedTransactions();
  Future<void> markTransactionSynced(String id);
  Future<void> permanentlyDeleteTransaction(String id);
  Future<void> clearAllData();
}

/// Category Repository Interface - Defines the contract for category operations.
abstract class CategoryRepository {
  Future<List<CategoryEntity>> getCategories();
  Future<void> addCategory(CategoryEntity category);
  Future<void> updateCategory(CategoryEntity category);
  Future<void> deleteCategory(String id);
  Future<List<CategoryEntity>> getUnsyncedCategories();
  Future<List<CategoryEntity>> getDeletedCategories();
  Future<void> markCategorySynced(String id);
  Future<void> permanentlyDeleteCategory(String id);
  Future<void> clearAllData();
}
