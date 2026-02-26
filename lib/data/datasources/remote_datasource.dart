import '../../core/network/api_client.dart';
import '../models/transaction_model.dart';
import '../models/category_model.dart';

/// Remote Data Source for manual sync and authentication calls.
/// Strictly follows the client's API data contracts.
class RemoteDataSource {
  final ApiClient apiClient;

  RemoteDataSource(this.apiClient);

  // --- Auth ---
  Future<Map<String, dynamic>> sendOtp(String phoneNumber) async {
    final response = await apiClient.post('/auth/send-otp/', data: {'phone': phoneNumber});
    return response.data; // Expected {status, otp, user_exists, nickname, token}
  }

  Future<Map<String, dynamic>> createAccount(String nickname, String phone) async {
    final response = await apiClient.post('/auth/create-account/', data: {
      'nickname': nickname,
      'phone': phone,
    });
    return response.data;
  }

  // --- Sync Categories ---
  Future<List<String>> syncCategories(List<CategoryModel> categories) async {
    final response = await apiClient.post('/categories/add/', data: {
      'categories': categories.map((c) => {
        'id': c.id,
        'name': c.name,
      }).toList(),
    });
    return List<String>.from(response.data['synced_ids']);
  }

  Future<List<String>> uploadDeletedCategories(List<String> ids) async {
    final response = await apiClient.delete('/categories/delete/', data: {'ids': ids});
    return List<String>.from(response.data['deleted_ids']);
  }

  // --- Sync Transactions ---
  Future<List<String>> syncTransactions(List<TransactionModel> transactions) async {
    final response = await apiClient.post('/transactions/add/', data: {
      'transactions': transactions.map((t) => {
        'id': t.id,
        'amount': t.amount,
        'note': t.note,
        'type': t.type,
        'category_id': t.categoryId,
        'timestamp': t.timestamp.toIso8601String().replaceFirst('T', ' ').split('.').first, // Format: YYYY-MM-DD HH:MM:SS
      }).toList(),
    });
    return List<String>.from(response.data['synced_ids']);
  }

  Future<List<String>> uploadDeletedTransactions(List<String> ids) async {
    final response = await apiClient.delete('/transactions/delete/', data: {'ids': ids});
    return List<String>.from(response.data['deleted_ids']);
  }
}
