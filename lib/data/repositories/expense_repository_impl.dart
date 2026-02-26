import '../../domain/entities/category_entity.dart';
import '../../domain/entities/transaction_entity.dart';
import '../../domain/repositories/expense_repository.dart';
import '../datasources/expense_local_datasource.dart';
import '../datasources/remote_datasource.dart';
import '../models/category_model.dart';
import '../models/transaction_model.dart';

/// Expense Repository Implementation - Handles local storage and sync logic.
class ExpenseRepositoryImpl implements TransactionRepository, CategoryRepository {
  final ExpenseLocalDataSource localDataSource;
  final RemoteDataSource remoteDataSource;

  ExpenseRepositoryImpl({
    required this.localDataSource,
    required this.remoteDataSource,
  });

  // --- Transactions ---

  @override
  Future<List<TransactionEntity>> getTransactions() async {
    final models = await localDataSource.getTransactions();
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<void> addTransaction(TransactionEntity transaction) async {
    final model = TransactionModel.fromEntity(transaction);
    await localDataSource.insertTransaction(model);
  }

  @override
  Future<void> updateTransaction(TransactionEntity transaction) async {
    final model = TransactionModel.fromEntity(transaction);
    await localDataSource.insertTransaction(model);
  }

  @override
  Future<void> deleteTransaction(String id) async {
    await localDataSource.deleteTransaction(id);
  }

  @override
  Future<List<TransactionEntity>> getUnsyncedTransactions() async {
    final models = await localDataSource.getUnsyncedTransactions();
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<List<TransactionEntity>> getDeletedTransactions() async {
    final models = await localDataSource.getDeletedTransactions();
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<void> markTransactionSynced(String id) async {
    await localDataSource.markTransactionSynced(id);
  }

  @override
  Future<void> permanentlyDeleteTransaction(String id) async {
    await localDataSource.permanentlyDeleteTransaction(id);
  }

  @override
  Future<void> clearAllData() async {
    await localDataSource.clearAllData();
  }

  // --- Categories ---

  @override
  Future<List<CategoryEntity>> getCategories() async {
    final models = await localDataSource.getCategories();
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<void> addCategory(CategoryEntity category) async {
    await localDataSource.insertCategory(CategoryModel.fromEntity(category));
  }

  @override
  Future<void> updateCategory(CategoryEntity category) async {
    await localDataSource.insertCategory(CategoryModel.fromEntity(category));
  }

  @override
  Future<void> deleteCategory(String id) async {
    await localDataSource.deleteCategory(id);
  }

  @override
  Future<List<CategoryEntity>> getUnsyncedCategories() async {
    final models = await localDataSource.getUnsyncedCategories();
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<List<CategoryEntity>> getDeletedCategories() async {
    final models = await localDataSource.getDeletedCategories();
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<void> markCategorySynced(String id) async {
    await localDataSource.markCategorySynced(id);
  }

  @override
  Future<void> permanentlyDeleteCategory(String id) async {
    await localDataSource.permanentlyDeleteCategory(id);
  }
}
