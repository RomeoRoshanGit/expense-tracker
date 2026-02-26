import '../../domain/repositories/auth_repository.dart';
import '../../domain/entities/user_entity.dart';
import '../datasources/auth_local_datasource.dart';
import '../datasources/remote_auth_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final RemoteAuthDataSource remoteDataSource;
  final LocalAuthDataSource localDataSource;

  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<Map<String, dynamic>> sendOtp(String phone) async {
    return remoteDataSource.sendOtp(phone);
  }

  @override
  Future<bool> verifyOtp(String phone, String enteredOtp, String correctOtp) async {
    // requirement: just validate entered OTP equals response OTP
    return enteredOtp == correctOtp;
  }

  @override
  Future<Map<String, dynamic>> createAccount(String phone, String nickname) async {
    return remoteDataSource.createAccount(phone, nickname);
  }

  @override
  Future<void> saveUserSession({required String token, String? nickname}) async {
    await localDataSource.saveSession(token: token, nickname: nickname);
  }

  @override
  Future<UserEntity?> getUser() async {
    return localDataSource.getUser();
  }

  @override
  Future<void> logout() async {
    await localDataSource.clearSession();
  }

  @override
  Future<double> getMonthlyLimit() async {
    return localDataSource.getMonthlyLimit();
  }

  @override
  Future<void> updateMonthlyLimit(double limit) async {
    await localDataSource.updateMonthlyLimit(limit);
  }
}
