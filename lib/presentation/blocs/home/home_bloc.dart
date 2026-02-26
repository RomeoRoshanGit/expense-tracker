import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../domain/usecases/transaction_usecases.dart';
import '../../../../domain/repositories/auth_repository.dart';
import 'home_event.dart';
import 'home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final GetTransactionsUseCase getTransactionsUseCase;
  final AuthRepository authRepository;

  HomeBloc({
    required this.getTransactionsUseCase,
    required this.authRepository,
  }) : super(HomeInitial()) {
    on<GetHomeDataEvent>((event, emit) async {
      emit(HomeLoading());
      try {
        final transactions = await getTransactionsUseCase();
        final limit = await authRepository.getMonthlyLimit();
        
        final now = DateTime.now();
        double income = 0;
        double expense = 0;
        
        for (var t in transactions) {
          if (t.timestamp.month == now.month && t.timestamp.year == now.year) {
            if (t.type == 'credit') {
              income += t.amount;
            } else {
              expense += t.amount;
            }
          }
        }

        // Return only 10 recent
        final recent = transactions.take(10).toList();

        emit(HomeLoaded(
          recentTransactions: recent,
          totalIncome: income,
          totalExpense: expense,
          monthlyLimit: limit,
        ));
      } catch (e) {
        emit(HomeError(e.toString()));
      }
    });
  }
}
