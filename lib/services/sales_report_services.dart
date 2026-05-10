import 'dart:convert';
import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:drift/drift.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:pos/models/SalesReport.dart';
// import 'package:pos/services/cashier_session_services.dart';
// import 'package:pos/utils/download_file_web.dart';
import 'package:pos/utils/platform_helper.dart';
import '../models/TransactionSummary.dart';
import 'services.dart';
import 'package:pos/database/local_database.dart';

class SalesReportService {
  final MainServices services = MainServices();
  final db = localDb;

  // Helper method untuk get baseUrl
  String get baseUrl => services.baseUrl;

  // Get Dashboard Data
  Future<DashboardData> getDashboardData({
    required int outletId,
    String period = 'today',
    String? startDate,
    String? endDate,
  }) async {
    try {
      final outlet = await services.getOutlet();

      final queryParams = {
        'outlet_id': outlet?.id.toString(),
        'period': period,
        if (startDate != null) 'start_date': startDate,
        if (endDate != null) 'end_date': endDate,
      };

      final uri = Uri.parse(
        '$baseUrl/manager/reports/sales/dashboard',
      ).replace(queryParameters: queryParams);

      final response = await http.get(
        uri,
        headers: await services.getAuthHeaders(),
      );

      print(response.body);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success']) {
          // PERBAIKAN 1: Pastikan data yang di-parsing bukanlah null dan sesuai tipe
          if (data['data'] != null && data['data'] is Map<String, dynamic>) {
            return DashboardData.fromJson(data['data']);
          }

          // PERBAIKAN 2: Jika data['data'] null atau bukan Map, lemparkan exception.
          throw Exception('Invalid data structure received from API.');
        } else {
          // Jalur ini sudah benar (melempar exception jika success=false)
          throw Exception(data['message'] ?? 'Failed to load dashboard data');
        }
      } else {
        // Jalur ini sudah benar (melempar exception jika statusCode != 200)
        throw Exception('Server error: ${response.statusCode}');
      }
    } catch (e) {
      // Jalur ini sudah benar (melempar exception jika ada error lain)
      throw Exception('Failed to load dashboard data: $e');
    }
  }

  Future<SalesSummary> getSalesSummary({
    required int outletId,
    required String startDate,
    required String endDate,
  }) async {
    try {
      final outlet = await services.getOutlet();

      // 1. Siapkan Query Parameters
      final queryParams = {
        'outlet_id': outlet?.id.toString(), // Konversi int ke String
        'start_date': startDate,
        'end_date': endDate,
      };

      // 2. Buat URI
      final uri = Uri.parse(
        '$baseUrl/manager/reports/sales/summary',
      ).replace(queryParameters: queryParams);

      // 3. Lakukan permintaan HTTP GET
      final response = await http.get(
        uri,
        headers: await services.getAuthHeaders(),
      );

      // 4. Proses Respons
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['success']) {
          // Parsing data ke model SalesSummary.
          // Menggunakan 'data['data']' sesuai format API umum Laravel.
          return SalesSummary.fromJson(data['data']);
        } else {
          // Jika success: false
          throw Exception(
            data['message'] ?? 'Gagal memuat ringkasan penjualan.',
          );
        }
      } else {
        // Jika response.statusCode bukan 200
        throw Exception('Kesalahan Server: Status ${response.statusCode}');
      }
    } catch (e) {
      // Tangani semua jenis exception (termasuk jaringan dan parsing JSON)
      throw Exception('Gagal memuat data ringkasan penjualan: $e');
    }
  }

  Future<List<DailySales>> getDailySales({
    required int outletId,
    required String startDate,
    required String endDate,
  }) async {
    try {
      final outlet = await services.getOutlet();

      // 1. Siapkan Query Parameters
      final queryParams = {
        'outlet_id': outlet?.id.toString(),
        'start_date': startDate,
        'end_date': endDate,
      };

      // 2. Buat URI (URL lengkap dengan parameter)
      final uri = Uri.parse(
        '$baseUrl/manager/reports/sales/daily',
      ).replace(queryParameters: queryParams);

      // 3. Lakukan permintaan HTTP GET
      final response = await http.get(
        uri,
        // Asumsi services.getAuthHeaders() mengembalikan Future<Map<String, String>>
        headers: await services.getAuthHeaders(),
      );

      // 4. Proses Respons
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['success']) {
          // Asumsi: 'data['data']' adalah List<Map<String, dynamic>>
          final List<dynamic> dataList = data['data'];

          // Mapping JSON List menjadi List<DailySales>
          return dataList.map((json) => DailySales.fromJson(json)).toList();
        } else {
          // Jika success: false
          throw Exception(
            data['message'] ?? 'Gagal memuat data penjualan harian.',
          );
        }
      } else {
        // Jika response.statusCode bukan 200
        throw Exception('Kesalahan Server: Status ${response.statusCode}');
      }
    } catch (e) {
      // Tangani semua jenis exception (jaringan, parsing, dll.)
      throw Exception('Gagal memuat laporan penjualan harian: $e');
    }
  }

  // Get Hourly Sales
  Future<List<HourlySales>> getHourlySales({
    required int outletId,
    required String date,
  }) async {
    try {
      final outlet = await services.getOutlet();

      final queryParams = {'outlet_id': outlet?.id.toString(), 'date': date};

      final uri = Uri.parse(
        '$baseUrl/manager/reports/sales/hourly',
      ).replace(queryParameters: queryParams);

      final response = await http.get(
        uri,
        headers: await services.getAuthHeaders(),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success']) {
          final List<dynamic> dataList = data['data'];
          return dataList.map((json) => HourlySales.fromJson(json)).toList();
        } else {
          throw Exception(data['message'] ?? 'Failed to load hourly sales');
        }
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to load hourly sales: $e');
    }
  }

  // Get Sales by Payment Method
  Future<List<PaymentMethodSales>> getSalesByPayment({
    required int outletId,
    required String startDate,
    required String endDate,
  }) async {
    try {
      final outlet = await services.getOutlet();

      final queryParams = {
        'outlet_id': outlet?.id.toString(),
        'start_date': startDate,
        'end_date': endDate,
      };

      final uri = Uri.parse(
        '$baseUrl/manager/reports/sales/by-payment',
      ).replace(queryParameters: queryParams);

      final response = await http.get(
        uri,
        headers: await services.getAuthHeaders(),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success']) {
          final List<dynamic> dataList = data['data'];
          return dataList
              .map((json) => PaymentMethodSales.fromJson(json))
              .toList();
        } else {
          throw Exception(data['message'] ?? 'Failed to load payment sales');
        }
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to load sales by payment: $e');
    }
  }

  // Get Sales by Category
  Future<List<CategorySales>> getSalesByCategory({
    required int outletId,
    required String startDate,
    required String endDate,
  }) async {
    try {
      final outlet = await services.getOutlet();

      final queryParams = {
        'outlet_id': outlet?.id.toString(),
        'start_date': startDate,
        'end_date': endDate,
      };

      final uri = Uri.parse(
        '$baseUrl/manager/reports/sales/by-category',
      ).replace(queryParameters: queryParams);

      final response = await http.get(
        uri,
        headers: await services.getAuthHeaders(),
      );

      print(response.body);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success']) {
          final List<dynamic> dataList = data['data'];
          return dataList.map((json) => CategorySales.fromJson(json)).toList();
        } else {
          throw Exception(data['message'] ?? 'Failed to load category sales');
        }
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to load sales by category: $e');
    }
  }

  // Get Sales by Cashier
  Future<List<CashierSales>> getSalesByCashier({
    required int outletId,
    required String startDate,
    required String endDate,
  }) async {
    try {
      final outlet = await services.getOutlet();

      final queryParams = {
        'outlet_id': outlet?.id.toString(),
        'start_date': startDate,
        'end_date': endDate,
      };

      final uri = Uri.parse(
        '$baseUrl/manager/reports/sales/by-cashier',
      ).replace(queryParameters: queryParams);

      final response = await http.get(
        uri,
        headers: await services.getAuthHeaders(),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success']) {
          final List<dynamic> dataList = data['data'];
          return dataList.map((json) => CashierSales.fromJson(json)).toList();
        } else {
          throw Exception(data['message'] ?? 'Failed to load cashier sales');
        }
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to load sales by cashier: $e');
    }
  }

  // Get Top Products
  Future<List<TopProduct>> getTopProducts({
    required int outletId,
    required String startDate,
    required String endDate,
    int limit = 10,
    String sortBy = 'revenue',
  }) async {
    try {
      final outlet = await services.getOutlet();

      final queryParams = {
        'outlet_id': outlet?.id.toString(),
        'start_date': startDate,
        'end_date': endDate,
        'limit': limit.toString(),
        'sort_by': sortBy,
      };

      final uri = Uri.parse(
        '$baseUrl/manager/reports/sales/top-products',
      ).replace(queryParameters: queryParams);

      final response = await http.get(
        uri,
        headers: await services.getAuthHeaders(),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success']) {
          final List<dynamic> dataList = data['data'];
          return dataList.map((json) => TopProduct.fromJson(json)).toList();
        } else {
          throw Exception(data['message'] ?? 'Failed to load top products');
        }
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to load top products: $e');
    }
  }

  // Get Slow Moving Products
  Future<List<SlowMovingProduct>> getSlowMovingProducts({
    required int outletId,
    int days = 30,
    int limit = 20,
  }) async {
    try {
      final outlet = await services.getOutlet();

      final queryParams = {
        'outlet_id': outlet?.id.toString(),
        'days': days.toString(),
        'limit': limit.toString(),
      };

      final uri = Uri.parse(
        '$baseUrl/manager/reports/sales/slow-moving',
      ).replace(queryParameters: queryParams);

      final response = await http.get(
        uri,
        headers: await services.getAuthHeaders(),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success']) {
          final List<dynamic> dataList = data['data'];
          return dataList
              .map((json) => SlowMovingProduct.fromJson(json))
              .toList();
        } else {
          throw Exception(
            data['message'] ?? 'Failed to load slow moving products',
          );
        }
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to load slow moving products: $e');
    }
  }

  // Get Transaction List
  Future<TransactionListResponse> getTransactionList({
    String? startDate,
    String? endDate,
    String? status,
    String? paymentMethod,
    String? search,
    int perPage = 20,
    int page = 1,
  }) async {
    final outlet = await services.getOutlet();

    try {
      final queryParams = {
        'outlet_id': outlet?.id.toString(),
        if (startDate != null) 'start_date': startDate,
        if (endDate != null) 'end_date': endDate,
        if (status != null) 'status': status,
        if (paymentMethod != null) 'payment_method': paymentMethod,
        if (search != null) 'search': search,
        'per_page': perPage.toString(),
        'page': page.toString(),
      };

      final uri = Uri.parse(
        '$baseUrl/manager/reports/sales/transactions',
      ).replace(queryParameters: queryParams);

      final response = await http.get(
        uri,
        headers: await services.getAuthHeaders(),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success']) {
          TransactionListResponse transactionListResponse =
              TransactionListResponse.fromJson(data['data']);

          return transactionListResponse;
        } else {
          throw Exception(data['message'] ?? 'Failed to load transactions');
        }
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } catch (e) {
      print(e);
      throw Exception('Failed to load transaction list: $e');
    }
  }

  Future<TransactionListResponse> getCashierTransactionList({
    int? outletId,
    String? startDate,
    String? endDate,
    String? status,
    String? paymentMethod,
    String? search,
    int perPage = 20,
    int page = 1,
    int? cashierSessionId,
    String? cashierSessionLocalId,
    String type = 'cashier_transactions',
  }) async {
    final outlet = await services.getOutlet();
    final user = await services.getUser();
    int? outlet_id = outlet?.id ?? outletId;

    if (outlet_id == null) throw Exception('Outlet data not found');

    try {
      // ✅ Ambil serverId dari lokal sebelum hit server
      int? serverSessionId = cashierSessionId;

      if (cashierSessionLocalId != null && cashierSessionLocalId.isNotEmpty) {
        final localSession =
            await (db.select(db.cashierSessionLocal)..where(
              (t) => t.localId.equals(cashierSessionLocalId),
            )).getSingleOrNull();

        print('DEBUG localSession serverId: ${localSession?.serverId}');

        if (localSession?.serverId != null) {
          serverSessionId = localSession!.serverId;
        } else {
          // Tidak punya serverId → langsung fallback ke lokal
          throw SocketException('Tidak ada serverId, gunakan data lokal');
        }
      }

      final queryParams = {
        'outlet_id': outlet_id.toString(),
        if (user != null) 'user_id': user.id.toString(),
        if (cashierSessionId != null)
          'cashier_session_id': serverSessionId.toString(),
        if (startDate != null) 'start_date': startDate,
        if (endDate != null) 'end_date': endDate,
        if (status != null) 'status': status,
        if (paymentMethod != null) 'payment_method': paymentMethod,
        if (search != null) 'search': search,
        'per_page': perPage.toString(),
        'page': page.toString(),
        'type': type,
      };

      final uri = Uri.parse(
        '$baseUrl/cashier/reports/sales/transactions',
      ).replace(queryParameters: queryParams);

      final response = await http.get(
        uri,
        headers: await services.getAuthHeaders(),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        final combinedData = {
          'data': data['data']['data'],
          'pagination': data['data']['pagination'],
          'summary': data['summary'],
        };

        if (data['success']) {
          return TransactionListResponse.fromJson(combinedData);
        }
        throw Exception(data['message'] ?? 'Failed to load transactions');
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } on SocketException {
      print("🔌 Offline (SocketException): Fetching from Drift...");
    }

    // ============================================================
    // JALUR OFFLINE
    // ============================================================
    print('cashier session local id : $cashierSessionLocalId');

    DateTime? start = startDate != null ? DateTime.tryParse(startDate) : null;
    DateTime? end =
        endDate != null
            ? DateTime.tryParse(endDate)?.add(const Duration(days: 1))
            : null;

    final driftQuery = db.select(db.transactionsLocal)..where((t) {
      var expression = t.outletId.equals(outlet_id);
      if (start != null)
        expression = expression & t.createdAt.isBiggerOrEqualValue(start);
      if (end != null)
        expression = expression & t.createdAt.isSmallerThanValue(end);
      if (status != null) {
        expression = expression & t.status.equals(status);
      } else {
        expression = expression & t.status.isNotIn(['cancelled', 'expired']);
      }
      if (paymentMethod != null)
        expression = expression & t.paymentMethod.equals(paymentMethod);
      if (cashierSessionLocalId != null)
        expression =
            expression & t.cashierSessionLocalId.equals(cashierSessionLocalId);
      return expression;
    });

    driftQuery.orderBy([(t) => OrderingTerm.desc(t.createdAt)]);
    driftQuery.limit(perPage, offset: (page - 1) * perPage);

    final localTrxs = await driftQuery.get();

    print(
      '🔍 Query lokal: cashierSessionLocalId=$cashierSessionLocalId, outletId=$outlet_id',
    );
    print('📊 Hasil query lokal: ${localTrxs.length} transaksi');

    // ✅ FIX: Jika lokal kosong, fallback ke server
    if (localTrxs.isEmpty) {
      print('📭 Data lokal kosong, coba fallback ke server...');
      bool hasInternet = await InternetConnection().hasInternetAccess;
      if (hasInternet) {
        print('🌐 Ada internet, retry ke server...');
        try {
          final queryParams = {
            'outlet_id': outlet_id.toString(),
            if (user != null) 'user_id': user.id.toString(),
            if (cashierSessionId != null)
              'cashier_session_id': cashierSessionId.toString(),
            if (startDate != null) 'start_date': startDate,
            if (endDate != null) 'end_date': endDate,
            if (status != null) 'status': status,
            if (paymentMethod != null) 'payment_method': paymentMethod,
            if (search != null) 'search': search,
            'per_page': perPage.toString(),
            'page': page.toString(),
            'type': type,
          };

          final uri = Uri.parse(
            '$baseUrl/cashier/reports/sales/transactions',
          ).replace(queryParameters: queryParams);

          final response = await http.get(
            uri,
            headers: await services.getAuthHeaders(),
          );

          if (response.statusCode == 200) {
            final data = jsonDecode(response.body);
            if (data['success']) {
              print('✅ Fallback ke server berhasil.');
              final combinedData = {
                'data': data['data']['data'],
                'pagination': data['data']['pagination'],
                'summary': data['summary'],
              };
              return TransactionListResponse.fromJson(combinedData);
            }
          }
        } catch (e) {
          print('⚠️ Fallback ke server gagal: $e');
        }
      }
    }

    // Jahit hasil — termasuk data refund dari lokal
    List<Map<String, dynamic>> mappedResults = [];

    for (var trx in localTrxs) {
      final items =
          await (db.select(db.transactionItemsLocal)..where(
            (it) => it.transactionCode.equals(trx.transactionCode),
          )).get();

      final outletData =
          await (db.select(db.outletsLocal)
            ..where((o) => o.id.equals(trx.outletId))).getSingleOrNull();

      final refunds =
          await (db.select(db.refundsLocal)..where(
            (r) =>
                r.transactionCode.equals(trx.transactionCode) &
                r.status.isIn(['approved', 'completed']),
          )).get();

      final double totalRefundAmount = refunds.fold(
        0.0,
        (sum, r) => sum + r.totalRefundAmount,
      );

      final double netTotalAmount = trx.totalAmount - totalRefundAmount;

      double totalRefundCost = 0.0;
      for (var refund in refunds) {
        final refundItems =
            await (db.select(db.refundItemsLocal)
              ..where((ri) => ri.refundLocalId.equals(refund.id))).get();

        for (var ri in refundItems) {
          totalRefundCost += ri.refundQuantity * ri.costPricePerUnit;
        }
      }

      final double netGrossProfit =
          (trx.totalAmount - trx.totalCost) -
          (totalRefundAmount - totalRefundCost);

      mappedResults.add({
        'id': trx.id,
        'transaction_code': trx.transactionCode,
        'cashier_name': user?.name ?? "Kasir Lokal",
        'total_amount': netTotalAmount < 0 ? 0.0 : netTotalAmount,
        'gross_profit': netGrossProfit < 0 ? 0.0 : netGrossProfit,
        'payment_method': trx.paymentMethod,
        'status': trx.status,
        'created_at': trx.createdAt.toIso8601String(),
        'outlet': outletData?.toJson() ?? {},
        'items': items.map((i) => i.toJson()).toList(),
      });
    }

    // Hitung total count untuk pagination
    Expression<bool> countExpr = db.transactionsLocal.outletId.equals(
      outlet_id,
    );
    if (start != null)
      countExpr =
          countExpr &
          db.transactionsLocal.createdAt.isBiggerOrEqualValue(start);
    if (end != null)
      countExpr =
          countExpr & db.transactionsLocal.createdAt.isSmallerThanValue(end);
    if (status != null) {
      countExpr = countExpr & db.transactionsLocal.status.equals(status);
    } else {
      countExpr =
          countExpr &
          db.transactionsLocal.status.isNotIn(['cancelled', 'expired']);
    }
    if (paymentMethod != null)
      countExpr =
          countExpr & db.transactionsLocal.paymentMethod.equals(paymentMethod);
    if (cashierSessionLocalId != null)
      countExpr =
          countExpr &
          db.transactionsLocal.cashierSessionLocalId.equals(
            cashierSessionLocalId,
          );

    final totalCountQuery =
        db.selectOnly(db.transactionsLocal)
          ..addColumns([db.transactionsLocal.id.count()])
          ..where(countExpr);

    final totalCount =
        await totalCountQuery
            .map((row) => row.read(db.transactionsLocal.id.count())!)
            .getSingle();

    final lastPage = totalCount == 0 ? 1 : (totalCount / perPage).ceil();

    final summaryQuery = db.select(db.transactionsLocal)..where((t) {
      var expression = t.outletId.equals(outlet_id);
      if (start != null)
        expression = expression & t.createdAt.isBiggerOrEqualValue(start);
      if (end != null)
        expression = expression & t.createdAt.isSmallerThanValue(end);
      if (status != null) {
        expression = expression & t.status.equals(status);
      } else {
        expression = expression & t.status.isNotIn(['cancelled', 'expired']);
      }
      if (paymentMethod != null)
        expression = expression & t.paymentMethod.equals(paymentMethod);
      if (cashierSessionLocalId != null)
        expression =
            expression & t.cashierSessionLocalId.equals(cashierSessionLocalId);
      return expression;
    });

    final allTrxs = await summaryQuery.get();

    final int totalTransactions = allTrxs.length;
    final int completedCount =
        allTrxs.where((t) => t.status == 'completed').length;
    final int cancelledCount =
        allTrxs.where((t) => t.status == 'cancelled').length;
    final int pendingCount = allTrxs.where((t) => t.status == 'pending').length;

    double totalSales = 0.0;
    double totalProfit = 0.0;

    for (var trx in allTrxs.where((t) => t.status == 'completed')) {
      final refunds =
          await (db.select(db.refundsLocal)..where(
            (r) =>
                r.transactionCode.equals(trx.transactionCode) &
                r.status.isIn(['approved', 'completed']),
          )).get();

      final double refundAmount = refunds.fold(
        0.0,
        (sum, r) => sum + r.totalRefundAmount,
      );

      totalSales += (trx.totalAmount - refundAmount).clamp(
        0.0,
        double.infinity,
      );
      totalProfit += ((trx.totalAmount - trx.totalCost) - refundAmount).clamp(
        0.0,
        double.infinity,
      );
    }

    final double avgTransaction =
        completedCount > 0 ? totalSales / completedCount : 0.0;
    final double cancellationRate =
        totalTransactions > 0
            ? (cancelledCount / totalTransactions) * 100
            : 0.0;

    return TransactionListResponse(
      data:
          mappedResults.map((json) => TransactionItem.fromJson(json)).toList(),
      pagination: PaginationInfo(
        total: totalCount,
        perPage: perPage,
        currentPage: page,
        lastPage: lastPage,
      ),
      summary: TransactionSummary(
        totalTransactions: totalTransactions,
        completedCount: completedCount,
        cancelledCount: cancelledCount,
        pendingCount: pendingCount,
        totalSales: totalSales,
        totalProfit: totalProfit,
        avgTransaction: avgTransaction,
        cancellationRate: cancellationRate,
      ),
    );
  }

  // Get Transaction Detail
  Future<TransactionDetail> getTransactionDetail(
    dynamic transactionId, {
    String? transactionCode,
  }) async {
    final user = await services.getUser();
    final outlet = await services.getOutlet();

    try {
      final uri = Uri.parse(
        '$baseUrl/manager/reports/sales/transactions/$transactionId',
      );
      final response = await http.get(
        uri,
        headers: await services.getAuthHeaders(),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success']) return TransactionDetail.fromJson(data['data']);
      }
      throw Exception('Server error: ${response.statusCode}');
    } on SocketException {
      print("🔌 Offline (SocketException): fallback to local...");
    } catch (e) {
      print("🔌 Fallback to local: $e");
    }

    // ============================================================
    // JALUR OFFLINE
    // ============================================================
    final trx =
        await (db.select(db.transactionsLocal)..where((t) {
          if (transactionCode != null)
            return t.transactionCode.equals(transactionCode);
          return t.id.equals(int.tryParse(transactionId.toString()) ?? 0);
        })).getSingleOrNull();

    if (trx == null) throw Exception("Transaksi tidak ditemukan di lokal.");

    // ✅ FIX: Baca items dari itemsJson, bukan dari transactionItemsLocal yang kosong
    final List<dynamic> rawItems = jsonDecode(trx.itemsJson);
    print('📦 Items dari itemsJson: ${rawItems.length} item(s)');

    // Ambil semua refund untuk transaksi ini (approved/completed)
    final localRefunds =
        await (db.select(db.refundsLocal)..where(
          (r) =>
              r.transactionCode.equals(trx.transactionCode) &
              r.status.isIn(['approved', 'completed']),
        )).get();

    final double totalRefundAmount = localRefunds.fold(
      0.0,
      (sum, r) => sum + r.totalRefundAmount,
    );

    // ============================================================
    // Bangun map: "productName__variantName" → list refund_items
    // ============================================================
    final Map<String, List<Map<String, dynamic>>> refundItemsByKey = {};

    for (var refund in localRefunds) {
      final refundItems =
          await (db.select(db.refundItemsLocal)
            ..where((ri) => ri.refundLocalId.equals(refund.id))).get();

      for (var ri in refundItems) {
        final key = '${ri.productName}__${ri.variantName ?? ''}';
        refundItemsByKey.putIfAbsent(key, () => []);

        refundItemsByKey[key]!.add({
          'id': ri.serverId ?? ri.id,
          'refund_id': refund.serverId ?? refund.id,
          'transaction_item_id': ri.transactionItemId,
          'product_name': ri.productName,
          'variant_name': ri.variantName,
          'outlet_id': outlet?.id,
          'subtotal_refund': refund.subtotalRefund,
          'tax_refund': refund.taxRefund,
          'service_charge_refund': refund.serviceChargeRefund,
          'total_refund_amount': refund.totalRefundAmount,
          'original_payment_method': refund.originalPaymentMethod,
          'refund_payment_method': refund.refundPaymentMethod,
          'restock_inventory': refund.restockInventory,
          'reason': refund.reason ?? '',
          'status': refund.status,
          'rejection_reason': refund.rejectionReason ?? '',
          'approved_at': refund.approvedAt?.toIso8601String() ?? '',
          'completed_at': refund.completedAt?.toIso8601String() ?? '',
          'refund_quantity': ri.refundQuantity,
          'original_quantity': ri.originalQuantity,
          'price_per_unit': ri.pricePerUnit,
          'subtotal': ri.subtotal,
          'created_at': refund.createdAt.toIso8601String(),
          'updated_at': refund.updatedAt.toIso8601String(),
          'refund': {
            'id': refund.serverId ?? refund.id,
            'refund_code': refund.refundCode,
            'transaction_id': transactionId,
            'transaction_code': refund.transactionCode,
            'outlet_id': outlet?.id,
            'cashier_session_id': refund.cashierSessionId,
            'requested_by_user_id': refund.requestedByUserId,
            'refund_type': refund.refundType,
            'subtotal_refund': refund.subtotalRefund,
            'total_refund_amount': refund.totalRefundAmount,
            'original_payment_method': refund.originalPaymentMethod,
            'refund_payment_method': refund.refundPaymentMethod,
            'status': refund.status,
            'reason': refund.reason,
            'created_at': refund.createdAt.toIso8601String(),
            'updated_at': refund.updatedAt.toIso8601String(),
          },
        });
      }
    }

    // Bangun list 'refunds'
    final List<Map<String, dynamic>> refundsList = [];
    for (var refund in localRefunds) {
      final refundItems =
          await (db.select(db.refundItemsLocal)
            ..where((ri) => ri.refundLocalId.equals(refund.id))).get();

      refundsList.add({
        'id': refund.serverId ?? refund.id,
        'refund_code': refund.refundCode,
        'transaction_id': transactionId,
        'transaction_code': refund.transactionCode,
        'outlet_id': outlet?.id,
        'cashier_session_id': refund.cashierSessionId,
        'requested_by_user_id': refund.requestedByUserId,
        'refund_type': refund.refundType,
        'subtotal_refund': refund.subtotalRefund,
        'tax_refund': refund.taxRefund,
        'service_charge_refund': refund.serviceChargeRefund,
        'total_refund_amount': refund.totalRefundAmount,
        'original_payment_method': refund.originalPaymentMethod,
        'refund_payment_method': refund.refundPaymentMethod,
        'restock_inventory': refund.restockInventory,
        'reason': refund.reason ?? '',
        'status': refund.status,
        'rejection_reason': refund.rejectionReason ?? '',
        'approved_at': refund.approvedAt?.toIso8601String() ?? '',
        'completed_at': refund.completedAt?.toIso8601String() ?? '',
        'created_at': refund.createdAt.toIso8601String(),
        'updated_at': refund.updatedAt.toIso8601String(),
        'items':
            refundItems
                .map(
                  (ri) => {
                    'id': ri.serverId ?? ri.id,
                    'refund_id': refund.serverId ?? refund.id,
                    'transaction_item_id': ri.transactionItemId,
                    'product_name': ri.productName,
                    'variant_name': ri.variantName ?? '',
                    'refund_quantity': ri.refundQuantity,
                    'original_quantity': ri.originalQuantity,
                    'price_per_unit': ri.pricePerUnit,
                    'subtotal': ri.subtotal,
                    'created_at': ri.createdAt.toIso8601String(),
                    'updated_at': ri.updatedAt.toIso8601String(),
                    'refund': {
                      'id': refund.serverId ?? refund.id,
                      'refund_code': refund.refundCode,
                      'transaction_id': transactionId,
                      'outlet_id': outlet?.id,
                      'cashier_session_id': refund.cashierSessionId,
                      'requested_by_user_id': refund.requestedByUserId,
                      'transaction_code': refund.transactionCode,
                      'refund_type': refund.refundType,
                      'subtotal_refund': refund.subtotalRefund,
                      'tax_refund': refund.taxRefund,
                      'service_charge_refund': refund.serviceChargeRefund,
                      'restock_inventory': refund.restockInventory,
                      'reason': refund.reason ?? '',
                      'status': refund.status,
                      'rejection_reason': refund.rejectionReason ?? '',
                      'approved_at': refund.approvedAt?.toIso8601String() ?? '',
                      'completed_at':
                          refund.completedAt?.toIso8601String() ?? '',
                      'total_refund_amount': refund.totalRefundAmount,
                      'original_payment_method': refund.originalPaymentMethod,
                      'refund_payment_method': refund.refundPaymentMethod,
                      'created_at': refund.createdAt.toIso8601String(),
                      'updated_at': refund.updatedAt.toIso8601String(),
                    },
                  },
                )
                .toList(),
      });
    }

    // Net values
    final double netTotalAmount = (trx.totalAmount - totalRefundAmount).clamp(
      0.0,
      double.infinity,
    );
    final double netTotalCost = trx.totalCost;
    final double netGrossProfit = (netTotalAmount - netTotalCost).clamp(
      0.0,
      double.infinity,
    );
    final double profitMargin =
        netTotalAmount > 0 ? (netGrossProfit / netTotalAmount) * 100 : 0.0;

    // ✅ FIX: Build items dari rawItems (itemsJson), bukan dari transactionItemsLocal
    final List<Map<String, dynamic>> itemsForDetail =
        rawItems.map((item) {
          final key = '${item['product_name']}__${item['variant_name'] ?? ''}';
          return {
            'product_name': item['product_name'],
            'variant_name': item['variant_name'],
            'sku': item['sku'],
            'quantity': item['quantity'],
            'unit_of_measure': item['unit_of_measure'] ?? 'pcs',
            'selling_price': item['selling_price'],
            'cost_price': item['cost_price'] ?? 0,
            'subtotal': item['subtotal'],
            'discount_amount': item['discount_amount'] ?? 0.0,
            'promo_discount_amount': item['promo_discount_amount'] ?? 0.0,
            'promotion': null,
            'refund_items': refundItemsByKey[key] ?? [],
          };
        }).toList();

    return TransactionDetail.fromJson({
      ...trx.toJson(),
      'id': trx.id,
      'transaction_code': trx.transactionCode,
      'cashier_name': user?.name ?? 'Kasir Lokal',
      'order_type': trx.orderType,
      'subtotal': trx.subtotal,
      'discount': trx.discount,
      'tax': trx.taxAmount,
      'total_amount': netTotalAmount,
      'total_cost': netTotalCost,
      'gross_profit': netGrossProfit,
      'profit_margin': profitMargin,
      'payment_method': trx.paymentMethod,
      'amount_paid': trx.amountPaid,
      'change_amount': trx.changeAmount,
      'status': trx.status,
      'notes': trx.notes,
      'total_refund_amount': totalRefundAmount,
      'created_at': trx.createdAt.toIso8601String(),
      'refunds': refundsList,
      // ✅ FIX: Gunakan itemsForDetail dari itemsJson
      'items': itemsForDetail,
    });
  }

  // Compare with Target
  Future<TargetComparison> compareWithTarget({
    required int outletId,
    required int year,
    required int month,
  }) async {
    try {
      final outlet = await services.getOutlet();

      final queryParams = {
        'outlet_id': outlet?.id.toString(),
        'year': year.toString(),
        'month': month.toString(),
      };

      final uri = Uri.parse(
        '$baseUrl/manager/reports/sales/vs-target',
      ).replace(queryParameters: queryParams);

      final response = await http.get(
        uri,
        headers: await services.getAuthHeaders(),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success']) {
          return TargetComparison.fromJson(data['data']);
        } else {
          throw Exception(
            data['message'] ?? 'Failed to load target comparison',
          );
        }
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to load target comparison: $e');
    }
  }

  // Export Report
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

      final uri = Uri.parse('$baseUrl/manager/reports/sales/export');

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

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('File berhasil diunduh'),
              backgroundColor: Colors.green,
            ),
          );
        }
        return;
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

  // ✅ Helper untuk filter status di offline
  // Expression<bool> _buildStatusFilter(
  //   $TransactionsLocalTable t,
  //   String? status,
  // ) {
  //   if (status != null) return t.status.equals(status);
  //   return t.status.isNotIn(['cancelled', 'expired']);
  // }
}
