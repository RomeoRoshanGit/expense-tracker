import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../domain/repositories/expense_repository.dart';
import '../../../../data/repositories/expense_repository_impl.dart';
import 'sync_event.dart';
import 'sync_state.dart';

class SyncBloc extends Bloc<SyncEvent, SyncState> {
  final TransactionRepository transactionRepository;
  final CategoryRepository categoryRepository;

  SyncBloc({
    required this.transactionRepository,
    required this.categoryRepository,
  }) : super(SyncInitial()) {
    on<StartSyncEvent>((event, emit) async {
      emit(SyncLoading("Starting sync..."));
      try {
        final expenseRepo = transactionRepository as ExpenseRepositoryImpl;
        final remote = expenseRepo.remoteDataSource;

        // --- Step A: Clean up Deletions (Cloud Purge) ---
        
        // 1. Upload deleted transactions
        final deletedTx = await transactionRepository.getDeletedTransactions();
        if (deletedTx.isNotEmpty) {
          emit(SyncLoading("Purging deleted transactions..."));
          final deletedIds = await remote.uploadDeletedTransactions(deletedTx.map((t) => t.id).toList());
          for (var id in deletedIds) {
            await transactionRepository.permanentlyDeleteTransaction(id);
          }
        }

        // 2. Upload deleted categories
        final deletedCat = await categoryRepository.getDeletedCategories();
        if (deletedCat.isNotEmpty) {
          emit(SyncLoading("Purging deleted categories..."));
          final deletedIds = await remote.uploadDeletedCategories(deletedCat.map((c) => c.id).toList());
          for (var id in deletedIds) {
            await categoryRepository.permanentlyDeleteCategory(id);
          }
        }

        // --- Step B: Upload New Data (Cloud Backup) ---

        // 3. Sync Categories First
        final unsyncedCat = await categoryRepository.getUnsyncedCategories();
        if (unsyncedCat.isNotEmpty) {
          emit(SyncLoading("Uploading new categories..."));
          final syncedIds = await remote.syncCategories(unsyncedCat as dynamic); // Cast to models if needed or handle in remote
          for (var id in syncedIds) {
            await categoryRepository.markCategorySynced(id);
          }
        }

        // 4. Sync Transactions Second (Depends on categories)
        final unsyncedTx = await transactionRepository.getUnsyncedTransactions();
        if (unsyncedTx.isNotEmpty) {
          emit(SyncLoading("Uploading new transactions..."));
          final syncedIds = await remote.syncTransactions(unsyncedTx as dynamic);
          for (var id in syncedIds) {
            await transactionRepository.markTransactionSynced(id);
          }
        }

        emit(SyncSuccess());
      } catch (e) {
        emit(SyncError(e.toString()));
      }
    });
  }
}
