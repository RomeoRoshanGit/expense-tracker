import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../domain/usecases/transaction_usecases.dart';
import '../../../../domain/repositories/auth_repository.dart';
import '../../../../core/services/notification_service.dart';
import 'transactions_event.dart';
import 'transactions_state.dart';

class TransactionsBloc extends Bloc<TransactionsEvent, TransactionsState> {
  final GetTransactionsUseCase getTransactionsUseCase;
  final AddTransactionUseCase addTransactionUseCase;
  final AuthRepository authRepository;
  final NotificationService notificationService;

  TransactionsBloc({
    required this.getTransactionsUseCase,
    required this.addTransactionUseCase,
    required this.authRepository,
    required this.notificationService,
  }) : super(TransactionsInitial()) {
    on<GetAllTransactionsEvent>(_onGetAllTransactions);
    on<AddTransactionEvent>(_onAddTransaction);
    on<DeleteTransactionEvent>(_onDeleteTransaction);
  }

  Future<void> _onGetAllTransactions(GetAllTransactionsEvent event, Emitter<TransactionsState> emit) async {
    emit(TransactionsLoading());
    try {
      final transactions = await getTransactionsUseCase();
      emit(TransactionsLoaded(transactions));
    } catch (e) {
      emit(TransactionsError(e.toString()));
    }
  }

  Future<void> _onAddTransaction(AddTransactionEvent event, Emitter<TransactionsState> emit) async {
    try {
      await addTransactionUseCase(event.transaction);
      final transactions = await getTransactionsUseCase();
      
      // Budget check
      if (event.transaction.type == 'debit') {
          final now = DateTime.now();
          final monthlyDebit = transactions
              .where((t) => t.type == 'debit' && 
                           t.timestamp.month == now.month && 
                           t.timestamp.year == now.year)
              .fold(0.0, (sum, t) => sum + t.amount);
          
          final limit = await authRepository.getMonthlyLimit();
          if (limit > 0 && monthlyDebit > limit) {
              await notificationService.showBudgetAlert(monthlyDebit, limit);
          }
      }
      
      emit(TransactionsLoaded(transactions));
    } catch (e) {
      emit(TransactionsError(e.toString()));
    }
  }

  Future<void> _onDeleteTransaction(DeleteTransactionEvent event, Emitter<TransactionsState> emit) async {
    try {
      await addTransactionUseCase.repository.deleteTransaction(event.id);
      add(GetAllTransactionsEvent());
    } catch (e) {
      emit(TransactionsError(e.toString()));
    }
  }
}
