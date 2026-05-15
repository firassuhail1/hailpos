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

  /// Pull active session dari server (including transactions dan cash movements)
  /// Dipakai saat tablet replacement
  Future<CashierSession?> pullActiveSessionFromServer(
    int userId,
    int outletId,
  ) async {
    try {
      final response = await http
          .get(
            Uri.parse(
              "${services.baseUrl}/cek-active-session-by-user/$userId?outlet_id=$outletId",
            ),
            headers: await services.getAuthHeaders(),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        print('Response pull: ${response.body}');
        final jsonData = jsonDecode(response.body);
        if (jsonData['data'] != null) {
          final sessionData = jsonData['data'];
          final now = DateTime.now();

          // 1. Save session ke local DB
          await db
              .into(db.cashierSessionLocal)
              .insert(
                CashierSessionLocalCompanion.insert(
                  localId: Value(sessionData['local_id'] ?? ''),
                  serverId: Value(sessionData['id']),
                  userId: sessionData['user_id'],
                  outletId: sessionData['outlet_id'],
                  shiftStartTime: DateTime.parse(
                    sessionData['shift_start_time'],
                  ),
                  shiftEndTime: Value(
                    parseDateTime(sessionData['shift_end_time']),
                  ),
                  startingCashAmount:
                      double.tryParse(
                        sessionData['starting_cash_amount']?.toString() ?? '0',
                      ) ??
                      0,
                  endingCashAmount: Value(
                    parseDouble(sessionData['ending_cash_amount']),
                  ),
                  // ✅ Update field summary dari server
                  totalSalesCash: Value(
                    parseDouble(sessionData['total_sales_cash']),
                  ),
                  totalSalesEWallet: Value(
                    parseDouble(sessionData['total_sales_e_wallet']),
                  ),
                  totalSalesBankTransfer: Value(
                    parseDouble(sessionData['total_sales_bank_transfer']),
                  ),
                  totalSalesQris: Value(
                    parseDouble(sessionData['total_sales_qris']),
                  ),
                  totalCashIn: Value(parseDouble(sessionData['total_cash_in'])),
                  totalCashOut: Value(
                    parseDouble(sessionData['total_cash_out']),
                  ),
                  cashDifference: Value(
                    parseDouble(sessionData['cash_difference']),
                  ),
                  notes: Value(sessionData['notes']?.toString()),
                  status: Value(sessionData['status'] ?? 'open'),
                  createdAt: now,
                  updatedAt: now,
                  isSynced: const Value(true),
                ),
              );

          // 2. Save transactions
          final List<dynamic>? txList = sessionData['transaksi'];
          if (txList != null) {
            for (var t in txList) {
              final itemJson = jsonEncode(t['items'] ?? []);
              await db
                  .into(db.transactionsLocal)
                  .insert(
                    TransactionsLocalCompanion.insert(
                      transactionCode: t['transaction_code'] ?? '',
                      id: Value(t['id']),
                      cashierSessionId: sessionData['id'],
                      cashierSessionLocalId: Value(
                        sessionData['local_id'] ?? '',
                      ),
                      outletId: sessionData['outlet_id'],
                      userId: sessionData['user_id'],
                      customerName: Value(t['customer_name']),
                      tableNumber: Value(t['table_number']),
                      orderType: t['order_type'] ?? 'dine_in',
                      subtotal: Value(
                        double.tryParse(t['subtotal']?.toString() ?? '0') ?? 0,
                      ),
                      discount: Value(
                        double.tryParse(t['discount']?.toString() ?? '0') ?? 0,
                      ),
                      taxAmount: Value(
                        double.tryParse(t['tax_amount']?.toString() ?? '0') ??
                            0, // Hapus spasi di 'tax_amount'
                      ),
                      serviceChargeAmount: Value(
                        double.tryParse(
                              t['service_charge_amount']?.toString() ?? '0',
                            ) ??
                            0, // Hapus spasi di 'service_charge_amount'
                      ),
                      totalAmount:
                          double.tryParse(
                            t['total_amount']?.toString() ?? '0',
                          ) ??
                          0,
                      paymentMethod: t['payment_method'] ?? 'cash',
                      amountPaid:
                          double.tryParse(
                            t['cash_amount']?.toString() ??
                                t['amount_paid']?.toString() ??
                                '0',
                          ) ??
                          0,
                      changeAmount: Value(
                        double.tryParse(
                              t['change_amount']?.toString() ?? '0',
                            ) ??
                            0.0,
                      ),
                      status: t['status'] ?? 'completed',
                      itemsJson: itemJson,
                      createdAt: DateTime.parse(t['created_at']),
                      updatedAt: DateTime.parse(t['updated_at']),
                    ),
                  );
            }
          }

          // 3. Save cash movements
          final List<dynamic>? cmList = sessionData['cash_movement'];
          if (cmList != null) {
            for (var cm in cmList) {
              await db
                  .into(db.cashMovementsLocal)
                  .insert(
                    CashMovementsLocalCompanion.insert(
                      localId: cm['local_id'] ?? '',
                      serverId: Value(cm['id']),
                      cashierSessionId: Value(sessionData['id']),
                      cashierSessionLocalId: Value(
                        sessionData['local_id'] ?? '',
                      ),
                      outletId: sessionData['outlet_id'],
                      userId: sessionData['user_id'],
                      category: Value(cm['category'] ?? 'initial_deposit'),
                      type: cm['type'] ?? 'in',
                      amount:
                          double.tryParse(cm['amount']?.toString() ?? '0') ?? 0,
                      description: cm['description'] ?? '',
                      isSynced: const Value(true),
                      createdAt: DateTime.parse(cm['created_at']),
                    ),
                  );
            }
          }

          return CashierSession.fromJson(sessionData);
        }
      }
      return null;
    } catch (e) {
      print('Error pullActiveSessionFromServer: $e');
      return null;
    }
  }

  Future<void> pullSessionRelations(int serverId, String? localId) async {
    try {
      print('🔄 Pull transaksi & cash movement untuk sesi $serverId...');

      final response = await http
          .get(
            Uri.parse(
              "${services.baseUrl}/cashier-sessions/$serverId/with-relations",
            ),
            headers: await services.getAuthHeaders(),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        final sessionData = jsonData['data'];
        if (sessionData == null) return;

        // ✅ Update summary sesi dari server
        await (db.update(db.cashierSessionLocal)
          ..where((t) => t.localId.equals(localId ?? ''))).write(
          CashierSessionLocalCompanion(
            totalSalesCash: Value(_toDouble(sessionData['total_sales_cash'])),
            totalSalesEWallet: Value(
              _toDouble(sessionData['total_sales_e_wallet']),
            ),
            totalSalesBankTransfer: Value(
              _toDouble(sessionData['total_sales_bank_transfer']),
            ),
            totalSalesQris: Value(_toDouble(sessionData['total_sales_qris'])),
            totalCashIn: Value(_toDouble(sessionData['total_cash_in'])),
            totalCashOut: Value(_toDouble(sessionData['total_cash_out'])),
            cashDifference: Value(_toDouble(sessionData['cash_difference'])),
            endingCashAmount: Value(
              _toDouble(sessionData['ending_cash_amount']),
            ),
            shiftEndTime: Value(_toDateTime(sessionData['shift_end_time'])),
            notes: Value(sessionData['notes']?.toString()),
            updatedAt: Value(
              _toDateTime(sessionData['updated_at']) ?? DateTime.now(),
            ),
          ),
        );

        // ✅ Save transaksi
        final List<dynamic>? txList = sessionData['transaksi'];
        if (txList != null) {
          for (var t in txList) {
            final rawItems =
                t['items'] ?? t['transaction_details'] ?? t['details'] ?? [];
            final itemJson = jsonEncode(rawItems);

            print(
              '🧾 Transaksi ${t['transaction_code']}: ${(rawItems as List).length} items',
            );

            try {
              final existing =
                  await (db.select(db.transactionsLocal)..where(
                    (r) =>
                        r.transactionCode.equals(t['transaction_code'] ?? ''),
                  )).getSingleOrNull();

              if (existing != null) {
                final existingItems = jsonDecode(existing.itemsJson) as List;
                if (existingItems.isEmpty && rawItems.isNotEmpty) {
                  print(
                    '🔄 Update itemsJson untuk transaksi ${t['transaction_code']}',
                  );
                  await (db.update(db.transactionsLocal)..where(
                    (r) =>
                        r.transactionCode.equals(t['transaction_code'] ?? ''),
                  )).write(
                    TransactionsLocalCompanion(
                      itemsJson: Value(itemJson),
                      subtotal: Value(
                        double.tryParse(t['subtotal']?.toString() ?? '0') ?? 0,
                      ),
                      discount: Value(
                        double.tryParse(t['discount']?.toString() ?? '0') ?? 0,
                      ),
                      taxAmount: Value(
                        double.tryParse(t['tax_amount']?.toString() ?? '0') ??
                            0,
                      ),
                      serviceChargeAmount: Value(
                        double.tryParse(
                              t['service_charge_amount']?.toString() ?? '0',
                            ) ??
                            0,
                      ),
                      totalAmount: Value(
                        double.tryParse(t['total_amount']?.toString() ?? '0') ??
                            0,
                      ),
                      amountPaid: Value(
                        double.tryParse(t['amount_paid']?.toString() ?? '0') ??
                            0,
                      ),
                      changeAmount: Value(
                        double.tryParse(
                              t['change_amount']?.toString() ?? '0',
                            ) ??
                            0,
                      ),
                      status: Value(t['status'] ?? 'completed'),
                      updatedAt: Value(DateTime.parse(t['updated_at'])),
                    ),
                  );
                } else {
                  print(
                    '⏭️ Skip transaksi ${t['transaction_code']} — sudah ada & items lengkap',
                  );
                }
              } else {
                await db
                    .into(db.transactionsLocal)
                    .insert(
                      TransactionsLocalCompanion.insert(
                        transactionCode: t['transaction_code'] ?? '',
                        id: Value(t['id']),
                        cashierSessionId: sessionData['id'],
                        cashierSessionLocalId: Value(localId ?? ''),
                        outletId: sessionData['outlet_id'],
                        userId: Value(sessionData['user_id']),
                        orderType: t['order_type'] ?? 'dine_in',
                        subtotal: Value(
                          double.tryParse(t['subtotal']?.toString() ?? '0') ??
                              0,
                        ),
                        discount: Value(
                          double.tryParse(t['discount']?.toString() ?? '0') ??
                              0,
                        ),
                        taxAmount: Value(
                          double.tryParse(t['tax_amount']?.toString() ?? '0') ??
                              0,
                        ),
                        serviceChargeAmount: Value(
                          double.tryParse(
                                t['service_charge_amount']?.toString() ?? '0',
                              ) ??
                              0,
                        ),
                        totalAmount:
                            double.tryParse(
                              t['total_amount']?.toString() ?? '0',
                            ) ??
                            0,
                        paymentMethod: t['payment_method'] ?? 'cash',
                        amountPaid:
                            double.tryParse(
                              t['amount_paid']?.toString() ?? '0',
                            ) ??
                            0,
                        changeAmount: Value(
                          double.tryParse(
                                t['change_amount']?.toString() ?? '0',
                              ) ??
                              0,
                        ),
                        status: Value(t['status'] ?? 'completed'),
                        itemsJson: itemJson,
                        createdAt: DateTime.parse(t['created_at']),
                        updatedAt: DateTime.parse(t['updated_at']),
                      ),
                    );
                print('✅ Insert transaksi ${t['transaction_code']}');
              }

              // ✅ Populate transactionItemsLocal
              await _saveTransactionItems(
                transactionCode: t['transaction_code'] ?? '',
                rawItems: rawItems,
              );
            } catch (e) {
              print('⚠️ Error transaksi ${t['transaction_code']}: $e');
            }
          }
          print('✅ ${txList.length} transaksi selesai diproses.');
        }

        // ✅ Save cash movements
        final List<dynamic>? cmList = sessionData['cash_movement'];
        if (cmList != null) {
          for (var cm in cmList) {
            try {
              final existing =
                  await (db.select(db.cashMovementsLocal)..where(
                    (r) =>
                        r.localId.equals(cm['local_id'] ?? cm['id'].toString()),
                  )).getSingleOrNull();

              if (existing != null) {
                print('⏭️ Skip cash movement ${cm['id']} — sudah ada');
                continue;
              }

              await db
                  .into(db.cashMovementsLocal)
                  .insert(
                    CashMovementsLocalCompanion.insert(
                      localId: cm['local_id'] ?? cm['id'].toString(),
                      serverId: Value(cm['id']),
                      cashierSessionId: Value(sessionData['id']),
                      cashierSessionLocalId: Value(localId ?? ''),
                      outletId: sessionData['outlet_id'],
                      userId: sessionData['user_id'],
                      category: Value(cm['category'] ?? 'other'),
                      type: cm['type'] ?? 'in',
                      amount:
                          double.tryParse(cm['amount']?.toString() ?? '0') ?? 0,
                      description: cm['description'] ?? '',
                      isSynced: const Value(true),
                      createdAt: DateTime.parse(cm['created_at']),
                    ),
                  );
              print('✅ Insert cash movement ${cm['id']}');
            } catch (e) {
              print('⚠️ Error cash movement ${cm['id']}: $e');
            }
          }
          print('✅ ${cmList.length} cash movement selesai diproses.');
        }
      }
    } catch (e) {
      print('Error pullSessionRelations: $e');
    }
  }

  /// Cek ke server apakah sesi lokal yang isSynced masih aktif
  /// Dipanggil saat device online
  Future<void> validateLocalSessionStatus() async {
    try {
      // Ambil userId dulu dari storage
      final userJson = await storage.read(key: '_user');
      if (userJson == null) return;
      final userId = jsonDecode(userJson)['id'] as int?;
      if (userId == null) return;

      final localSession = await db.getActiveSession(userId: userId);

      // Hanya validasi sesi yang datang dari server (isSynced: true)
      if (localSession == null || !localSession.isSynced) return;

      final serverId = localSession.serverId;
      if (serverId == null) return;

      print('🔍 Memvalidasi status sesi $serverId ke server...');

      final response = await http
          .get(
            Uri.parse("${services.baseUrl}/cashier-sessions/$serverId/status"),
            headers: await services.getAuthHeaders(),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        final serverStatus = jsonData['data']?['status'] as String?;

        if (serverStatus != null && serverStatus != 'open') {
          print(
            '⚠️ Sesi $serverId sudah $serverStatus di server. Menutup lokal...',
          );

          final data = jsonData['data'];

          await (db.update(db.cashierSessionLocal)
            ..where((t) => t.id.equals(localSession.id))).write(
            CashierSessionLocalCompanion(
              status: Value(serverStatus),
              shiftEndTime: Value(_toDateTime(data?['shift_end_time'])),
              endingCashAmount: Value(_toDouble(data?['ending_cash_amount'])),
              totalSalesCash: Value(_toDouble(data?['total_sales_cash'])),
              totalSalesEWallet: Value(
                _toDouble(data?['total_sales_e_wallet']),
              ),
              totalSalesBankTransfer: Value(
                _toDouble(data?['total_sales_bank_transfer']),
              ),
              totalSalesQris: Value(_toDouble(data?['total_sales_qris'])),
              totalCashIn: Value(_toDouble(data?['total_cash_in'])),
              totalCashOut: Value(_toDouble(data?['total_cash_out'])),
              cashDifference: Value(_toDouble(data?['cash_difference'])),
              notes: Value(data?['notes']?.toString()),
              isSynced: const Value(true),
              updatedAt: Value(
                _toDateTime(data?['updated_at']) ?? DateTime.now(),
              ),
            ),
          );

          print('✅ Status sesi lokal diperbarui ke: $serverStatus');
        } else {
          print('✅ Sesi $serverId masih aktif di server.');
        }
      } else if (response.statusCode == 404) {
        // Sesi tidak ditemukan di server → tutup lokal
        print(
          '⚠️ Sesi $serverId tidak ditemukan di server (404). Menutup lokal...',
        );

        await (db.update(db.cashierSessionLocal)
          ..where((t) => t.id.equals(localSession.id))).write(
          const CashierSessionLocalCompanion(
            status: Value('closed'),
            isSynced: Value(true),
          ),
        );
      }
    } catch (e, stackTrace) {
      print('⚠️ Gagal validasi status sesi ke server: $e');
      print('⚠️ Gagal validasi status sesi ke server: $stackTrace');
    }
  }

  Future<void> pullNewTransactions({
    required int serverId,
    String? localId,
    int afterTransactionId = 0,
  }) async {
    try {
      print(
        '🔍 Pull transaksi baru setelah id: $afterTransactionId untuk sesi $serverId...',
      );

      final response = await http
          .get(
            Uri.parse(
              "${services.baseUrl}/cashier-sessions/$serverId/new-transactions?after_id=$afterTransactionId",
            ),
            headers: await services.getAuthHeaders(),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        final List<dynamic>? txList = jsonData['data'];

        if (txList == null || txList.isEmpty) {
          print('📭 Tidak ada transaksi baru.');
          return;
        }

        print('📥 ${txList.length} transaksi baru ditemukan, menyimpan...');

        for (var t in txList) {
          try {
            final rawItems =
                t['items'] ?? t['transaction_details'] ?? t['details'] ?? [];

            await db
                .into(db.transactionsLocal)
                .insert(
                  TransactionsLocalCompanion.insert(
                    transactionCode: t['transaction_code']?.toString() ?? '',
                    id: Value(_parseInt(t['id']) ?? 0),
                    cashierSessionId: serverId,
                    cashierSessionLocalId: Value(localId ?? ''),
                    outletId: _parseInt(t['outlet_id']) ?? 0,
                    userId: Value(_parseInt(t['user_id'])),
                    customerName: Value(t['customer_name']?.toString()),
                    tableNumber: Value(t['table_number']?.toString()),
                    orderType: t['order_type']?.toString() ?? 'dine_in',
                    subtotal: Value(_parseDouble(t['subtotal'])),
                    discount: Value(_parseDouble(t['discount'])),
                    taxAmount: Value(_parseDouble(t['tax_amount'])),
                    serviceChargeAmount: Value(
                      _parseDouble(t['service_charge_amount']),
                    ),
                    totalAmount: _parseDouble(t['total_amount']),
                    paymentMethod: t['payment_method']?.toString() ?? 'cash',
                    amountPaid: _parseDouble(t['amount_paid']),
                    changeAmount: Value(_parseDouble(t['change_amount'])),
                    status: Value(t['status']?.toString() ?? 'completed'),
                    itemsJson: jsonEncode(rawItems),
                    createdAt:
                        _parseDateTime(t['created_at']) ?? DateTime.now(),
                    updatedAt:
                        _parseDateTime(t['updated_at']) ?? DateTime.now(),
                  ),
                  mode: InsertMode.insertOrIgnore,
                );

            // ✅ Populate transactionItemsLocal
            await _saveTransactionItems(
              transactionCode: t['transaction_code']?.toString() ?? '',
              rawItems: rawItems,
            );

            print('✅ Transaksi ${t['transaction_code']} disimpan.');
          } catch (e) {
            print('⚠️ Skip transaksi ${t['transaction_code']}: $e');
          }
        }

        await _updateSessionSummaryFromServer(serverId, localId);
        print('✅ ${txList.length} transaksi baru berhasil disimpan.');
      }
    } catch (e) {
      print('⚠️ pullNewTransactions error: $e');
    }
  }

  Future<void> _saveTransactionItems({
    required String transactionCode,
    required List<dynamic> rawItems,
  }) async {
    if (rawItems.isEmpty) return;

    for (var item in rawItems) {
      try {
        await db
            .into(db.transactionItemsLocal)
            .insert(
              TransactionItemsLocalCompanion.insert(
                transactionCode: transactionCode,
                productId: Value(_parseInt(item['product_id'])),
                productVariantId: Value(_parseInt(item['product_variant_id'])),
                productName:
                    item['product_name']?.toString() ??
                    item['nama_product']?.toString() ??
                    '',
                variantName: Value(item['variant_name']?.toString()),
                basePrice: _parseDouble(item['base_price']),
                sellingPrice: _parseDouble(item['selling_price']),
                costPrice: Value(_parseDouble(item['cost_price'])),
                quantity: _parseDouble(item['quantity']),
                taxAmount: Value(_parseDouble(item['tax_amount'])),
                serviceChargeAmount: Value(
                  _parseDouble(item['service_charge_amount']),
                ),
                subtotal: _parseDouble(item['subtotal']),
                totalAmount: Value(_parseDouble(item['total_amount'])),
                createdAt: _parseDateTime(item['created_at']) ?? DateTime.now(),
              ),
              mode: InsertMode.insertOrIgnore,
            );
      } catch (e) {
        print('⚠️ Error insert transaction item ${item['product_name']}: $e');
      }
    }

    print(
      '✅ ${rawItems.length} items disimpan untuk transaksi $transactionCode',
    );
  }

  Future<void> _updateSessionSummaryFromServer(
    int serverId,
    String? localId,
  ) async {
    try {
      if (localId == null) return;

      final response = await http
          .get(
            Uri.parse("${services.baseUrl}/cashier-sessions/$serverId/status"),
            headers: await services.getAuthHeaders(),
          )
          .timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        final data = jsonData['data'];
        if (data == null) return;

        await (db.update(db.cashierSessionLocal)
          ..where((t) => t.localId.equals(localId))).write(
          CashierSessionLocalCompanion(
            totalSalesCash: Value(_toDouble(data['total_sales_cash'])),
            totalSalesEWallet: Value(_toDouble(data['total_sales_e_wallet'])),
            totalSalesBankTransfer: Value(
              _toDouble(data['total_sales_bank_transfer']),
            ),
            totalSalesQris: Value(_toDouble(data['total_sales_qris'])),
            totalCashIn: Value(_toDouble(data['total_cash_in'])),
            totalCashOut: Value(_toDouble(data['total_cash_out'])),
            updatedAt: Value(DateTime.now()),
          ),
        );

        print('✅ Summary sesi berhasil diupdate dari server.');
      }
    } catch (e) {
      print('⚠️ Update summary error: $e');
    }
  }

  int? _parseInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    return int.tryParse(value.toString());
  }

  double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString()) ?? 0.0;
  }

  DateTime? _parseDateTime(dynamic value) {
    if (value == null) return null;
    try {
      return DateTime.parse(value.toString());
    } catch (_) {
      return null;
    }
  }

  // Taruh di atas fungsi validateLocalSessionStatus, atau jadikan private method di class
  double _toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  DateTime? _toDateTime(dynamic value) {
    if (value == null) return null;
    try {
      return DateTime.parse(value.toString());
    } catch (_) {
      return null;
    }
  }

  double parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  DateTime? parseDateTime(dynamic value) {
    if (value == null) return null;
    try {
      return DateTime.parse(value.toString());
    } catch (_) {
      return null;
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
