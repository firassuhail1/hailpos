import 'dart:convert';
import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:pos/models/AccountBalances.dart';
import 'package:pos/models/FinancialReport.dart';
import 'package:pos/services/services.dart';
// import 'package:pos/utils/download_file_web.dart';
import 'package:pos/utils/platform_helper.dart';

class FinancialReportService {
  // Gunakan http.Client untuk request
  final http.Client _client = http.Client();
  final MainServices services = MainServices();

  // Handle respons dan parsing JSON
  Map<String, dynamic> _handleResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      // Decode body dari String JSON menjadi Map
      final Map<String, dynamic> data = jsonDecode(response.body);

      if (data.containsKey('success') && data['success'] == true) {
        return data;
      }
      // Jika respons sukses tapi success=false
      throw Exception(data['message'] ?? 'Request was not successful.');
    } else if (response.statusCode == 401) {
      throw Exception('Unauthorized. Please log in again.');
    } else {
      // Untuk status code 4xx, 5xx, coba ekstrak pesan jika ada
      try {
        final data = jsonDecode(response.body);
        throw Exception(
          data['message'] ??
              'Server returned status code ${response.statusCode}',
        );
      } catch (_) {
        print(response.body);
        throw Exception(
          'Failed to communicate with server. Status: ${response.statusCode}',
        );
      }
    }
  }

  // ------------------------------------------------------------------
  // 1. Get financial summary
  // ------------------------------------------------------------------
  Future<FinancialSummary> getFinancialSummary({
    required int outletId,
    required String startDate,
    required String endDate,
  }) async {
    try {
      final outlet = await services.getOutlet();

      final url =
          '${services.baseUrl}/manager/reports/financial/summary?outlet_id=${outlet?.id}&start_date=$startDate&end_date=$endDate';

      final response = await _client.get(
        Uri.parse(url),
        headers: await services.getAuthHeaders(),
      );
      final data = _handleResponse(response);

      return FinancialSummary.fromJson(data['data']);
    } catch (e) {
      throw Exception('Failed to load financial summary: ${e.toString()}');
    }
  }

  // ------------------------------------------------------------------
  // 2. Get profit & loss statement
  // ------------------------------------------------------------------
  Future<ProfitLossStatement> getProfitLoss({
    required int outletId,
    required String startDate,
    required String endDate,
  }) async {
    try {
      final outlet = await services.getOutlet();

      final url =
          '${services.baseUrl}/manager/reports/financial/profit-loss?outlet_id=${outlet?.id}&start_date=$startDate&end_date=$endDate';

      final response = await _client.get(
        Uri.parse(url),
        headers: await services.getAuthHeaders(),
      );
      final data = _handleResponse(response);

      return ProfitLossStatement.fromJson(data['data']);
    } catch (e) {
      throw Exception('Failed to load profit & loss: ${e.toString()}');
    }
  }

  // ------------------------------------------------------------------
  // 3. Get cash flow report
  // ------------------------------------------------------------------
  Future<CashFlowReport> getCashFlow({
    required int outletId,
    required String startDate,
    required String endDate,
  }) async {
    try {
      final outlet = await services.getOutlet();

      final url =
          '${services.baseUrl}/manager/reports/financial/cash-flow?outlet_id=${outlet?.id}&start_date=$startDate&end_date=$endDate';

      final response = await _client.get(
        Uri.parse(url),
        headers: await services.getAuthHeaders(),
      );
      final data = _handleResponse(response);

      return CashFlowReport.fromJson(data['data']);
    } catch (e) {
      throw Exception('Failed to load cash flow: ${e.toString()}');
    }
  }

  // ------------------------------------------------------------------
  // 4. Get account balances
  // ------------------------------------------------------------------
  Future<AccountBalancesWithSum> getAccountBalances({
    required int outletId,
  }) async {
    try {
      final outlet = await services.getOutlet();

      // Gabungkan base URL dengan path
      final url =
          '${services.baseUrl}/manager/reports/financial/account-balances?outlet_id=${outlet?.id}';

      final response = await _client.get(
        Uri.parse(url),
        headers: await services.getAuthHeaders(),
      );

      final data = _handleResponse(response);
      return AccountBalancesWithSum.fromJson(data['data']);
    } catch (e) {
      throw Exception('Failed to load account balances: ${e.toString()}');
    }
  }

  Future<void> exportReport({
    required BuildContext context,
    required int outletId,
    required String startDate,
    required String endDate,
    required String format,
    required String reportType,
  }) async {
    try {
      final outlet = await services.getOutlet();

      final uri = Uri.parse(
        '${services.baseUrl}/manager/reports/financial/export',
      );

      final body = jsonEncode({
        'outlet_id': outlet?.id,
        'start_date': startDate,
        'end_date': endDate,
        'format': format,
        'report_type': reportType,
      });

      final response = await http.post(
        uri,
        headers: await services.getAuthHeaders(),
        body: body,
      );

      if (response.statusCode != 200) {
        final data = jsonDecode(response.body);
        throw Exception(data['message'] ?? 'Failed to export report');
      }

      final timestamp = DateTime.now().millisecondsSinceEpoch;
      String extension = format == 'excel' ? 'xlsx' : format;
      final fileName =
          'Laporan_${reportType}_$startDate sampai ${endDate}_$timestamp.$extension';

      // =======================
      // 🌐 WEB
      // =======================
      if (PlatformHelper.isWeb) {
        // downloadFileWeb(
        //   bytes: response.bodyBytes,
        //   fileName: fileName,
        //   mimeType: _getMimeType(extension),
        // );
        // return;
      }

      // =======================
      // 📱 MOBILE
      // =======================
      final hasPermission = await requestStoragePermission();
      if (!hasPermission) {
        throw Exception('Storage permission denied');
      }

      final downloadPath = await getDownloadPath();
      final filePath = '$downloadPath/$fileName';

      final file = File(filePath);
      await file.writeAsBytes(response.bodyBytes);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('File berhasil diunduh: $fileName'),
            backgroundColor: Colors.green,
            action: SnackBarAction(
              label: 'BUKA',
              textColor: Colors.white,
              onPressed: () => OpenFile.open(filePath),
            ),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal mengunduh: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
      rethrow;
    }
  }

  // String _getMimeType(String extension) {
  //   switch (extension) {
  //     case 'xlsx':
  //       return 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';
  //     case 'pdf':
  //       return 'application/pdf';
  //     case 'csv':
  //       return 'text/csv';
  //     default:
  //       return 'application/octet-stream';
  //   }
  // }

  Future<bool> requestStoragePermission() async {
    if (Platform.isAndroid) {
      // Check Android version
      final deviceInfo = DeviceInfoPlugin();
      final androidInfo = await deviceInfo.androidInfo;

      if (androidInfo.version.sdkInt >= 33) {
        // Android 13+ (API 33+)
        var status = await Permission.photos.status;
        if (!status.isGranted) {
          status = await Permission.photos.request();
        }
        return status.isGranted;
      } else if (androidInfo.version.sdkInt >= 30) {
        // Android 11+ (API 30+)
        var status = await Permission.manageExternalStorage.status;
        if (!status.isGranted) {
          status = await Permission.manageExternalStorage.request();
        }
        return status.isGranted;
      } else {
        // Android 10 and below
        var status = await Permission.storage.status;
        if (!status.isGranted) {
          status = await Permission.storage.request();
        }
        return status.isGranted;
      }
    }
    return true; // iOS doesn't need permission for app documents
  }

  Future<String> getDownloadPath() async {
    if (Platform.isAndroid) {
      // Untuk Android, gunakan Downloads folder
      final directory = Directory('/storage/emulated/0/Download');

      if (!await directory.exists()) {
        await directory.create(recursive: true);
      }

      return directory.path;
    } else {
      // Untuk iOS
      final directory = await getApplicationDocumentsDirectory();
      return directory.path;
    }
  }
}
