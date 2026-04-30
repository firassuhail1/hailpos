import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:pos/models/MainCashBalance.dart';
import 'package:pos/services/services.dart';

class MainCashBalanceServices {
  final MainServices services = MainServices();

  Future<MainCashBalance> fetchMainCashBalance() async {
    final headers = await services.getAuthHeaders();
    final outlet = await services.getOutlet();

    final response = await http.get(
      Uri.parse('${services.baseUrl}/main-cash-balance/${outlet?.id}'),
      headers: headers,
    );

    final Map<String, dynamic> responseData = jsonDecode(response.body);

    if (response.statusCode == 200) {
      final data = responseData['data'];

      return MainCashBalance.fromJson(data);
    } else {
      throw Exception('Error nih');
    }
  }

  Future<List<MainCashBalance>> getCashAccountsByOutlet(int outletId) async {
    final headers = await services.getAuthHeaders();
    // final outlet = await services.getOutlet();

    final response = await http.get(
      Uri.parse('${services.baseUrl}/main-cash-balance?outlet_id=${outletId}'),
      headers: headers,
    );

    final Map<String, dynamic> responseData = jsonDecode(response.body);

    if (response.statusCode == 200) {
      final List<dynamic> dataList = responseData['data'];

      return dataList.map((json) => MainCashBalance.fromJson(json)).toList();
    } else {
      throw Exception('Error nih');
    }
  }

  Future<void> depositToMainCash(
    MainCashBalance mainCashBalance,
    double amount,
    String description,
    int userId,
  ) async {
    final headers = await services.getAuthHeaders();
    final outlet = await services.getOutlet();

    try {
      final response = await http.post(
        Uri.parse('${services.baseUrl}/main-cash-balance'),
        headers: headers,
        body: jsonEncode({
          'transaction_type':
              'DEPOSIT', // Sesuai dengan enum atau tipe transaksi Anda
          'outlet_id': outlet?.id,
          'amount': amount,
          'description':
              description.isEmpty
                  ? 'Deposit saldo'
                  : description, // Pastikan deskripsi tidak kosong
          'main_cash_balance_id': mainCashBalance.id,
          'initiated_by_user_id': userId,
          'reference_id': userId,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        // Deposit berhasil. Tidak perlu mengembalikan data jika hanya update.
        // Anda bisa mengembalikan boolean atau pesan sukses jika diperlukan.
      } else {
        String errorMessage =
            'Gagal menambah saldo. Status: ${response.statusCode}';
        if (response.body.isNotEmpty) {
          try {
            final errorJson = jsonDecode(response.body);
            errorMessage +=
                ' - ${errorJson['message'] ?? 'Kesalahan tidak diketahui'}';
          } catch (e) {
            errorMessage += ' - ${response.body}';
          }
        }
        throw Exception(errorMessage);
      }
    } catch (e) {
      print('Error deposit to main cash: $e');
      rethrow;
    }
  }

  Future<void> withdrawFromMainCash(
    MainCashBalance mainCashBalance,
    double amount,
    String description,
    int userId,
  ) async {
    final headers = await services.getAuthHeaders();
    final outlet = await services.getOutlet();

    try {
      final response = await http.post(
        Uri.parse('${services.baseUrl}/main-cash-balance/withdraw'),
        headers: headers,
        body: jsonEncode({
          'transaction_type': 'WITHDRAWAL',
          'outlet_id': outlet?.id,
          'amount': amount,
          'description':
              description.isEmpty ? 'Penarikan dana owner' : description,
          'main_cash_balance_id': mainCashBalance.id,
          'initiated_by_user_id': userId,
          'reference_id': userId,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        // Withdrawal berhasil
      } else {
        String errorMessage =
            'Gagal melakukan penarikan. Status: ${response.statusCode}';
        if (response.body.isNotEmpty) {
          try {
            final errorJson = jsonDecode(response.body);
            errorMessage +=
                ' - ${errorJson['message'] ?? 'Kesalahan tidak diketahui'}';
          } catch (e) {
            errorMessage += ' - ${response.body}';
          }
        }
        throw Exception(errorMessage);
      }
    } catch (e) {
      print('Error withdraw from main cash: $e');
      rethrow;
    }
  }
}
