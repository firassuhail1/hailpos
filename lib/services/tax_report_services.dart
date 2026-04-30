import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:pos/services/services.dart';

class TaxReportService {
  final MainServices services = MainServices();

  /// Get Tax Report
  Future<Map<String, dynamic>> getTaxReport({
    required int outletId,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      final headers = await services.getAuthHeaders();
      final dateFormat = DateFormat('yyyy-MM-dd');

      final uri = Uri.parse('${services.baseUrl}/owner/reports/tax').replace(
        queryParameters: {
          'outlet_id': outletId.toString(),
          'start_date': dateFormat.format(startDate),
          'end_date': dateFormat.format(endDate),
        },
      );

      final response = await http.get(uri, headers: headers);

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        if (jsonData['success'] == true) {
          return jsonData['data'];
        } else {
          throw Exception(jsonData['message'] ?? 'Failed to load tax report');
        }
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized. Please login again.');
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } catch (e) {
      print('huhu : $e');
      throw Exception('Failed to load tax report: $e');
    }
  }

  /// Get Tax Settings for Outlet
  Future<List<dynamic>> getTaxSettings({required String outletId}) async {
    try {
      final headers = await services.getAuthHeaders();

      final uri = Uri.parse(
        '${services.baseUrl}/tax-settings',
      ).replace(queryParameters: {'outlet_id': outletId});

      final response = await http.get(uri, headers: headers);

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        if (jsonData['success'] == true) {
          return jsonData['data'];
        } else {
          throw Exception(jsonData['message'] ?? 'Failed to load tax settings');
        }
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to load tax settings: $e');
    }
  }

  /// Export Tax Report
  Future<void> exportTaxReport({
    required BuildContext context,
    required String outletId,
    required DateTime startDate,
    required DateTime endDate,
    required String format, // 'pdf', 'excel', 'csv'
  }) async {
    try {
      final dateFormat = DateFormat('yyyy-MM-dd');

      final uri = Uri.parse('${services.baseUrl}/owner/reports/tax/export');

      final body = jsonEncode({
        'outlet_id': outletId,
        'start_date': dateFormat.format(startDate),
        'end_date': dateFormat.format(endDate),
        'format': format,
      });

      final response = await http.post(
        uri,
        headers: await services.getAuthHeaders(),
        body: body,
      );

      if (response.statusCode != 200) {
        final data = jsonDecode(response.body);
        throw Exception(data['message'] ?? 'Failed to export tax report');
      }

      // Generate filename
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final startDateStr = dateFormat.format(startDate);
      final endDateStr = dateFormat.format(endDate);
      String extension = format == 'excel' ? 'xlsx' : format;
      final fileName =
          'Tax_Report_${startDateStr}_to_${endDateStr}_$timestamp.$extension';

      // =======================
      // 🌐 WEB
      // =======================
      if (kIsWeb) {
        _downloadFileWeb(
          bytes: response.bodyBytes,
          fileName: fileName,
          mimeType: _getMimeType(extension),
        );

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('File berhasil diunduh: $fileName'),
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 3),
            ),
          );
        }
        return;
      }

      // =======================
      // 📱 MOBILE (Android/iOS)
      // =======================
      final hasPermission = await _requestStoragePermission();
      if (!hasPermission) {
        throw Exception('Storage permission denied');
      }

      final downloadPath = await _getDownloadPath();
      final filePath = '$downloadPath/$fileName';

      print('proses unduh');
      final file = File(filePath);
      await file.writeAsBytes(response.bodyBytes);

      print('keunduh');
      print('file path : $filePath');
      OpenFile.open(filePath);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('File berhasil diunduh: $fileName'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 5),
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
            content: Text('Gagal mengunduh laporan: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
          ),
        );
      }
      rethrow;
    }
  }

  /// Get MIME type based on file extension
  String _getMimeType(String extension) {
    switch (extension.toLowerCase()) {
      case 'pdf':
        return 'application/pdf';
      case 'xlsx':
        return 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';
      case 'csv':
        return 'text/csv';
      default:
        return 'application/octet-stream';
    }
  }

  /// Download file for Web platform
  void _downloadFileWeb({
    required Uint8List bytes,
    required String fileName,
    required String mimeType,
  }) {
    // Uncomment untuk web support
    /*
    final blob = html.Blob([bytes], mimeType);
    final url = html.Url.createObjectUrlFromBlob(blob);
    final anchor = html.AnchorElement(href: url)
      ..setAttribute('download', fileName)
      ..click();
    html.Url.revokeObjectUrl(url);
    */
  }

  /// Request storage permission for mobile
  Future<bool> _requestStoragePermission() async {
    if (Platform.isAndroid) {
      // Android 13+ (API 33+) doesn't need storage permission for Downloads
      final androidInfo = await DeviceInfoPlugin().androidInfo;
      if (androidInfo.version.sdkInt >= 33) {
        return true;
      }

      // For Android 12 and below
      var status = await Permission.storage.status;
      if (!status.isGranted) {
        status = await Permission.storage.request();
      }
      return status.isGranted;
    }

    // iOS doesn't need storage permission for app documents
    return true;
  }

  /// Get download path based on platform
  Future<String> _getDownloadPath() async {
    if (Platform.isAndroid) {
      // Use Downloads directory for Android
      return '/storage/emulated/0/Download';
    } else if (Platform.isIOS) {
      // Use app documents directory for iOS
      final directory = await getApplicationDocumentsDirectory();
      return directory.path;
    } else {
      // For other platforms
      final directory = await getApplicationDocumentsDirectory();
      return directory.path;
    }
  }

  /// Get Transaction Details with Pagination
  Future<Map<String, dynamic>> getTransactionDetails({
    required String outletId,
    required DateTime startDate,
    required DateTime endDate,
    int page = 1,
    int perPage = 20,
    String? search,
  }) async {
    try {
      final headers = await services.getAuthHeaders();
      final dateFormat = DateFormat('yyyy-MM-dd');

      final queryParams = {
        'outlet_id': outletId,
        'start_date': dateFormat.format(startDate),
        'end_date': dateFormat.format(endDate),
        'page': page.toString(),
        'per_page': perPage.toString(),
      };

      if (search != null && search.isNotEmpty) {
        queryParams['search'] = search;
      }

      final uri = Uri.parse(
        '${services.baseUrl}/owner/reports/tax/transactions',
      ).replace(queryParameters: queryParams);

      final response = await http.get(uri, headers: headers);

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        if (jsonData['success'] == true) {
          return jsonData['data'];
        } else {
          throw Exception(jsonData['message'] ?? 'Failed to load transactions');
        }
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to load transactions: $e');
    }
  }

  /// Get Single Transaction Detail
  Future<Map<String, dynamic>> getTransactionDetail({
    required String transactionId,
  }) async {
    try {
      final headers = await services.getAuthHeaders();

      final uri = Uri.parse('${services.baseUrl}/transactions/$transactionId');

      final response = await http.get(uri, headers: headers);

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        if (jsonData['success'] == true) {
          return jsonData['data'];
        } else {
          throw Exception(jsonData['message'] ?? 'Failed to load transaction');
        }
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to load transaction: $e');
    }
  }
}

// Models
class TaxReportData {
  final TenantInfo tenantInfo;
  final List<TaxSummary> taxSummary;
  final List<TransactionDetail> transactionDetails;
  final List<TaxTrend> taxTrends;
  final TaxStatistics statistics;
  final ReportPeriod period;

  TaxReportData({
    required this.tenantInfo,
    required this.taxSummary,
    required this.transactionDetails,
    required this.taxTrends,
    required this.statistics,
    required this.period,
  });

  factory TaxReportData.fromJson(Map<String, dynamic> json) {
    return TaxReportData(
      tenantInfo: TenantInfo.fromJson(json['tenant_info']),
      taxSummary:
          (json['tax_summary'] as List)
              .map((e) => TaxSummary.fromJson(e))
              .toList(),
      transactionDetails:
          (json['transaction_details'] as List)
              .map((e) => TransactionDetail.fromJson(e))
              .toList(),
      taxTrends:
          (json['tax_trends'] as List)
              .map((e) => TaxTrend.fromJson(e))
              .toList(),
      statistics: TaxStatistics.fromJson(json['statistics']),
      period: ReportPeriod.fromJson(json['period']),
    );
  }
}

class TenantInfo {
  final String storeName;
  final String storeCode;
  final String ownerName;
  final String npwp;
  final String address;
  final String city;
  final String province;
  final String postalCode;
  final String phone;
  final String email;

  TenantInfo({
    required this.storeName,
    required this.storeCode,
    required this.ownerName,
    required this.npwp,
    required this.address,
    required this.city,
    required this.province,
    required this.postalCode,
    required this.phone,
    required this.email,
  });

  factory TenantInfo.fromJson(Map<String, dynamic> json) {
    return TenantInfo(
      storeName: json['store_name'],
      storeCode: json['store_code'] ?? '',
      ownerName: json['owner_name'],
      npwp: json['npwp'],
      address: json['address'],
      city: json['city'],
      province: json['province'],
      postalCode: json['postal_code'],
      phone: json['phone'],
      email: json['email'],
    );
  }
}

class TaxSummary {
  final int? taxId;
  final String taxName;
  final double taxRate;
  final String? taxType;
  final double serviceChargeRate;
  final double taxableAmount;
  final double totalTaxCollected;
  final double totalServiceCharge;
  final int transactionCount;
  final double totalRevenueWithTax;
  final bool isActive;

  TaxSummary({
    this.taxId,
    required this.taxName,
    required this.taxRate,
    this.taxType,
    required this.serviceChargeRate,
    required this.taxableAmount,
    required this.totalTaxCollected,
    required this.totalServiceCharge,
    required this.transactionCount,
    required this.totalRevenueWithTax,
    required this.isActive,
  });

  factory TaxSummary.fromJson(Map<String, dynamic> json) {
    return TaxSummary(
      taxId: json['tax_id'],
      taxName: json['tax_name'],
      taxRate: (json['tax_rate'] as num).toDouble(),
      taxType: json['tax_type'],
      serviceChargeRate: (json['service_charge_rate'] as num).toDouble(),
      taxableAmount: (json['taxable_amount'] as num).toDouble(),
      totalTaxCollected: (json['total_tax_collected'] as num).toDouble(),
      totalServiceCharge: (json['total_service_charge'] as num).toDouble(),
      transactionCount: json['transaction_count'],
      totalRevenueWithTax: (json['total_revenue_with_tax'] as num).toDouble(),
      isActive: json['is_active'] ?? true,
    );
  }
}

class TransactionDetail {
  final int id;
  final String transactionCode;
  final DateTime date;
  final String dateFormatted;
  final String cashier;
  final String orderType;
  final int? queueNumber;
  final String? customerName;
  final String? tableNumber;
  final double subtotal;
  final double discount;
  final double taxAmount;
  final double serviceChargeAmount;
  final double totalAmount;
  final String paymentMethod;
  final List<TaxBreakdown> taxBreakdown;
  final List<TransactionItem> items;

  TransactionDetail({
    required this.id,
    required this.transactionCode,
    required this.date,
    required this.dateFormatted,
    required this.cashier,
    required this.orderType,
    this.queueNumber,
    this.customerName,
    this.tableNumber,
    required this.subtotal,
    required this.discount,
    required this.taxAmount,
    required this.serviceChargeAmount,
    required this.totalAmount,
    required this.paymentMethod,
    required this.taxBreakdown,
    required this.items,
  });

  factory TransactionDetail.fromJson(Map<String, dynamic> json) {
    return TransactionDetail(
      id: json['id'],
      transactionCode: json['transaction_code'],
      date: DateTime.parse(json['date']),
      dateFormatted: json['date_formatted'],
      cashier: json['cashier'],
      orderType: json['order_type'],
      queueNumber: json['queue_number'],
      customerName: json['customer_name'],
      tableNumber: json['table_number'],
      subtotal: (json['subtotal'] as num).toDouble(),
      discount: (json['discount'] as num).toDouble(),
      taxAmount: (json['tax_amount'] as num).toDouble(),
      serviceChargeAmount: (json['service_charge_amount'] as num).toDouble(),
      totalAmount: (json['total_amount'] as num).toDouble(),
      paymentMethod: json['payment_method'],
      taxBreakdown:
          (json['tax_breakdown'] as List)
              .map((e) => TaxBreakdown.fromJson(e))
              .toList(),
      items:
          (json['items'] as List)
              .map((e) => TransactionItem.fromJson(e))
              .toList(),
    );
  }
}

class TaxBreakdown {
  final double taxRate;
  final String? taxType;
  final double subtotal;
  final double taxAmount;
  final double serviceCharge;
  final int itemCount;

  TaxBreakdown({
    required this.taxRate,
    this.taxType,
    required this.subtotal,
    required this.taxAmount,
    required this.serviceCharge,
    required this.itemCount,
  });

  factory TaxBreakdown.fromJson(Map<String, dynamic> json) {
    return TaxBreakdown(
      taxRate: (json['tax_rate'] as num).toDouble(),
      taxType: json['tax_type'],
      subtotal: (json['subtotal'] as num).toDouble(),
      taxAmount: (json['tax_amount'] as num).toDouble(),
      serviceCharge: (json['service_charge'] as num).toDouble(),
      itemCount: json['item_count'],
    );
  }
}

class TransactionItem {
  final int id;
  final String productName;
  final String? variantName;
  final double quantity;
  final String unit;
  final double basePrice;
  final double sellingPrice;
  final double subtotal;
  final double taxRate;
  final String? taxType;
  final double taxAmount;
  final double serviceCharge;
  final double discountAmount;
  final double total;
  final bool isFreeItem;

  TransactionItem({
    required this.id,
    required this.productName,
    this.variantName,
    required this.quantity,
    required this.unit,
    required this.basePrice,
    required this.sellingPrice,
    required this.subtotal,
    required this.taxRate,
    this.taxType,
    required this.taxAmount,
    required this.serviceCharge,
    required this.discountAmount,
    required this.total,
    required this.isFreeItem,
  });

  factory TransactionItem.fromJson(Map<String, dynamic> json) {
    return TransactionItem(
      id: json['id'],
      productName: json['product_name'],
      variantName: json['variant_name'],
      quantity: (json['quantity'] as num).toDouble(),
      unit: json['unit'],
      basePrice: (json['base_price'] as num).toDouble(),
      sellingPrice: (json['selling_price'] as num).toDouble(),
      subtotal: (json['subtotal'] as num).toDouble(),
      taxRate: (json['tax_rate'] as num).toDouble(),
      taxType: json['tax_type'],
      taxAmount: (json['tax_amount'] as num).toDouble(),
      serviceCharge: (json['service_charge'] as num).toDouble(),
      discountAmount: (json['discount_amount'] as num).toDouble(),
      total: (json['total'] as num).toDouble(),
      isFreeItem: json['is_free_item'] ?? false,
    );
  }
}

class TaxTrend {
  final String date;
  final String dateFormatted;
  final double totalTax;
  final double totalServiceCharge;
  final double totalSubtotal;
  final int transactionCount;
  final List<TrendBreakdown> breakdown;

  TaxTrend({
    required this.date,
    required this.dateFormatted,
    required this.totalTax,
    required this.totalServiceCharge,
    required this.totalSubtotal,
    required this.transactionCount,
    required this.breakdown,
  });

  factory TaxTrend.fromJson(Map<String, dynamic> json) {
    return TaxTrend(
      date: json['date'],
      dateFormatted: json['date_formatted'],
      totalTax: (json['total_tax'] as num).toDouble(),
      totalServiceCharge: (json['total_service_charge'] as num).toDouble(),
      totalSubtotal: (json['total_subtotal'] as num).toDouble(),
      transactionCount: json['transaction_count'],
      breakdown:
          (json['breakdown'] as List)
              .map((e) => TrendBreakdown.fromJson(e))
              .toList(),
    );
  }
}

class TrendBreakdown {
  final double taxRate;
  final double totalTax;
  final double totalServiceCharge;
  final int transactionCount;

  TrendBreakdown({
    required this.taxRate,
    required this.totalTax,
    required this.totalServiceCharge,
    required this.transactionCount,
  });

  factory TrendBreakdown.fromJson(Map<String, dynamic> json) {
    return TrendBreakdown(
      taxRate: (json['tax_rate'] as num).toDouble(),
      totalTax: (json['total_tax'] as num).toDouble(),
      totalServiceCharge: (json['total_service_charge'] as num).toDouble(),
      transactionCount: json['transaction_count'],
    );
  }
}

class TaxStatistics {
  final int totalTransactions;
  final double totalRevenue;
  final double totalSubtotal;
  final double totalDiscount;
  final double totalTax;
  final double totalServiceCharge;
  final double taxPercentage;
  final double avgTaxPerTransaction;
  final double avgTransactionValue;

  TaxStatistics({
    required this.totalTransactions,
    required this.totalRevenue,
    required this.totalSubtotal,
    required this.totalDiscount,
    required this.totalTax,
    required this.totalServiceCharge,
    required this.taxPercentage,
    required this.avgTaxPerTransaction,
    required this.avgTransactionValue,
  });

  factory TaxStatistics.fromJson(Map<String, dynamic> json) {
    return TaxStatistics(
      totalTransactions: json['total_transactions'],
      totalRevenue: (json['total_revenue'] as num).toDouble(),
      totalSubtotal: (json['total_subtotal'] as num).toDouble(),
      totalDiscount: (json['total_discount'] as num).toDouble(),
      totalTax: (json['total_tax'] as num).toDouble(),
      totalServiceCharge: (json['total_service_charge'] as num).toDouble(),
      taxPercentage: (json['tax_percentage'] as num).toDouble(),
      avgTaxPerTransaction: (json['avg_tax_per_transaction'] as num).toDouble(),
      avgTransactionValue: (json['avg_transaction_value'] as num).toDouble(),
    );
  }
}

class ReportPeriod {
  final String start;
  final String end;
  final String startFormatted;
  final String endFormatted;

  ReportPeriod({
    required this.start,
    required this.end,
    required this.startFormatted,
    required this.endFormatted,
  });

  factory ReportPeriod.fromJson(Map<String, dynamic> json) {
    return ReportPeriod(
      start: json['start'],
      end: json['end'],
      startFormatted: json['start_formatted'],
      endFormatted: json['end_formatted'],
    );
  }
}
