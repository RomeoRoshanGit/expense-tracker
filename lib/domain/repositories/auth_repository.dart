import '../entities/user_entity.dart';

abstract class AuthRepository {
  Future<Map<String, dynamic>> sendOtp(String phone);
  Future<bool> verifyOtp(String phone, String enteredOtp, String correctOtp);
  Future<Map<String, dynamic>> createAccount(String phone, String nickname);
  Future<void> saveUserSession({required String token, String? nickname});
  Future<UserEntity?> getUser();
  Future<void> logout();
  Future<double> getMonthlyLimit();
  Future<void> updateMonthlyLimit(double limit);
}
