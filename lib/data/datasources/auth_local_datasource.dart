import '../../core/services/local_storage_service.dart';
import '../models/user_model.dart';

class LocalAuthDataSource {
  final LocalStorageService storageService;

  LocalAuthDataSource(this.storageService);

  Future<void> saveSession({required String token, String? nickname}) async {
    await storageService.saveSession(token: token, nickname: nickname);
  }

  Future<UserModel?> getUser() async {
    final token = storageService.getToken();
    final nickname = storageService.getNickname();

    if (token == null) return null;
    return UserModel(nickname: nickname, token: token);
  }

  Future<void> clearSession() async {
    await storageService.clearSession();
  }

  Future<double> getMonthlyLimit() async {
    return storageService.getMonthlyLimit();
  }

  Future<void> updateMonthlyLimit(double limit) async {
    await storageService.updateMonthlyLimit(limit);
  }
}
