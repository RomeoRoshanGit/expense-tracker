import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../domain/usecases/auth_usecases.dart';
import '../../../../domain/repositories/expense_repository.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final SendOtpUseCase sendOtpUseCase;
  final VerifyOtpUseCase verifyOtpUseCase;
  final CreateAccountUseCase createAccountUseCase;
  final SaveUserSessionUseCase saveUserSessionUseCase;
  final TransactionRepository transactionRepository;

  AuthBloc({
    required this.sendOtpUseCase,
    required this.verifyOtpUseCase,
    required this.createAccountUseCase,
    required this.saveUserSessionUseCase,
    required this.transactionRepository,
  }) : super(AuthInitial()) {
    on<SendOtpRequested>(_onSendOtpRequested);
    on<VerifyOtpRequested>(_onVerifyOtpRequested);
    on<CreateAccountRequested>(_onCreateAccountRequested);
    on<LogoutRequested>(_onLogoutRequested);
    on<CheckAuthStatus>(_onCheckAuthStatus);
  }

  Future<void> _onSendOtpRequested(SendOtpRequested event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final response = await sendOtpUseCase(event.phone);
      
      if (response['status'] == 'success') {
        final otp = response['otp']?.toString() ?? "";
        final userExists = response['user_exists'] == true;
        final nickname = response['nickname']?.toString();
        final token = response['token']?.toString() ?? "";
        
        emit(OtpSent(
          phone: event.phone,
          correctOtp: otp,
          userExists: userExists,
          nickname: nickname,
          tempToken: token,
        ));
      } else {
        emit(AuthFailure(response['message'] ?? 'Failed to send OTP'));
      }
    } catch (e) {
      emit(AuthFailure("Auth Error: ${e.toString()}"));
    }
  }

  Future<void> _onVerifyOtpRequested(VerifyOtpRequested event, Emitter<AuthState> emit) async {
    final currentState = state;
    if (currentState is OtpSent) {
      emit(AuthLoading());
      final isCorrect = await verifyOtpUseCase(currentState.phone, event.enteredOtp, currentState.correctOtp);
      
      if (isCorrect) {
        if (currentState.userExists) {
          // User exists, save session and authenticate
          await saveUserSessionUseCase(
            token: currentState.tempToken,
            nickname: currentState.nickname,
          );
          emit(AuthAuthenticated(nickname: currentState.nickname));
        } else {
          // New user, needs nickname
          emit(AuthNeedsNickname(phone: currentState.phone, tempToken: currentState.tempToken));
        }
      } else {
        emit(const AuthFailure("Invalid OTP"));
        // Re-emit OtpSent so user can try again
        emit(currentState);
      }
    }
  }

  Future<void> _onCreateAccountRequested(CreateAccountRequested event, Emitter<AuthState> emit) async {
    final currentState = state;
    if (currentState is AuthNeedsNickname) {
      emit(AuthLoading());
      try {
        final response = await createAccountUseCase(currentState.phone, event.nickname);
        await saveUserSessionUseCase(
          token: response['token'],
          nickname: event.nickname,
        );
        emit(AuthAuthenticated(nickname: event.nickname));
      } catch (e) {
        emit(AuthFailure(e.toString()));
      }
    }
  }

  Future<void> _onLogoutRequested(LogoutRequested event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      await saveUserSessionUseCase.repository.logout();
      await transactionRepository.clearAllData();
      emit(AuthUnauthenticated());
    } catch (e) {
      emit(AuthFailure(e.toString()));
    }
  }

  Future<void> _onCheckAuthStatus(CheckAuthStatus event, Emitter<AuthState> emit) async {
    final user = await saveUserSessionUseCase.repository.getUser();
    if (user != null) {
      emit(AuthAuthenticated(nickname: user.nickname));
    } else {
      emit(AuthUnauthenticated());
    }
  }
}
