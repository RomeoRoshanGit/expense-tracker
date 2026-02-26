import 'package:get_it/get_it.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../database/database_helper.dart';
import '../network/api_client.dart';
import '../services/notification_service.dart';
import '../services/local_storage_service.dart';
import '../../data/datasources/remote_auth_datasource.dart';
import '../../data/datasources/auth_local_datasource.dart';
import '../../data/datasources/expense_local_datasource.dart';
import '../../data/datasources/remote_datasource.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../data/repositories/expense_repository_impl.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/repositories/expense_repository.dart';
import '../../domain/usecases/auth_usecases.dart';
import '../../domain/usecases/transaction_usecases.dart';
import '../../presentation/blocs/auth/auth_bloc.dart';
import '../../presentation/blocs/home/home_bloc.dart';
import '../../presentation/blocs/transactions/transactions_bloc.dart';
import '../../presentation/blocs/sync/sync_bloc.dart';
import '../../presentation/blocs/category/category_bloc.dart';

final sl = GetIt.instance; // sl = service locator

Future<void> init() async {
  // --- Core / Services ---
  final sharedPrefs = await SharedPreferences.getInstance();
  sl.registerLazySingleton<SharedPreferences>(() => sharedPrefs);
  sl.registerLazySingleton(() => LocalStorageService(sl()));
  sl.registerLazySingleton(() => Dio());
  sl.registerLazySingleton(() => ApiClient(sl()));
  sl.registerLazySingleton(() => NotificationService());
  
  final dbHelper = DatabaseHelper();
  final database = await dbHelper.initialize();
  sl.registerLazySingleton(() => database);

  // --- Data Sources ---
  sl.registerLazySingleton(() => RemoteAuthDataSource(sl()));
  sl.registerLazySingleton(() => LocalAuthDataSource(sl()));
  sl.registerLazySingleton(() => ExpenseLocalDataSource(sl()));
  sl.registerLazySingleton(() => RemoteDataSource(sl()));

  // --- Repositories ---
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(remoteDataSource: sl(), localDataSource: sl()),
  );
  
  final expenseRepo = ExpenseRepositoryImpl(localDataSource: sl(), remoteDataSource: sl());
  sl.registerLazySingleton<TransactionRepository>(() => expenseRepo);
  sl.registerLazySingleton<CategoryRepository>(() => expenseRepo);

  // --- Use Cases ---
  sl.registerLazySingleton(() => SendOtpUseCase(sl()));
  sl.registerLazySingleton(() => VerifyOtpUseCase(sl()));
  sl.registerLazySingleton(() => CreateAccountUseCase(sl()));
  sl.registerLazySingleton(() => SaveUserSessionUseCase(sl()));
  sl.registerLazySingleton(() => GetTransactionsUseCase(sl()));
  sl.registerLazySingleton(() => AddTransactionUseCase(sl()));

  // --- BLoCs ---
  sl.registerFactory(() => AuthBloc(
    sendOtpUseCase: sl(),
    verifyOtpUseCase: sl(),
    createAccountUseCase: sl(),
    saveUserSessionUseCase: sl(),
    transactionRepository: sl(),
  ));
  sl.registerFactory(() => HomeBloc(getTransactionsUseCase: sl(), authRepository: sl()));
  sl.registerFactory(() => TransactionsBloc(
    getTransactionsUseCase: sl(),
    addTransactionUseCase: sl(),
    authRepository: sl(),
    notificationService: sl(),
  ));
  sl.registerFactory(() => SyncBloc(transactionRepository: sl(), categoryRepository: sl()));
  sl.registerFactory(() => CategoryBloc(categoryRepository: sl()));
}
