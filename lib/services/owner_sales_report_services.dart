import 'dart:convert';
import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:pos/models/OwnerSalesReport.dart';
import 'package:pos/services/services.dart';
import 'package:pos/utils/download_file_web.dart';
import 'package:pos/utils/platform_helper.dart';

class OwnerSalesReportService {
  final MainServices services = MainServices();

  Future<SalesReportResponse> getSalesReport({
    String period = 'today',
    String? startDate,
    String? endDate,
    List<int>? outletIds,
    String productFilter = 'revenue',
    String categoryFilter = 'revenue',
    String outletFilter = 'average',
    String timeView = 'daily',
    int page = 1,
    int perPage = 20,
  }) async {
    try {
      // Build query parameters
      final Map<String, String> queryParams = {
        'period': period,
        'product_filter': productFilter,
        'category_filter': categoryFilter,
        'outlet_filter': outletFilter,
        'time_view': timeView,
        'page': page.toString(),
        'per_page': perPage.toString(),
      };

      if (startDate != null) queryParams['start_date'] = startDate;
      if (endDate != null) queryParams['end_date'] = endDate;

      // Build URL with query parameters
      String url = '${services.baseUrl}/owner/reports/sales/sales-report';
      if (outletIds != null && outletIds.isNotEmpty) {
        for (int i = 0; i < outletIds.length; i++) {
          queryParams['outlet_ids[$i]'] = outletIds[i].toString();
        }
      }

      final uri = Uri.parse(url).replace(queryParameters: queryParams);

      final response = await http.get(
        uri,
        headers: await services.getAuthHeaders(),
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        return SalesReportResponse.fromJson(jsonData);
      } else {
        throw Exception('Failed to load sales report: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching sales report: $e');
    }
  }

  Future<void> exportExcel({
    String period = 'today',
    String? startDate,
    String? endDate,
    List<int>? outletIds,
  }) async {
    try {
      final Map<String, String> queryParams = {'period': period};

      if (startDate != null) queryParams['start_date'] = startDate;
      if (endDate != null) queryParams['end_date'] = endDate;

      if (outletIds != null && outletIds.isNotEmpty) {
        for (int i = 0; i < outletIds.length; i++) {
          queryParams['outlet_ids[$i]'] = outletIds[i].toString();
        }
      }

      final uri = Uri.parse(
        '${services.baseUrl}/owner/reports/sales/sales-report/export-excel',
      ).replace(queryParameters: queryParams);

      print('🔍 Request URL: $uri');

      final response = await http.get(
        uri,
        headers: await services.getAuthHeaders(),
      );

      print('📡 Response Status: ${response.statusCode}');
      print('📦 Body Length: ${response.bodyBytes.length}');

      if (response.statusCode != 200) {
        throw Exception('Failed to export Excel: ${response.statusCode}');
      }

      // Generate filename
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final dateLabel =
          (startDate != null && endDate != null)
              ? '${startDate}_to_${endDate}'
              : period;
      final fileName = 'Owner_Sales_Report_${dateLabel}_$timestamp.xlsx';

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

      print('✅ Excel exported to: $filePath');
    } catch (e) {
      print('❌ Error exporting Excel: $e');
      rethrow;
    }
  }

  Future<void> exportPdf({
    String period = 'today',
    String? startDate,
    String? endDate,
    List<int>? outletIds,
  }) async {
    try {
      final Map<String, String> queryParams = {'period': period};

      if (startDate != null) queryParams['start_date'] = startDate;
      if (endDate != null) queryParams['end_date'] = endDate;

      if (outletIds != null && outletIds.isNotEmpty) {
        for (int i = 0; i < outletIds.length; i++) {
          queryParams['outlet_ids[$i]'] = outletIds[i].toString();
        }
      }

      final uri = Uri.parse(
        '${services.baseUrl}/owner/reports/sales/sales-report/export-pdf',
      ).replace(queryParameters: queryParams);

      print('🔍 Request URL: $uri');

      final response = await http.get(
        uri,
        headers: await services.getAuthHeaders(),
      );

      print('📡 Response Status: ${response.statusCode}');
      print('📦 Body Length: ${response.bodyBytes.length}');

      if (response.statusCode != 200) {
        throw Exception('Failed to export PDF: ${response.statusCode}');
      }

      // Generate filename
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final dateLabel =
          (startDate != null && endDate != null)
              ? '${startDate}_to_${endDate}'
              : period;
      final fileName = 'Owner_Sales_Report_${dateLabel}_$timestamp.pdf';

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

      print('✅ PDF exported to: $filePath');
    } catch (e) {
      print('❌ Error exporting PDF: $e');
      rethrow;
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
