import 'dart:convert';
import 'dart:io';
import 'package:drift/drift.dart';
// import 'package:internet_connection_checker/internet_connection_checker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pos/database/local_database.dart';
import 'package:pos/models/CashierSession.dart';
import 'package:pos/services/auth_services.dart';
import 'package:pos/services/cashier_session_report_services.dart';
import 'package:pos/services/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:pos/services/sync_services.dart';
import 'package:pos/utils/get_device_name.dart';
import 'package:uuid/uuid.dart';
// import 'package:mime/mime.dart';
// import 'package:http_parser/http_parser.dart';
import 'package:path/path.dart' as p;

class CashierSessionServices {
  final FlutterSecureStorage storage = FlutterSecureStorage();
  final MainServices services = MainServices();
  final AuthServices authServices = AuthServices();
  final SyncServices syncServices = SyncServices();
  final db = localDb;

  static const String _cashierSessionKey = '_cashier_session';

  /// Fungsi untuk menyimpan data sesi kasir ke FlutterSecureStorage
  // Future<void> _saveCashierSession(Map<String, dynamic> sessionData) async {
  //   await storage.write(
  //     key: _cashierSessionKey,
  //     value: jsonEncode(sessionData), // Simpan sebagai string JSON
  //   );
  //   print('Cashier session saved to secure storage: $sessionData');
  // }

  /// Fungsi untuk mengambil data sesi kasir dari FlutterSecureStorage / server
  // Future<CashierSession?> getCashierSession() async {
  //   final headers = await services.getAuthHeaders();
  //   final outlet = await services.getOutlet();

  //   final response = await http.get(
  //     Uri.parse(
  //       "${services.baseUrl}/cek-session-cashier?outlet_id=${outlet?.id}",
  //     ),
  //     headers: headers,
  //   );

  //   if (response.statusCode == 200) {
  //     final jsonData = jsonDecode(response.body);
  //     final CashierSession loadedCashierSessions = CashierSession.fromJson(
  //       jsonData['data'],
  //     );

  //     return loadedCashierSessions;
  //   } else {
  //     throw Exception("Failed to load CashierSessions");
  //   }
  // }

  Future<CashierSession?> getCashierSession() async {
    try {
      final outlet = await services.getOutlet();
      final response = await http
          .get(
            Uri.parse(
              "${services.baseUrl}/cek-session-cashier?outlet_id=${outlet?.id}",
            ),
            headers: await services.getAuthHeaders(),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        if (jsonData['data'] != null) {
          // Update cache lokal setiap kali berhasil konek ke server
          await storage.write(
            key: _cashierSessionKey,
            value: jsonEncode(jsonData['data']),
          );
          return CashierSession.fromJson(jsonData['data']);
        } else {
          // Jika server bilang tidak ada sesi, hapus yang di lokal
          await storage.delete(key: _cashierSessionKey);
          return null;
        }
      }
      throw Exception("Server Error");
    } catch (e) {
      // OFFLINE MODE: Baca dari memory HP
      print("Menggunakan sesi dari cache lokal (Offline)");
      String? cached = await storage.read(key: _cashierSessionKey);
      if (cached != null) {
        return CashierSession.fromJson(jsonDecode(cached));
      }
      return null;
    }
  }

  /// Fungsi untuk menghapus data sesi kasir dari FlutterSecureStorage (saat shift ditutup atau logout)
  Future<void> deleteCashierSession() async {
    await storage.delete(key: _cashierSessionKey);
    print('Cashier session deleted from secure storage.');
  }

  Future<List<CashierSession>> fetchCashierSession() async {
    final headers = await services.getAuthHeaders();

    final response = await http.get(
      Uri.parse("${services.baseUrl}/get-cashier-session"),
      headers: headers,
    );

    if (response.statusCode == 200) {
      final jsonData = jsonDecode(response.body);
      final List<CashierSession> loadedCashierSessions =
          (jsonData['data'] as List)
              .map((json) => CashierSession.fromJson(json))
              .toList();

      return loadedCashierSessions;
    } else {
      throw Exception("Failed to load CashierSessions");
    }
  }

  // Future<Map<String, dynamic>> startCashier(String startingCashAmount) async {
  //     final headers = await services.getAuthHeaders();
  //     final user = await services.getUser();
  //     final outlet = await services.getOutlet();

  //     var url = Uri.parse('${services.baseUrl}/start-cashier');

  //     bool hasInternet = await InternetConnectionChecker.instance.hasConnection;
  //     if (!hasInternet) {
  //       return {
  //         'success': false,
  //         'message': 'Buka kasir wajib online. Pastikan internet Anda aktif.',
  //       };
  //     }
  //     try {
  //       final response = await http.post(
  //         url,
  //         body: jsonEncode({
  //           'user_id': user?.id,
  //           'outlet_id': outlet?.id,
  //           'starting_cash_amount': startingCashAmount,
  //         }),
  //         headers: headers,
  //       );

  //       if (response.statusCode == 200 || response.statusCode == 201) {
  //         // 200 OK atau 201 Created
  //         Map<String, dynamic> responseData = json.decode(response.body);

  //         print(responseData['data']);
  //         // Pastikan ada data sesi kasir yang dikembalikan dari backend
  //         if (responseData['data'] != null &&
  //             responseData['data']['id'] != null) {
  //           // *** SIMPAN DATA SESI KASIR KE SECURE STORAGE DI SINI ***
  //           // SIMPAN KE LOKAL: Ini kunci agar bisa jualan offline nanti
  //           final data = jsonDecode(response.body)['data'];
  //           await storage.write(key: _cashierSessionKey, value: jsonEncode(data));

  //           return {
  //             'success': true,
  //             'message': 'Berhasil melakukan buka kasir.',
  //             'data': responseData['data'],
  //           };
  //         } else {
  //           return {
  //             'success': false,
  //             'message': 'Respons dari server tidak valid (data sesi kosong).',
  //           };
  //         }
  //       } else {
  //         // Tangani error dari server (misal: validasi gagal, user sudah ada sesi aktif)
  //         String errorMessage =
  //             'Gagal melakukan buka kasir. Status: ${response.statusCode}';
  //         try {
  //           final errorData = json.decode(response.body);
  //           if (errorData['message'] != null) {
  //             errorMessage =
  //                 errorData['message']; // Ambil pesan error dari backend jika ada
  //           }
  //         } catch (e) {
  //           // ignore
  //         }

  //         print(response.body);
  //         return {'success': false, 'message': errorMessage};
  //       }
  //     } catch (e) {
  //       print('Error during startingCashAmount API call: $e');
  //       return {'success': false, 'message': 'Terjadi kesalahan koneksi: $e'};
  //     }
  //   }

  // Fungsi `startingCashAmount` yang sudah dimodifikasi
  Future<Map<String, dynamic>> startCashier(String startingCashAmount) async {
    try {
      final user = await services.getUser();
      final outlet = await services.getOutlet();

      if (user == null || outlet == null) {
        return {
          'success': false,
          'message': 'Data User atau Outlet tidak ditemukan.',
        };
      }

      // Contoh saat klik tombol 'Buka Shift'
      String deviceName = await getDeviceName();

      final double startingAmount = double.tryParse(startingCashAmount) ?? 0;
      final now = DateTime.now();

      // --- PERUBAHAN DISINI ---
      // 1. Generate UUID di awal. Ini akan jadi local_id permanen.
      final String uniqueLocalId = const Uuid().v4();

      // 2. SIMPAN KE DRIFT (Local First)
      // Pastikan kolom id/local_id di tabel Drift kamu sudah diubah menjadi Text/String
      await db
          .into(db.cashierSessionLocal)
          .insert(
            CashierSessionLocalCompanion.insert(
              localId: Value(uniqueLocalId), // Gunakan UUID yang kita buat
              userId: user.id,
              outletId: outlet.id,
              shiftStartTime: now,
              startingCashAmount: startingAmount,
              status: const Value('open'),
              createdAt: now,
              updatedAt: now,
              isSynced: const Value(false),
            ),
          );

      // 3. SIAPKAN PAYLOAD UNTUK API
      final Map<String, dynamic> payload = {
        'local_id': uniqueLocalId, // Kirim UUID String, bukan angka 1, 2, 3
        'user_id': user.id,
        'outlet_id': outlet.id,
        'starting_cash_amount': startingAmount,
        'shift_start_time': now.toIso8601String(),
        'device_name': deviceName,
      };
      // ------------------------

      final result = await syncServices.executeWithOfflineSupport(
        '/start-cashier',
        payload,
        'OPEN_SHIFT',
      );

      int? serverId;
      bool isSynced = false;

      if (result['offline'] == false && result['data'] != null) {
        serverId = result['data']['id'];
        isSynced = true;

        // Update serverId di Drift berdasarkan uniqueLocalId (UUID)
        await (db.update(db.cashierSessionLocal)
          ..where((t) => t.localId.equals(uniqueLocalId))) // Cari pakai UUID
        .write(
          CashierSessionLocalCompanion(
            serverId: Value(serverId),
            isSynced: const Value(true),
          ),
        );
      }

      final sessionModel = CashierSession(
        id: serverId ?? 0,
        localId: uniqueLocalId, // Simpan UUID String ke model
        outletId: outlet.id,
        user: user,
        status: 'open',
        shiftStartTime: now,
        startingCashAmount: startingAmount,

        createdAt: now,
        updatedAt: now,
      );

      await storage.write(
        key: _cashierSessionKey,
        value: jsonEncode(sessionModel.toJson()),
      );

      // Langsung pemicu sync background jika ada sinyal
      syncServices.processPendingRequests();

      return {
        'success': true,
        'message':
            isSynced ? 'Berhasil membuka kasir.' : 'Berhasil membuka kasir.',
        'data': sessionModel,
      };
    } catch (e) {
      print('Error pada startCashier: $e');
      return {'success': false, 'message': 'Terjadi kesalahan: $e'};
    }
  }

  // Future<Map<String, dynamic>> closeCashier(
  //   int cashierSessionId,
  //   String endingCashAmount,
  // ) async {
  //   final headers = await services.getAuthHeaders();
  //   final cashier_session = await getCashierSession();
  //   final outlet = await services.getOutlet();

  //   var url = Uri.parse('${services.baseUrl}/close-cashier');

  //   try {
  //     final response = await http.post(
  //       url,
  //       body: jsonEncode({
  //         'cashier_session_id': cashier_session?.id,
  //         'outlet_id': outlet?.id,
  //         'ending_cash_amount': endingCashAmount,
  //       }),
  //       headers: headers,
  //     );

  //     if (response.statusCode == 200 || response.statusCode == 201) {
  //       final responseData = json.decode(response.body);

  //       return {
  //         'success': responseData['success'] ?? true,
  //         'message':
  //             responseData['message'] ?? 'Berhasil melakukan tutup kasir.',
  //         'data': responseData['data'], // ✅ Ambil data lengkap
  //         'warning': responseData['warning'], // ✅ Ambil warning (bisa null)
  //       };
  //     } else {
  //       final errorData = json.decode(response.body);
  //       print('Error response: ${response.body}');
  //       return {
  //         'success': false,
  //         'message': errorData['message'] ?? 'Gagal menutup kasir',
  //       };
  //     }
  //   } catch (e) {
  //     print('Error during closeCashier API call: $e');
  //     return {'success': false, 'message': 'Terjadi kesalahan koneksi: $e'};
  //   }
  // }

  Future<Map<String, dynamic>> closeCashier(
    String endingCashAmount,
    CashierSession session,
  ) async {
    final String? localId = session.localId;
    final int serverId = session.id;
    final double endingAmount = double.tryParse(endingCashAmount) ?? 0;

    // 1. Coba ambil data dari Drift
    CashierSessionLocalData? localSessionData;
    if (localId != null && localId.isNotEmpty) {
      localSessionData =
          await (db.select(db.cashierSessionLocal)
            ..where((t) => t.localId.equals(localId))).getSingleOrNull();
    }

    // ========================================================
    // 3. MULAI LOGIKA REFUND (Jalur Normal)
    // ========================================================
    double refundCash = 0.0;
    double refundQris = 0.0;
    double refundEWallet = 0.0;
    double refundBank = 0.0;

    // Ambil semua transaksi dalam session ini untuk dicek refund-nya
    final transactionList = await CashierSessionReportService()
        .getSessionTransactions(
          localSessionData?.id ?? 0,
          localSessionData?.localId,
        );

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

    // 2. LOGIKA BYPASS: Jika lokal tidak ada, tapi Online (serverId > 0)
    // Kita izinkan tutup shift dengan data seadanya (0) ke server.
    if (localSessionData == null && serverId != 0) {
      print("Data lokal hilang, mencoba menutup langsung ke server...");

      final Map<String, dynamic> onlineOnlyPayload = {
        'cashier_session_id': serverId,
        'local_id': localId,
        'outlet_id': session.outletId,
        'shift_end_time': DateTime.now().toIso8601String(),
        'ending_cash_amount': endingAmount,
        'total_sales_cash': 0, // Fallback karena data lokal raib
        'notes': 'Closed Online (Local Data Missing)',
      };

      Map<String, dynamic> result;
      try {
        result = await syncServices.executeWithOfflineSupport(
          '/close-cashier',
          onlineOnlyPayload,
          'CLOSE_SHIFT',
        );
        print(
          "=== STEP 2: Sesudah executeWithOfflineSupport, result: $result ===",
        );
      } catch (e, stackTrace) {
        print("=== STEP 2 ERROR: Exception caught! $e ===");
        print("StackTrace: $stackTrace");
        result = {'offline': true};
      }

      final checkBefore =
          await (db.select(db.cashierSessionLocal)
            ..where((t) => t.localId.equals(localId!))).getSingleOrNull();

      print("Row ditemukan sebelum update: ${checkBefore != null}");
      print("Status sebelum update: ${checkBefore?.status}");
      print("localId di DB: ${checkBefore?.localId}");

      // Lakukan update dan tangkap jumlah row
      final rowsUpdated = await (db.update(db.cashierSessionLocal)
        ..where((t) => t.localId.equals(localId!))).write(
        CashierSessionLocalCompanion(
          status: const Value('closed'),
          endingCashAmount: Value(endingAmount),
          isSynced: Value(result['offline'] == false),
        ),
      );

      print("Rows updated: $rowsUpdated");

      await storage.delete(key: _cashierSessionKey);
      // Langsung pemicu sync background jika ada sinyal
      syncServices.processPendingRequests();

      return {'success': true, 'message': 'Sesi berhasil ditutup'};
    }

    // 3. Jika tetap null dan tidak punya serverId, baru kita menyerah
    if (localSessionData == null) {
      return {
        'success': false,
        'message': 'Data sesi tidak ditemukan di database maupun server.',
      };
    }

    // 4. Jalur Normal (Data Lokal Ada)
    final Map<String, dynamic> payload = {
      'cashier_session_id': (serverId != 0) ? serverId : localId,
      'local_id': localId,
      'outlet_id': localSessionData.outletId,
      'shift_end_time': DateTime.now().toIso8601String(),
      'ending_cash_amount': endingAmount,
      'total_sales_cash': localSessionData.totalSalesCash - refundCash,
      'total_sales_qris': localSessionData.totalSalesQris - refundQris,
      'total_sales_bank_transfer':
          localSessionData.totalSalesBankTransfer - refundBank,
      'total_sales_e_wallet':
          localSessionData.totalSalesEWallet - refundEWallet,
      'total_cash_in': localSessionData.totalCashIn,
      'total_cash_out': localSessionData.totalCashOut,
      'notes': 'Closed from Mobile Device',
    };

    Map<String, dynamic> result;
    try {
      result = await syncServices.executeWithOfflineSupport(
        '/close-cashier',
        payload,
        'CLOSE_SHIFT',
      );
      print(
        "=== STEP 2: Sesudah executeWithOfflineSupport, result: $result ===",
      );
    } catch (e, stackTrace) {
      print("=== STEP 2 ERROR: Exception caught! $e ===");
      print("StackTrace: $stackTrace");
      result = {'offline': true};
    }

    final checkBefore =
        await (db.select(db.cashierSessionLocal)
          ..where((t) => t.localId.equals(localId!))).getSingleOrNull();

    print("Row ditemukan sebelum update: ${checkBefore != null}");
    print("Status sebelum update: ${checkBefore?.status}");
    print("localId di DB: ${checkBefore?.localId}");

    // Hitung dulu Expected Cash secara terpisah agar bersih
    final double expectedCash =
        (localSessionData.startingCashAmount) +
        (localSessionData.totalSalesCash - refundCash) +
        (localSessionData.totalCashIn) -
        (localSessionData.totalCashOut);

    // Selisih = Apa yang diinput kasir - Apa yang seharusnya ada
    final double discrepancy = endingAmount - expectedCash;

    // Lakukan update dan tangkap jumlah row
    final rowsUpdated = await (db.update(db.cashierSessionLocal)
      ..where((t) => t.localId.equals(localId!))).write(
      CashierSessionLocalCompanion(
        status: const Value('closed'),
        endingCashAmount: Value(endingAmount),
        cashDifference: Value(discrepancy),
        isSynced: Value(result['offline'] == false),
      ),
    );

    print("Rows updated: $rowsUpdated");

    // Verifikasi final
    final afterUpdate =
        await (db.select(db.cashierSessionLocal)
          ..where((t) => t.localId.equals(localId!))).getSingleOrNull();

    print("=== VERIFIKASI FINAL ===");
    print("Status setelah update: ${afterUpdate?.status}");
    print("isSynced setelah update: ${afterUpdate?.isSynced}");

    // Update Drift jika datanya memang ada
    await (db.update(db.cashierSessionLocal)
      ..where((t) => t.localId.equals(localId!))).write(
      CashierSessionLocalCompanion(
        status: const Value('closed'),
        shiftEndTime: Value(DateTime.now()),
        isSynced: Value(result['offline'] == false),
      ),
    );

    await storage.delete(key: _cashierSessionKey);
    // Langsung pemicu sync background jika ada sinyal
    syncServices.processPendingRequests();

    return {'success': true, 'message': 'Berhasil menutup kasir'};
  }

  // Future<Map<String, dynamic>> cashMovement(
  //   String cashIn,
  //   String description,
  //   String type,
  // ) async {
  //   final headers = await services.getAuthHeaders();
  //   final user = await services.getUser();
  //   final outlet = await services.getOutlet();
  //   final cashier_session = await getCashierSession();

  //   var url = Uri.parse('${services.baseUrl}/cash-movement');

  //   try {
  //     final response = await http.post(
  //       url,
  //       body: jsonEncode({
  //         'cashier_session_id': cashier_session?.id,
  //         'user_id': user?.id,
  //         'outlet_id': outlet?.id,
  //         'type': type,
  //         'amount': cashIn,
  //         'description': description,
  //       }),
  //       headers: headers,
  //     );

  //     print(response.body);
  //     if (response.statusCode == 200 || response.statusCode == 201) {
  //       // 200 OK atau 201 Created
  //       Map<String, dynamic> responseData = json.decode(response.body);

  //       return {
  //         'success': true,
  //         'message': 'Berhasil melakukan buka kasir.',
  //         'data': responseData['data'],
  //       };
  //     } else {
  //       return {'success': false, 'message': response.body};
  //     }
  //   } catch (e) {
  //     print('Error during startingCashAmount API call: $e');
  //     return {'success': false, 'message': 'Terjadi kesalahan koneksi: $e'};
  //   }
  // }

  // Future<Map<String, dynamic>> cashMovement(
  //   String amount,
  //   String description,
  //   String type, {
  //   File? imageFile,
  //   String? category,
  // }) async {
  //   final user = await services.getUser();
  //   final outlet = await services.getOutlet();
  //   final session = await getCashierSession();

  //   if (session == null || session.localId == null) {
  //     return {'success': false, 'message': 'Sesi kasir tidak aktif'};
  //   }

  //   final double moveAmount = double.tryParse(amount) ?? 0;
  //   final now = DateTime.now();

  //   // Base payload
  //   final Map<String, dynamic> payload = {
  //     'cashier_session_id': session.id != 0 ? session.id : null,
  //     'local_id': session.localId,
  //     'user_id': user?.id,
  //     'outlet_id': outlet?.id,
  //     'type': type,
  //     'amount': moveAmount,
  //     'description': description,
  //     'created_at': now.toIso8601String(),
  //   };

  //   // Tambahkan category jika ada (untuk cash out)
  //   if (category != null) {
  //     payload['category'] = category;
  //   }

  //   // 1. Jika ada gambar, gunakan multipart request
  //   Map<String, dynamic> result;

  //   if (imageFile != null) {
  //     result = await _sendWithImage(payload, imageFile);
  //   } else {
  //     // Tanpa gambar, gunakan JSON biasa
  //     result = await syncServices.executeWithOfflineSupport(
  //       '/cash-movement',
  //       payload,
  //       'CLOSE_SHIFT',
  //     );
  //   }

  //   // 2. UPDATE TOTAL DI DRIFT
  //   try {
  //     if (type == 'in') {
  //       await db.updateSessionTotals(session.localId!, cashIn: moveAmount);
  //     } else {
  //       await db.updateSessionTotals(session.localId!, cashOut: moveAmount);
  //     }
  //   } catch (e) {
  //     print('Gagal mengupdate total di Drift: $e');
  //   }

  //   // Langsung pemicu sync background jika ada sinyal
  //   syncServices.processPendingRequests();

  //   return {
  //     'success': true,
  //     'message':
  //         result['offline']
  //             ? 'Pergerakan kas disimpan secara offline'
  //             : 'Berhasil mencatat pergerakan kas',
  //     'data': result['data'],
  //   };
  // }

  Future<Map<String, dynamic>> cashMovement(
    String amount,
    String description,
    String type, {
    File? imageFile,
    String? category,
  }) async {
    final user = await services.getUser();
    final outlet = await services.getOutlet();
    final session = await getCashierSession();

    if (session == null || session.localId == null) {
      return {'success': false, 'message': 'Sesi kasir tidak aktif'};
    }

    final double moveAmount = double.tryParse(amount) ?? 0;
    final now = DateTime.now();
    final String localId = const Uuid().v4(); // Generate UUID unik

    // 1. Handling Gambar (Pindahkan ke storage internal agar tidak hilang)
    String? permanentPath;
    if (imageFile != null) {
      permanentPath = await _saveImageToInternalStorage(imageFile);
    }

    // 2. SIMPAN KE TABEL LOKAL DRIFT (History)
    // Agar kasir bisa langsung melihat history pengeluaran meski offline
    try {
      await db
          .into(db.cashMovementsLocal)
          .insert(
            CashMovementsLocalCompanion.insert(
              localId: localId,
              cashierSessionId: Value(session.id),
              cashierSessionLocalId: Value(session.localId),
              outletId: outlet?.id ?? 0,
              userId: user?.id ?? 0,
              category: Value(category ?? 'other'),
              type: type,
              amount: moveAmount,
              description: description,
              localImagePath: Value(permanentPath),
              createdAt: now,
              isSynced: const Value(false),
            ),
          );
    } catch (e) {
      print("Gagal simpan history lokal: $e");
    }

    // 3. PREPARE PAYLOAD UNTUK SERVER
    final Map<String, dynamic> payload = {
      'local_id': localId,
      'cashier_session_id': session.id != 0 ? session.id : null,
      'cashier_session_local_id': session.localId,
      'user_id': user?.id,
      'outlet_id': outlet?.id,
      'type': type,
      'amount': moveAmount,
      'description': description,
      'category': category ?? 'other',
      'created_at': now.toIso8601String(),
      'local_image_path': permanentPath, // Digunakan worker untuk upload
      'is_multipart': imageFile != null,
    };

    // 4. EKSEKUSI SYNC SUPPORT
    final result = await syncServices.executeWithOfflineSupport(
      '/cash-movement',
      payload,
      'CASH_MOVEMENT',
    );

    // 5. UPDATE TOTAL DI SESSION (Sama seperti kode Anda sebelumnya)
    try {
      if (type == 'in') {
        await db.updateSessionTotals(session.localId!, cashIn: moveAmount);
      } else {
        // PASTIKAN ADA TULISAN 'cashOut:' DI SINI
        print('casshhh out : $moveAmount');
        await db.updateSessionTotals(session.localId!, cashOut: moveAmount);
      }

      // Jika langsung sukses online, tandai history lokal sebagai synced
      if (result['offline'] == false) {
        await (db.update(db.cashMovementsLocal)..where(
          (t) => t.localId.equals(localId),
        )).write(const CashMovementsLocalCompanion(isSynced: Value(true)));
      }
    } catch (e) {
      print('Gagal update total di Drift: $e');
    }

    syncServices.processPendingRequests();

    return {
      'success': true,
      'message': result['offline'] ? 'Tersimpan offline' : 'Berhasil dicatat',
      'data': result['data'],
    };
  }

  /// Fungsi untuk memindahkan file dari Temp/Gallery ke folder Privat Aplikasi
  Future<String> _saveImageToInternalStorage(File file) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final String extension = p.extension(file.path);
      final String fileName =
          'cash_move_${DateTime.now().millisecondsSinceEpoch}$extension';
      final String fullPath = p.join(
        directory.path,
        'cash_movements',
        fileName,
      );

      // Pastikan folder target ada
      final targetDir = Directory(p.join(directory.path, 'cash_movements'));
      if (!await targetDir.exists()) {
        await targetDir.create(recursive: true);
      }

      // Copy file ke folder privat
      final File newFile = await file.copy(fullPath);
      return newFile.path;
    } catch (e) {
      print("Gagal menyimpan file internal: $e");
      return file.path; // Fallback ke path asal jika gagal
    }
  }

  // Helper method untuk kirim dengan gambar
  // Future<Map<String, dynamic>> _sendWithImage(
  //   Map<String, dynamic> payload,
  //   File imageFile,
  // ) async {
  //   final url = Uri.parse('${services.baseUrl}/cash-movement');
  //   final headers = await services.getAuthHeaders();

  //   bool hasInternet = await InternetConnectionChecker.instance.hasConnection;

  //   if (hasInternet) {
  //     try {
  //       var request = http.MultipartRequest('POST', url);

  //       // Add headers (remove Content-Type, akan diset otomatis)
  //       headers.forEach((key, value) {
  //         if (key.toLowerCase() != 'content-type') {
  //           request.headers[key] = value;
  //         }
  //       });

  //       // Add fields dari payload
  //       payload.forEach((key, value) {
  //         request.fields[key] = value?.toString() ?? '';
  //       });

  //       // Add image file
  //       final mimeType = lookupMimeType(imageFile.path) ?? 'image/jpeg';
  //       final mimeTypeData = mimeType.split('/');

  //       request.files.add(
  //         await http.MultipartFile.fromPath(
  //           'receipt_image', // nama field di backend
  //           imageFile.path,
  //           contentType: MediaType(mimeTypeData[0], mimeTypeData[1]),
  //         ),
  //       );

  //       final streamedResponse = await request.send().timeout(
  //         const Duration(seconds: 30),
  //       );
  //       final response = await http.Response.fromStream(streamedResponse);

  //       if (response.statusCode == 200 || response.statusCode == 201) {
  //         return {
  //           'offline': false,
  //           'success': true,
  //           'data': jsonDecode(response.body)['data'],
  //         };
  //       } else {
  //         print("Server Error ${response.statusCode}");
  //         // Simpan ke offline queue dengan image path
  //         await _saveToOfflineQueueWithImage(payload, imageFile);
  //         return {
  //           'offline': true,
  //           'success': true,
  //           'data': {'transaction': payload},
  //         };
  //       }
  //     } catch (e) {
  //       print("Network Error/Timeout: $e");
  //       await _saveToOfflineQueueWithImage(payload, imageFile);
  //       return {
  //         'offline': true,
  //         'success': true,
  //         'data': {'transaction': payload},
  //       };
  //     }
  //   } else {
  //     // Offline
  //     await _saveToOfflineQueueWithImage(payload, imageFile);
  //     return {
  //       'offline': true,
  //       'success': true,
  //       'data': {'transaction': payload},
  //     };
  //   }
  // }

  // // Helper untuk simpan dengan image path
  // Future<void> _saveToOfflineQueueWithImage(
  //   Map<String, dynamic> payload,
  //   File imageFile,
  // ) async {
  //   // Simpan path gambar ke payload
  //   payload['receipt_image'] = imageFile.path;

  //   await syncServices.addToPendingQueue(
  //     '/cash-movement',
  //     jsonEncode(payload),
  //     'CLOSE_SHIFT',
  //   );
  // }
}
