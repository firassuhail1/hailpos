import 'dart:convert';
import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:pos/models/OwnerTransactionReport.dart';
import 'package:pos/services/services.dart';
import 'package:pos/utils/download_file_web.dart';
import 'package:pos/utils/platform_helper.dart';

class TransactionHistoryService {
  final MainServices services = MainServices();

  Future<TransactionHistoryResponse> getTransactions({
    String period = 'today',
    String? startDate,
    String? endDate,
    List<int>? outletIds,
    List<int>? cashierIds,
    List<String>? paymentMethods,
    String? status,
    String sortBy = 'date',
    String sortOrder = 'desc',
    String? search,
    int page = 1,
    int perPage = 20,
  }) async {
    try {
      final Map<String, String> queryParams = {
        'period': period,
        'sort_by': sortBy,
        'sort_order': sortOrder,
        'page': page.toString(),
        'per_page': perPage.toString(),
      };

      if (startDate != null) queryParams['start_date'] = startDate;
      if (endDate != null) queryParams['end_date'] = endDate;
      if (status != null) queryParams['status'] = status;
      if (search != null && search.isNotEmpty) queryParams['search'] = search;

      String url = '${services.baseUrl}/owner/reports/sales/transactions';

      if (outletIds != null && outletIds.isNotEmpty) {
        for (int i = 0; i < outletIds.length; i++) {
          queryParams['outlet_ids[$i]'] = outletIds[i].toString();
        }
      }

      if (cashierIds != null && cashierIds.isNotEmpty) {
        for (int i = 0; i < cashierIds.length; i++) {
          queryParams['cashier_ids[$i]'] = cashierIds[i].toString();
        }
      }

      if (paymentMethods != null && paymentMethods.isNotEmpty) {
        for (int i = 0; i < paymentMethods.length; i++) {
          queryParams['payment_methods[$i]'] = paymentMethods[i];
        }
      }

      final uri = Uri.parse(url).replace(queryParameters: queryParams);

      final response = await http.get(
        uri,
        headers: await services.getAuthHeaders(),
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        return TransactionHistoryResponse.fromJson(jsonData);
      } else {
        throw Exception('Failed to load transactions: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching transactions: $e');
    }
  }

  Future<TransactionDetailResponse> getTransactionDetail(
    int transactionId,
  ) async {
    try {
      final url =
          '${services.baseUrl}/owner/reports/sales/transactions/$transactionId';
      final uri = Uri.parse(url);

      final response = await http.get(
        uri,
        headers: await services.getAuthHeaders(),
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        return TransactionDetailResponse.fromJson(jsonData);
      } else {
        throw Exception(
          'Failed to load transaction detail: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Error fetching transaction detail: $e');
    }
  }

  Future<void> exportExcel({
    String period = 'today',
    String? startDate,
    String? endDate,
    List<int>? outletIds,
    List<int>? cashierIds,
    List<String>? paymentMethods,
    String? status,
    required String reportType,
    required String format,
  }) async {
    try {
      final Map<String, String> queryParams = {
        'period': period,
        'report_type': reportType,
        'format': format,
      };

      if (startDate != null) queryParams['start_date'] = startDate;
      if (endDate != null) queryParams['end_date'] = endDate;
      if (status != null) queryParams['status'] = status;

      // Outlet filter
      if (outletIds != null && outletIds.isNotEmpty) {
        for (int i = 0; i < outletIds.length; i++) {
          queryParams['outlet_ids[$i]'] = outletIds[i].toString();
        }
      }

      // Cashier filter
      if (cashierIds != null && cashierIds.isNotEmpty) {
        for (int i = 0; i < cashierIds.length; i++) {
          queryParams['cashier_ids[$i]'] = cashierIds[i].toString();
        }
      }

      // Payment method filter
      if (paymentMethods != null && paymentMethods.isNotEmpty) {
        for (int i = 0; i < paymentMethods.length; i++) {
          queryParams['payment_methods[$i]'] = paymentMethods[i];
        }
      }

      final uri = Uri.parse(
        '${services.baseUrl}/owner/reports/sales/transactions/export-excel',
      ).replace(queryParameters: queryParams);

      final response = await http.get(
        uri,
        headers: await services.getAuthHeaders(),
      );

      print(response.body);
      if (response.statusCode != 200) {
        throw Exception('Failed to export Excel: ${response.statusCode}');
      }

      // =======================
      // 📄 FILE NAME
      // =======================
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final extension = format == 'excel' ? 'xlsx' : format;

      final dateLabel =
          (startDate != null && endDate != null)
              ? '$startDate sampai $endDate'
              : period;

      final fileName =
          'Laporan_${reportType}_${dateLabel}_$timestamp.$extension';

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
      // 📱 MOBILE / 🖥 DESKTOP
      // =======================
      final hasPermission = await requestStoragePermission();
      if (!hasPermission) {
        throw Exception('Storage permission denied');
      }

      final downloadPath = await getDownloadPath();
      final filePath = '$downloadPath/$fileName';

      final file = File(filePath);
      await file.writeAsBytes(response.bodyBytes);

      print('✅ Excel exported to $filePath');
    } catch (e) {
      print('❌ Error exporting Excel: $e');
      throw Exception('Error exporting Excel: $e');
    }
  }

  String _getMimeType(String extension) {
    switch (extension) {
      case 'xlsx':
        return 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';
      case 'pdf':
        return 'application/pdf';
      case 'csv':
        return 'text/csv';
      default:
        return 'application/octet-stream';
    }
  }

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
