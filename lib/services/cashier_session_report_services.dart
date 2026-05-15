import 'dart:convert';
import 'package:drift/drift.dart';
import 'package:http/http.dart' as http;
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:pos/models/CashierSession.dart';
import 'package:pos/models/CashierSessionReport.dart';
import 'package:pos/models/PaginationMeta.dart';
import 'package:pos/models/User.dart';
import 'package:pos/services/services.dart';
import 'package:pos/database/local_database.dart';

class CashierSessionReportService {
  final MainServices services = MainServices();
  final db = localDb;

  /// Get cashier sessions report with pagination and filters
  ///
  /// [outletId] - ID outlet (required)
  /// [startDate] - Tanggal mulai filter (format: yyyy-MM-dd)
  /// [endDate] - Tanggal akhir filter (format: yyyy-MM-dd)
  /// [page] - Halaman yang diminta (default: 1)
  /// [perPage] - Jumlah item per halaman (default: 20)
  // Future<CashierSessionReportResponse> getCashierSessions({
  //   required int outletId,
  //   String? startDate,
  //   String? endDate,
  //   int page = 1,
  //   int perPage = 20,
  // }) async {
  //   try {
  //     // Build query parameters
  //     final queryParams = {
  //       'outlet_id': outletId.toString(),
  //       'page': page.toString(),
  //       'per_page': perPage.toString(),
  //     };

  //     if (startDate != null && startDate.isNotEmpty) {
  //       queryParams['start_date'] = startDate;
  //     }

  //     if (endDate != null && endDate.isNotEmpty) {
  //       queryParams['end_date'] = endDate;
  //     }

  //     final uri = Uri.parse(
  //       '${services.baseUrl}/cashier-sessions/report',
  //     ).replace(queryParameters: queryParams);

  //     final headers = await services.getAuthHeaders();
  //     final response = await http.get(uri, headers: headers);

  //     if (response.statusCode == 200) {
  //       final jsonData = json.decode(response.body);
  //       return CashierSessionReportResponse.fromJson(jsonData);
  //     } else if (response.statusCode == 401) {
  //       throw Exception('Unauthorized. Please login again.');
  //     } else {
  //       final errorData = json.decode(response.body);
  //       throw Exception(
  //         errorData['message'] ?? 'Failed to fetch cashier sessions',
  //       );
  //     }
  //   } catch (e) {
  //     throw Exception('Error: $e');
  //   }
  // }

  // Future<CashierSessionReportResponse> getCashierSessions({
  //   required int outletId,
  //   String? startDate,
  //   String? endDate,
  //   int page = 1,
  //   int perPage = 20,
  // }) async {
  //   final user = await services.getUser();

  //   try {
  //     // 1. Coba ambil dari API Server
  //     final queryParams = {
  //       'outlet_id': outletId.toString(),
  //       'page': page.toString(),
  //       'per_page': perPage.toString(),
  //       if (startDate != null) 'start_date': startDate,
  //       if (endDate != null) 'end_date': endDate,
  //     };

  //     final uri = Uri.parse(
  //       '${services.baseUrl}/cashier-sessions/report',
  //     ).replace(queryParameters: queryParams);

  //     final response = await http.get(
  //       uri,
  //       headers: await services.getAuthHeaders(),
  //     );

  //     if (response.statusCode == 200) {
  //       final jsonData = json.decode(response.body);
  //       // Anda bisa melakukan merging di sini jika ingin data lokal yang belum sinkron masuk ke laporan
  //       return CashierSessionReportResponse.fromJson(jsonData);
  //     } else {
  //       throw Exception('Server returned ${response.statusCode}');
  //     }
  //   } catch (e) {
  //     print("Offline Mode Report: $e");

  //     // 2. FALLBACK OFFLINE: Ambil dari Drift
  //     // Kita perlu mem-parsing String date menjadi DateTime untuk filter Drift
  //     DateTime? start;
  //     DateTime? end;
  //     if (startDate != null) start = DateTime.tryParse(startDate);
  //     if (endDate != null)
  //       end = DateTime.tryParse(
  //         endDate,
  //       )?.add(const Duration(days: 1)); // Sampai akhir hari

  //     final query =
  //         db.select(db.cashierSessionLocal)
  //           ..where((t) {
  //             // Mulai dengan filter outlet
  //             var expression = t.outletId.equals(outletId);

  //             // Tambahkan filter startDate jika ada
  //             if (start != null) {
  //               // Gunakan operator >=
  //               expression =
  //                   expression & t.shiftStartTime.isBiggerOrEqualValue(start);
  //             }

  //             // Tambahkan filter endDate jika ada
  //             if (end != null) {
  //               // Gunakan operator <
  //               expression =
  //                   expression & t.shiftStartTime.isSmallerThanValue(end);
  //             }

  //             return expression;
  //           })
  //           ..orderBy([(t) => OrderingTerm.desc(t.shiftStartTime)])
  //           ..limit(perPage, offset: (page - 1) * perPage);

  //     final localSessions = await query.get();

  //     // Mapping data lokal menggunakan helper async yang sudah Anda buat
  //     final mappedData = await Future.wait(
  //       localSessions.map((e) => _mapLocalToModelJson(e, user)),
  //     );

  //     // 3. Bungkus ke dalam class Response Report Anda
  //     return CashierSessionReportResponse(
  //       success: true,
  //       message: "Data ditampilkan dari penyimpanan lokal",
  //       data:
  //           mappedData
  //               .map((json) => CashierSessionItem.fromJson(json))
  //               .toList(),

  //       // meta: {
  //       //   'current_page': page,
  //       //   'last_page': 1,
  //       //   'per_page': perPage,
  //       //   'total': mappedData.length,
  //       // },
  //       pagination: PaginationMeta(
  //         currentPage: page,
  //         lastPage: 1,
  //         perPage: perPage,
  //         total: mappedData.length,
  //       ),
  //     );
  //   }
  // }

  Future<CashierSessionReportResponse> getCashierSessions({
    required int outletId,
    String? startDate,
    String? endDate,
    int page = 1,
    int perPage = 20,
  }) async {
    final queryParams = {
      'outlet_id': outletId.toString(),
      'page': page.toString(),
      'per_page': perPage.toString(),
      if (startDate != null) 'start_date': startDate,
      if (endDate != null) 'end_date': endDate,
    };

    final uri = Uri.parse(
      '${services.baseUrl}/cashier-sessions/report',
    ).replace(queryParameters: queryParams);

    final response = await http
        .get(uri, headers: await services.getAuthHeaders())
        .timeout(const Duration(seconds: 15));

    if (response.statusCode == 200) {
      final jsonData = json.decode(response.body);
      return CashierSessionReportResponse.fromJson(jsonData);
    } else if (response.statusCode == 401) {
      throw Exception('Sesi login habis. Silakan login kembali.');
    } else {
      throw Exception('Server error (${response.statusCode})');
    }
  }

  /// Get detail of specific cashier session
  ///
  /// [sessionId] - ID cashier session
  /// [outletId] - ID outlet (required)
  Future<CashierSessionDetail> getCashierSessionDetail({
    required int sessionId,
    required int outletId,
    String? localId,
  }) async {
    final user = await services.getUser();

    Future<CashierSessionDetail> fetchFromLocal(String reason) async {
      print("DEBUG: Fetching detail dari lokal karena: $reason");

      SimpleSelectStatement<$CashierSessionLocalTable, CashierSessionLocalData>
      query;

      if (localId != null && localId.isNotEmpty) {
        query = db.select(db.cashierSessionLocal)
          ..where((t) => t.localId.equals(localId));
      } else {
        query = db.select(db.cashierSessionLocal)
          ..where((t) => t.id.equals(sessionId));
      }

      final sessionData = await query.getSingleOrNull();

      if (sessionData == null) {
        throw Exception('Sesi tidak ditemukan di lokal maupun server.');
      }

      final mappedJson = await _mapLocalToModelJson(sessionData, user);
      return CashierSessionDetail.fromJson(mappedJson);
    }

    Future<CashierSessionDetail> fetchFromServer(int targetId) async {
      print('DEBUG: Hit server dengan id: $targetId, outletId: $outletId');

      final queryParams = {'outlet_id': outletId.toString()};
      final uri = Uri.parse(
        '${services.baseUrl}/cashier-sessions/report/$targetId',
      ).replace(queryParameters: queryParams);

      final response = await http
          .get(uri, headers: await services.getAuthHeaders())
          .timeout(const Duration(seconds: 12));

      print('DEBUG: Response status: ${response.statusCode}');
      print('DEBUG: Response body: ${response.body}');

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        if (jsonData['data'] != null) {
          return CashierSessionDetail.fromJson(jsonData['data']);
        }
        // Response 200 tapi data null
        throw Exception('Server return data null');
      }
      throw Exception('Server returned ${response.statusCode}');
    }

    // ✅ Tidak ada internet → langsung lokal
    final hasInternet = await InternetConnection().hasInternetAccess;
    if (!hasInternet) {
      return fetchFromLocal('Tidak ada koneksi internet');
    }

    try {
      // ✅ Cari session di lokal
      CashierSessionLocalData? localSession;

      if (localId != null && localId.isNotEmpty) {
        localSession =
            await (db.select(db.cashierSessionLocal)
              ..where((t) => t.localId.equals(localId))).getSingleOrNull();
      } else {
        localSession =
            await (db.select(db.cashierSessionLocal)
              ..where((t) => t.id.equals(sessionId))).getSingleOrNull();
      }

      print('DEBUG: localSession = $localSession');
      print('DEBUG: localSession?.serverId = ${localSession?.serverId}');

      // ✅ Kasus 1: Tidak ada di lokal sama sekali (HP baru)
      // sessionId yang dikirim UI sudah dipastikan = server ID
      if (localSession == null) {
        print(
          'DEBUG: localSession null, HP baru. Hit server dengan sessionId: $sessionId',
        );
        try {
          return await fetchFromServer(sessionId);
        } catch (e) {
          throw Exception('Sesi tidak ditemukan di lokal maupun server: $e');
        }
      }

      // ✅ Kasus 2: Ada di lokal tapi belum punya serverId (sesi murni offline)
      if (localSession.serverId == null) {
        print('DEBUG: serverId null, sesi murni offline. Gunakan data lokal.');
        return fetchFromLocal('Sesi murni offline, tidak ada serverId');
      }

      // ✅ Kasus 3: Ada di lokal dan punya serverId → hit server pakai serverId
      final serverId = localSession.serverId!;
      print('DEBUG: Ada di lokal. Hit server dengan serverId: $serverId');

      try {
        return await fetchFromServer(serverId);
      } catch (e) {
        // Server error → fallback ke lokal
        print('DEBUG: Server error ($e), fallback ke lokal');
        return fetchFromLocal('Server error: $e');
      }
    } catch (e) {
      // Error tak terduga → fallback ke lokal
      print('DEBUG: Unexpected error ($e), fallback ke lokal');
      try {
        return fetchFromLocal('Unexpected error: $e');
      } catch (localError) {
        // Lokal juga tidak ada → rethrow
        throw Exception(
          'Sesi tidak ditemukan di lokal maupun server. Error: $e',
        );
      }
    }
  }

  Future<CashierSession?> getLocalCurrentSession() async {
    try {
      final localSession = await localDb.getActiveSession();
      if (localSession == null) return null;

      return CashierSession(
        id: localSession.serverId ?? 0,
        localId: localSession.localId,
        outletId: localSession.outletId,
        user: User(
          id: localSession.userId,
          role: 'cashier',
          name: '-',
          status: 'active',
          paymentDay: 0,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
        transaksi: null,
        cashMovement: null,
        shiftStartTime: localSession.shiftStartTime,
        shiftEndTime: localSession.shiftEndTime,
        startingCashAmount: localSession.startingCashAmount,
        endingCashAmount: localSession.endingCashAmount,
        totalSalesCash: localSession.totalSalesCash,
        totalSalesEWallet: localSession.totalSalesEWallet,
        totalSalesTransferBank: localSession.totalSalesBankTransfer,
        totalSalesQris: localSession.totalSalesQris,
        totalSalesGerai: null, // tidak ada di Drift
        totalCashIn: localSession.totalCashIn,
        totalCashOut: localSession.totalCashOut,
        notes: localSession.notes,
        cashDifference: localSession.cashDifference,
        status: localSession.status,
        createdAt: localSession.createdAt,
        updatedAt: localSession.updatedAt,
      );
    } catch (e) {
      print('getLocalCurrentSession error: $e');
      return null;
    }
  }

  /// Adjust cash difference
  ///
  /// [sessionId] - ID cashier session
  /// [correctEndingAmount] - Jumlah kas akhir yang benar
  /// [adjustmentReason] - Alasan koreksi
  Future<AdjustmentResponse> adjustCashDifference({
    required int sessionId,
    required double correctEndingAmount,
    required String adjustmentReason,
  }) async {
    try {
      final uri = Uri.parse(
        '${services.baseUrl}/cashier-sessions/adjust-cash-difference',
      );
      final headers = await services.getAuthHeaders();

      final body = json.encode({
        'cashier_session_id': sessionId,
        'correct_ending_amount': correctEndingAmount,
        'adjustment_reason': adjustmentReason,
      });

      final response = await http.post(uri, headers: headers, body: body);

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        return AdjustmentResponse.fromJson(jsonData);
      } else if (response.statusCode == 422) {
        final errorData = json.decode(response.body);
        throw Exception(errorData['message'] ?? 'Validation error');
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized. Please login again.');
      } else {
        final errorData = json.decode(response.body);
        throw Exception(
          errorData['message'] ?? 'Failed to adjust cash difference',
        );
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  // 2. Gunakan di getHistory
  // Future<Map<String, dynamic>> getHistory(int page) async {
  //   final user = await services.getUser();
  //   final localSessions =
  //       await (db.select(db.cashierSessionLocal)
  //             ..orderBy([(t) => OrderingTerm.desc(t.shiftEndTime)])
  //             ..limit(20))
  //           .get();

  //   final uri = Uri.parse(
  //     '${services.baseUrl}/cashier-sessions/history?page=$page',
  //   );

  //   try {
  //     final response = await http.get(
  //       uri,
  //       headers: await services.getAuthHeaders(),
  //     );

  //     if (response.statusCode == 200) {
  //       final serverResponse = json.decode(response.body);
  //       List<dynamic> serverData = serverResponse['data'];
  //       print("server ddata : $serverData");
  //       // Gunakan Map untuk mempermudah pencarian berdasarkan local_id atau server_id
  //       Map<String, dynamic> combinedMap = {};

  //       // 1. Masukkan semua data server ke Map
  //       for (var s in serverData) {
  //         // Gunakan string 's_ID' sebagai key agar tidak bentrok
  //         combinedMap['sid_${s['id']}'] = s;
  //       }

  //       // // 2. Timpa atau tambah dengan data lokal
  //       // for (var local in localSessions) {
  //       //   // Cari apakah data lokal ini sudah ada di server (berdasarkan server id)
  //       //   String serverKey = 'sid_${local.id}';

  //       //   // Jika lokal statusnya 'closed' tapi di server masih 'open',
  //       //   // maka data lokal yang menang untuk ditampilkan di HP ini.
  //       //   combinedMap[serverKey] = _mapLocalToModelJson(local, user);
  //       // }

  //       // 3. Ubah kembali ke List dan Urutkan berdasarkan waktu terbaru
  //       List<dynamic> mergedList = combinedMap.values.toList();
  //       mergedList.sort((a, b) => b['created_at'].compareTo(a['created_at']));

  //       return {'data': mergedList, 'meta': serverResponse};
  //     } else {
  //       // API Gagal (Status 500, dll) -> Pakai data lokal dengan format benar
  //       return {
  //         'data':
  //             localSessions.map((e) => _mapLocalToModelJson(e, user)).toList(),
  //         'meta': {
  //           'current_page': 1,
  //           'last_page': 1,
  //           'total': localSessions.length,
  //         },
  //       };
  //     }
  //   } catch (e) {
  //     // OFFLINE MODE: Tunggu semua mapping selesai
  //     final offlineData = await Future.wait(
  //       localSessions.map((e) => _mapLocalToModelJson(e, user)),
  //     );

  //     return {
  //       'data': offlineData,
  //       'meta': {
  //         'current_page': 1,
  //         'last_page': 1,
  //         'per_page': 20,
  //         'total': localSessions.length,
  //       },
  //     };
  //   }
  // }

  Future<Map<String, dynamic>> getCurrentSession({int? outletId}) async {
    final user = await services.getUser();

    try {
      final queryParams = <String, String>{};
      if (outletId != null) {
        queryParams['outlet_id'] = outletId.toString();
      }

      final uri = Uri.parse(
        '${services.baseUrl}/cashier-sessions/current',
      ).replace(queryParameters: queryParams);

      final response = await http
          .get(uri, headers: await services.getAuthHeaders())
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final body = json.decode(response.body);
        final current = body['data'];

        if (current == null) {
          return {'data': null, 'meta': null};
        }

        return {
          'data': [current],
          'meta': body['meta'],
        };
      }

      throw Exception('Server returned ${response.statusCode}');
    } catch (e) {
      final localOpen =
          await (db.select(db.cashierSessionLocal)
                ..where(
                  (t) =>
                      t.userId.equals(user?.id ?? 0) & // ✅ FIX: filter userId
                      t.status.equals('open') &
                      t.shiftEndTime.isNull(),
                )
                ..orderBy([(t) => OrderingTerm.desc(t.shiftStartTime)])
                ..limit(1))
              .getSingleOrNull();

      if (localOpen == null) {
        return {'data': null, 'meta': null};
      }

      final mapped = await _mapLocalToModelJson(localOpen, user);
      return {
        'data': [mapped],
        'meta': null,
      };
    }
  }

  Future<Map<String, dynamic>> getHistory(int page) async {
    final int limit = 20;
    final int offset = (page - 1) * limit;

    final user = await services.getUser();

    // Ambil lokal berdasarkan page untuk fallback/offline list
    final localSessionsQuery =
        db.select(db.cashierSessionLocal)
          ..where((t) => t.userId.equals(user!.id))
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)])
          ..limit(limit, offset: offset);

    final localSessions = await localSessionsQuery.get();

    // Ambil seluruh sesi lokal untuk sumber kebenaran merge (offline-first)
    final allLocalSessions =
        await (db.select(db.cashierSessionLocal)
              ..where((t) => t.userId.equals(user!.id))
              ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
            .get();

    final allLocalMapped = await Future.wait(
      allLocalSessions.map((e) => _mapLocalToModelJson(e, user)),
    );

    final validLocalMapped = allLocalMapped.where((e) => e.isNotEmpty).toList();

    bool hasInternet = await InternetConnection().hasInternetAccess;
    if (!hasInternet) {
      return await _getOfflineResponse(localSessions, user, page, limit);
    }

    final uri = Uri.parse(
      '${services.baseUrl}/cashier-sessions/history?page=$page',
    );

    try {
      final response = await http
          .get(uri, headers: await services.getAuthHeaders())
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final serverResponse = json.decode(response.body);
        final List<dynamic> serverData =
            (serverResponse['data'] as List?) ?? <dynamic>[];

        // Offline-first merge:
        // 1) masukkan server dulu
        // 2) timpa dengan local jika key sesi sama
        // key prioritas: local_id -> id
        final Map<String, dynamic> mergedByKey = {};

        String buildKey(dynamic item) {
          final localId = (item['local_id'] ?? '').toString();
          if (localId.isNotEmpty) return 'local_$localId';
          return 'id_${(item['id'] ?? 0).toString()}';
        }

        for (final s in serverData) {
          if (s is Map<String, dynamic>) {
            mergedByKey[buildKey(s)] = s;
          }
        }

        for (final l in validLocalMapped) {
          final key = buildKey(l);
          final serverItem = mergedByKey[key];

          // Jika lokal sudah closed / punya shift_end_time, utamakan lokal
          // agar tidak stale saat server belum sinkron
          if (serverItem == null) {
            mergedByKey[key] = l;
          } else {
            final localClosed =
                (l['status']?.toString().toLowerCase() == 'closed') ||
                (l['shift_end_time'] != null);
            if (localClosed) {
              mergedByKey[key] = l;
            } else {
              // selain itu, tetap prioritaskan latest updated_at
              DateTime? sUpdated;
              DateTime? lUpdated;
              try {
                sUpdated = DateTime.tryParse(
                  (serverItem['updated_at'] ?? '').toString(),
                );
                lUpdated = DateTime.tryParse(
                  (l['updated_at'] ?? '').toString(),
                );
              } catch (_) {}
              if (lUpdated != null &&
                  (sUpdated == null || lUpdated.isAfter(sUpdated))) {
                mergedByKey[key] = l;
              }
            }
          }
        }

        final mergedList = mergedByKey.values.toList();

        mergedList.sort((a, b) {
          final aCreated = DateTime.tryParse(
            (a['created_at'] ?? '').toString(),
          );
          final bCreated = DateTime.tryParse(
            (b['created_at'] ?? '').toString(),
          );
          if (aCreated == null && bCreated == null) return 0;
          if (aCreated == null) return 1;
          if (bCreated == null) return -1;
          return bCreated.compareTo(aCreated);
        });

        return {
          'data': mergedList,
          'meta': serverResponse['meta'] ?? serverResponse,
        };
      } else {
        return await _getOfflineResponse(localSessions, user, page, limit);
      }
    } catch (e) {
      return await _getOfflineResponse(localSessions, user, page, limit);
    }
  }

  // Helper untuk membangun response offline yang konsisten
  Future<Map<String, dynamic>> _getOfflineResponse(
    List<dynamic> localSessions,
    dynamic user,
    int page,
    int limit,
  ) async {
    final offlineData = await Future.wait(
      localSessions.map((e) => _mapLocalToModelJson(e, user)),
    );

    // Hitung total data di DB lokal untuk meta pagination
    final countQuery =
        db.selectOnly(db.cashierSessionLocal)
          ..addColumns([db.cashierSessionLocal.id.count()])
          ..where(db.cashierSessionLocal.userId.equals(user.id));

    final totalLocal =
        await countQuery
            .map((row) => row.read(db.cashierSessionLocal.id.count()))
            .getSingle();

    return {
      'data': offlineData,
      'meta': {
        'current_page': page,
        'last_page': ((totalLocal ?? 1) / limit).ceil(),
        'per_page': limit,
        'total': totalLocal,
      },
    };
  }

  // 1. Fungsi Helper untuk Mapping (Taruh di dalam class Service Anda)
  // Future<Map<String, dynamic>> _mapLocalToModelJson(
  //   dynamic local,
  //   User? currentUser,
  // ) async {
  //   late List<Map<String, dynamic>> transactionList;
  //   // double totalRefundAmount = 0.0;

  //   try {
  //     transactionList = await getSessionTransactions(local.id, local.localId);
  //     // 2. Hitung durasi jam secara manual (untuk field durationHours)
  //     double duration = 0.0;
  //     if (local.shiftStartTime != null && local.shiftEndTime != null) {
  //       duration =
  //           local.shiftEndTime!.difference(local.shiftStartTime!).inMinutes /
  //           60.0;
  //     }

  //     double refundCash = 0.0;
  //     double refundQris = 0.0;
  //     double refundEWallet = 0.0;
  //     double refundBank = 0.0;

  //     for (var trx in transactionList) {
  //       final refunds =
  //           await (db.select(db.refundsLocal)..where(
  //             (r) =>
  //                 r.transactionCode.equals(trx['transaction_code']) &
  //                 r.status.isIn(['approved', 'completed']),
  //           )).get();

  //       for (var r in refunds) {
  //         // totalRefundAmount += r.totalRefundAmount;

  //         // Cek tipe pembayaran transaksi aslinya
  //         // Asumsi: trx['payment_method'] berisi 'cash', 'qris', dsb.
  //         String method = trx['payment_method']?.toString().toLowerCase() ?? '';

  //         if (method == 'cash') {
  //           refundCash += r.totalRefundAmount;
  //         } else if (method == 'qris_static' || method == 'qris_dynamic') {
  //           refundQris += r.totalRefundAmount;
  //         } else if (method.contains('wallet')) {
  //           refundEWallet += r.totalRefundAmount;
  //         } else if (method.contains('transfer')) {
  //           refundBank += r.totalRefundAmount;
  //         }
  //       }
  //     }

  //     final netSalesCash = local.totalSalesCash - refundCash;
  //     final netSalesQris = local.totalSalesQris - refundQris;
  //     final netSalesEWallet = local.totalSalesEWallet - refundEWallet;
  //     final netSalesBank = local.totalSalesBankTransfer - refundBank;

  //     // data yg direturn dibawah ini adalah data untuk kebutuhan cashier session report model (lebih tepatnya di class cashier session detail) dan cashier session model.
  //     return {
  //       'id': local.id ?? 0,
  //       'local_id': local.localId ?? '',
  //       'outlet_id': local.outletId ?? 0,

  //       // KEAMANAN TANGGAL: Gunakan fallback .now() jika null agar .toIso8601String() tidak crash
  //       'shift_start_time':
  //           (local.shiftStartTime ?? DateTime.now()).toIso8601String(),
  //       'shift_end_time':
  //           local.shiftEndTime
  //               ?.toIso8601String(), // Ini boleh null jika shift belum berakhir
  //       // KEAMANAN ANGKA: Paksa ke double/num untuk menghindari null di kalkulasi
  //       'starting_cash_amount': local.startingCashAmount ?? 0.0,
  //       'ending_cash_amount': local.endingCashAmount ?? 0.0,
  //       'total_sales':
  //           (netSalesCash ?? 0.0) +
  //           (netSalesEWallet ?? 0.0) +
  //           (netSalesBank ?? 0.0) +
  //           (netSalesQris ?? 0.0),

  //       // Breakdown
  //       'cash': netSalesCash,
  //       'bank_transfer': netSalesBank,
  //       'e_wallet': netSalesEWallet,
  //       'qris': netSalesQris,

  //       'status': local.status ?? 'closed',

  //       // Pastikan createdAt dan updatedAt tidak null
  //       'created_at': (local.createdAt ?? DateTime.now()).toIso8601String(),
  //       'updated_at': (local.updatedAt ?? DateTime.now()).toIso8601String(),

  //       'is_local_only': local.isSynced == false,

  //       'user': {
  //         'id': currentUser?.id ?? 0,
  //         'name': currentUser?.name ?? "Kasir Lokal",
  //         'email': currentUser?.email ?? "",
  //         'phone': currentUser?.noHp ?? "",
  //       },

  //       // Pastikan key ini sesuai dengan yang diharapkan oleh Model (transaksi vs transactions)
  //       'transaksi': transactionList,
  //       'transactions':
  //           transactionList, // Double-check: beberapa model mencari key ini
  //       // 'id': local.id ?? 0,
  //       'cashier_name': currentUser?.name ?? "Kasir Lokal",
  //       'cashier_image': null, // Bisa diisi URL foto jika ada
  //       'shift_date':
  //           (local.shiftStartTime ?? DateTime.now()).toIso8601String().split(
  //             'T',
  //           )[0],

  //       // Pastikan semua double memiliki fallback 0.0
  //       'duration_hours': duration,
  //       'starting_cash': local.startingCashAmount ?? 0.0,

  //       'ending_cash_expected':
  //           (local.startingCashAmount ?? 0.0) + (local.totalSalesCash ?? 0.0),
  //       'ending_cash_actual': local.endingCashAmount ?? 0.0,
  //       'cash_difference': local.cashDifference ?? 0.0,
  //       'has_difference': (local.cashDifference ?? 0.0) != 0,

  //       // 'status': local.status ?? 'open',
  //       'notes': local.notes,

  //       // Field untuk Multi-outlet
  //       // 'outlet_id': local.outletId ?? 0,
  //       'outlet_name': 'Outlet Lokal',
  //       'outlet_code': 'LOKAL',

  //       'outlet': {'id': local.outletId ?? 0, 'name': 'Outlet Lokal'},

  //       'cashier': {
  //         'id': currentUser?.id ?? 0,
  //         'name': currentUser?.name ?? "Kasir",
  //       },

  //       'shift_info': {
  //         'start_time':
  //             (local.shiftStartTime ?? DateTime.now()).toIso8601String(),
  //         'end_time': local.shiftEndTime?.toIso8601String(),
  //       },

  //       'cash_summary': {
  //         'starting_cash': local.startingCashAmount ?? 0.0,
  //         'ending_cash_expected':
  //             (local.startingCashAmount ?? 0.0) + (local.totalSalesCash ?? 0.0),
  //         'ending_cash_actual': local.endingCashAmount ?? 0.0,
  //         'cash_difference': local.cashDifference ?? 0.0,
  //       },

  //       // INI YANG PALING PENTING: Sesuaikan dengan SalesSummary.fromJson Anda
  //       'sales_summary': {
  //         'total_transactions': transactionList.length,
  //         'total_sales':
  //             (netSalesCash ?? 0.0) +
  //             (netSalesEWallet ?? 0.0) +
  //             (netSalesBank ?? 0.0) +
  //             (netSalesQris ?? 0.0),
  //         'cash': netSalesCash ?? 0.0,
  //         'e_wallet': netSalesEWallet ?? 0.0,
  //         'bank_transfer':
  //             netSalesBank ?? 0.0, // Pakai 'bank_transfer' sesuai factory
  //         'qris': netSalesQris ?? 0.0,
  //         'gerai': 0.0, // Default 0 jika tidak ada di lokal
  //       },

  //       'cash_movements': [],
  //     };
  //   } catch (e) {
  //     print(e);
  //     return {};
  //   }
  // }

  Future<Map<String, dynamic>> _mapLocalToModelJson(
    dynamic local, // Ini adalah row dari CashierSessionLocal
    User? currentUser,
  ) async {
    // ✅ FIX: Validasi bahwa row ini memang milik currentUser
    // Ini safety net — seharusnya tidak pernah terjadi setelah query difilter
    if (currentUser != null && local.userId != null) {
      if (local.userId != currentUser.id) {
        return {}; // Buang data yang bukan milik user ini
      }
    }

    late List<Map<String, dynamic>> transactionList;

    try {
      // 1. Ambil data transaksi (Tetap)
      transactionList = await getSessionTransactions(local.id, local.localId);

      // --- TAMBAHAN QUERY DI SINI ---
      // Ambil data pergerakan kas dari tabel history lokal
      final movements =
          await (db.select(db.cashMovementsLocal)
                ..where(
                  (t) => t.cashierSessionLocalId.equals(local.localId ?? ""),
                )
                ..orderBy([
                  (t) => OrderingTerm(
                    expression: t.createdAt,
                    mode: OrderingMode.desc,
                  ),
                ]))
              .get();

      // Mapping hasil query Drift ke List Map JSON
      final List<Map<String, dynamic>> movementsList =
          movements.map((m) {
              return {
                'id': m.serverId ?? 0,
                'local_id': m.localId,
                'type': m.type,
                'category': m.category,
                'amount': m.amount,
                'description': m.description,
                'receipt_image': m.receiptImage,
                'local_image_path':
                    m.localImagePath, // Path lokal untuk display offline
                'created_at': m.createdAt.toIso8601String(),
                'is_synced': m.isSynced,
                'user_name': currentUser?.name ?? 'Kasir Lokal',
              };
            }).toList()
            ..sort(
              (a, b) => DateTime.parse(
                a['created_at'] as String,
              ).compareTo(DateTime.parse(b['created_at'] as String)),
            );
      // ------------------------------

      // 2. Hitung durasi jam
      double duration = 0.0;
      if (local.shiftStartTime != null && local.shiftEndTime != null) {
        duration =
            local.shiftEndTime!.difference(local.shiftStartTime!).inMinutes /
            60.0;
      }

      // 3. Logika Refund (Tetap seperti kode Anda)
      double refundCash = 0.0;
      double refundQris = 0.0;
      double refundEWallet = 0.0;
      double refundBank = 0.0;

      for (var trx in transactionList) {
        final refunds =
            await (db.select(db.refundsLocal)..where(
              (r) =>
                  r.transactionCode.equals(trx['transaction_code']) &
                  r.status.isIn(['approved', 'completed']),
            )).get();

        for (var r in refunds) {
          String method = trx['payment_method']?.toString().toLowerCase() ?? '';
          if (method == 'cash') {
            refundCash += r.totalRefundAmount;
          } else if (method == 'qris_static' || method == 'qris_dynamic') {
            refundQris += r.totalRefundAmount;
          } else if (method.contains('wallet')) {
            refundEWallet += r.totalRefundAmount;
          } else if (method.contains('transfer')) {
            refundBank += r.totalRefundAmount;
          }
        }
      }

      final netSalesCash = (local.totalSalesCash ?? 0.0) - refundCash;
      final netSalesQris = (local.totalSalesQris ?? 0.0) - refundQris;
      final netSalesEWallet = (local.totalSalesEWallet ?? 0.0) - refundEWallet;
      final netSalesBank = (local.totalSalesBankTransfer ?? 0.0) - refundBank;

      final expectedCash =
          (local.startingCashAmount ?? 0.0) +
          netSalesCash +
          (local.totalCashIn ?? 0.0) -
          (local.totalCashOut ?? 0.0);

      // 4. Return Map yang sudah lengkap
      return {
        'id': local.id ?? 0,
        'local_id': local.localId ?? '',
        'outlet_id': local.outletId ?? 0,
        'shift_start_time':
            (local.shiftStartTime ?? DateTime.now()).toIso8601String(),
        'shift_end_time': local.shiftEndTime?.toIso8601String(),
        'starting_cash_amount': local.startingCashAmount ?? 0.0,
        'ending_cash_amount': local.endingCashAmount ?? 0.0,

        // Data Sales
        'total_sales':
            netSalesCash + netSalesEWallet + netSalesBank + netSalesQris,
        'cash': netSalesCash,
        'bank_transfer': netSalesBank,
        'e_wallet': netSalesEWallet,
        'qris': netSalesQris,

        // Data Cash Movement (Penting!)
        'total_cash_in': local.totalCashIn ?? 0.0,
        'total_cash_out': local.totalCashOut ?? 0.0,
        'cash_movements': movementsList, // Memasukkan hasil query tadi

        'status': local.status ?? 'closed',
        'created_at': (local.createdAt ?? DateTime.now()).toIso8601String(),
        'updated_at': (local.updatedAt ?? DateTime.now()).toIso8601String(),
        'is_local_only': local.isSynced == false,

        'user': {
          'id': currentUser?.id ?? 0,
          'name': currentUser?.name ?? "Kasir Lokal",
        },

        'transaksi': transactionList,
        'transactions': transactionList,
        'cashier_name': currentUser?.name ?? "Kasir Lokal",
        'shift_date':
            (local.shiftStartTime ?? DateTime.now()).toIso8601String().split(
              'T',
            )[0],
        'duration_hours': duration,

        // Perhitungan Akhir yang Akurat
        'ending_cash_expected':
            (local.startingCashAmount ?? 0.0) +
            (local.totalSalesCash ?? 0.0) +
            (local.totalCashIn ?? 0.0) -
            (local.totalCashOut ?? 0.0),
        'ending_cash_actual': local.endingCashAmount ?? 0.0,
        'cash_difference': local.cashDifference ?? 0.0,
        'has_difference': (local.cashDifference ?? 0.0) != 0,
        'notes': local.notes,

        'outlet': {'id': local.outletId ?? 0, 'name': 'Outlet Lokal'},

        'cashier': {
          'id': currentUser?.id ?? 0,
          'name': currentUser?.name ?? '-',
          'phone': currentUser?.noHp ?? '',
          'image': null,
        },

        'shift_info': {
          'start_time': local.shiftStartTime.toIso8601String(),
          'end_time': local.shiftEndTime?.toIso8601String(),
          'duration_hours': duration,
          'duration_text': '-',
        },
        'cash_summary': {
          'starting_cash': local.startingCashAmount ?? 0.0,
          'total_cash_in': local.totalCashIn ?? 0.0,
          'total_cash_out': local.totalCashOut ?? 0.0,
          'ending_cash_expected': expectedCash,
          'ending_cash_actual': local.endingCashAmount ?? 0.0,
          'cash_difference': local.cashDifference ?? 0.0,
        },

        'sales_summary': {
          'total_transactions': transactionList.length,
          'total_sales':
              netSalesCash + netSalesEWallet + netSalesBank + netSalesQris,
          'cash': netSalesCash,
          'e_wallet': netSalesEWallet,
          'bank_transfer': netSalesBank,
          'qris': netSalesQris,
        },
      };
    } catch (e) {
      print("Gagal mapping local data: $e");
      return {};
    }
  }

  Future<List<Map<String, dynamic>>> getSessionTransactions(
    int sessionId,
    String? localSessionId,
  ) async {
    // 1. Ambil transaksi milik sesi ini
    final transactions =
        await (db.select(db.transactionsLocal)..where(
          (t) => t.cashierSessionLocalId.equals(localSessionId ?? ""),
        )).get();

    print('local sesi : $localSessionId');
    print('server sesi : $sessionId');
    print('$transactions');
    List<Map<String, dynamic>> results = [];

    for (var trx in transactions) {
      // 2. Ambil data items untuk transaksi ini
      final items =
          await (db.select(db.transactionItemsLocal)..where(
            (it) => it.transactionCode.equals(trx.transactionCode),
          )).get();

      // 3. Ambil data outlet berdasarkan outletId yang ada di transaksi
      final outletData =
          await (db.select(db.outletsLocal)
            ..where((o) => o.id.equals(trx.outletId))).getSingleOrNull();

      // 4. Jahit semuanya menjadi satu Map
      results.add({
        ...trx.toJson(), // Data transaksi (id, transaction_code, dll)
        // Sesuaikan key 'outlet' dengan yang diharapkan oleh Model Transaksi Anda
        'outlet':
            outletData != null
                ? {
                  'id': outletData.id,
                  'outlet_name': outletData.name,
                  // 'outlet_code': outletData.outletCode,
                  // 'location_type': outletData.locationType,
                  'image': outletData.image,
                  // logoBytes biasanya tidak dikirim ke JSON UI, cukup metadata-nya
                }
                : null,

        // Daftar barang
        'items': items.map((i) => i.toJson()).toList(),

        // Jika model Dart Anda menggunakan nama 'daftarBarang' bukan 'items'
        'daftar_barang': items.map((i) => i.toJson()).toList(),
      });
    }

    return results;
  }
}
