import '../repositories/auth_repository.dart';

class SendOtpUseCase {
  final AuthRepository repository;
  SendOtpUseCase(this.repository);

  Future<Map<String, dynamic>> call(String phone) {
    return repository.sendOtp(phone);
  }
}

class VerifyOtpUseCase {
  final AuthRepository repository;
  VerifyOtpUseCase(this.repository);

  Future<bool> call(String phone, String enteredOtp, String correctOtp) {
    return repository.verifyOtp(phone, enteredOtp, correctOtp);
  }
}

class CreateAccountUseCase {
  final AuthRepository repository;
  CreateAccountUseCase(this.repository);

  Future<Map<String, dynamic>> call(String phone, String nickname) {
    return repository.createAccount(phone, nickname);
  }
}

class SaveUserSessionUseCase {
  final AuthRepository repository;
  SaveUserSessionUseCase(this.repository);

  Future<void> call({required String token, String? nickname}) {
    return repository.saveUserSession(token: token, nickname: nickname);
  }
}
