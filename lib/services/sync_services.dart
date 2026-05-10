import 'dart:convert';
import 'package:drift/drift.dart';
import 'package:flutter/material.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';
import 'package:pos/database/local_database.dart';
import 'package:pos/main.dart';
import 'package:pos/models/Outlet.dart';
import 'package:pos/services/services.dart';
import 'package:pos/services/cashier_session_services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

class SyncServices {
  final MainServices services = MainServices();
  final db = localDb;
  final storage = FlutterSecureStorage();

  // Letakkan di level class ArusKasServices atau SyncService
  bool _isSyncing = false;

  Future<void> processPendingRequests() async {
    // 1. Kunci agar tidak berjalan ganda
    if (_isSyncing) {
      print("⏳ Sinkronisasi sedang berjalan, mengabaikan request baru.");
      return;
    }

    // 2. Cek Internet
    bool hasInternet = await InternetConnectionChecker.instance.hasConnection;
    if (!hasInternet) {
      print("🌐 Tidak ada koneksi, sinkronisasi dibatalkan.");
      return;
    }

    _isSyncing = true;
    print("🚀 Memulai sinkronisasi: Mengambil antrean...");

    try {
      // 3. Ambil antrean urut (FIFO)
      final queue =
          await (db.select(db.pendingRequest)..orderBy([
            (t) => OrderingTerm(expression: t.id, mode: OrderingMode.asc),
          ])).get();

      if (queue.isEmpty) {
        print("📭 Antrean kosong.");

        // CEK DANPULL ACTIVE SESSION SAAT INTERNET NYALA
        await _checkAndPullActiveSession();

        // ✅ TAMBAHAN: Validasi status sesi yang sudah ada di lokal
        await _validateActiveSessionStatus();

        _isSyncing = false;
        return;
      }

      final headers = await services.getAuthHeaders();

      // 4. Loop menggunakan For-In (Sequential)
      for (var request in queue) {
        try {
          print(
            "📤 Mengirim [${request.category}] ID:${request.id} ke ${request.url}",
          );

          final response = await http
              .post(
                Uri.parse('${services.baseUrl}${request.url}'),
                headers: headers,
                body: request.body,
              )
              .timeout(const Duration(seconds: 30));

          print(
            "📩 Respon Server [${response.statusCode}] untuk ID:${request.id}",
          );

          if (response.statusCode == 200 || response.statusCode == 201) {
            // ✅ SUKSES: Hapus dari DB Lokal
            await (db.delete(db.pendingRequest)
              ..where((t) => t.id.equals(request.id))).go();

            if (request.category == 'CLOSE_SHIFT') {
              await _updateLocalSessionSynced(request.body);
            }

            print("✅ Berhasil Sinkron ID:${request.id}");

            // PENTING: Jeda agar server punya waktu commit database
            await Future.delayed(const Duration(milliseconds: 1000));
          } else if (response.statusCode == 422) {
            final responseData = jsonDecode(response.body);
            String message = responseData['message']?.toLowerCase() ?? "";

            // 1. CEK KHUSUS: Apakah ini benar-benar error duplikat yang lolos dari bypass?
            if (message.contains("already taken") ||
                message.contains("duplicate")) {
              print(
                "♻️ Kasus Langka: Server bypass gagal tapi DB menolak duplikat. Hapus antrean ID:${request.id}",
              );
              await _deleteFromLocal(request.id);
              continue; // Lanjut ke item berikutnya karena data ini "aman" (sudah ada di server)
            }

            // ⚠️ ERROR VALIDASI (Misal: Session Invalid)
            print("❌ Gagal Validasi (422): ${response.body}");

            // JANGAN hapus antrean, tapi BERHENTI (break).
            // Kenapa break? Karena kalau Cash (ID 5) gagal karena session invalid,
            // QRIS (ID 6) dan Close (ID 7) pasti akan gagal juga.
            // Kita tunggu sampai user memperbaiki kondisi atau sinkron berikutnya.
            break;
          } else if (response.statusCode == 400 || response.statusCode == 404) {
            // 🗑️ ERROR PERMANEN (Request salah/Data tidak ada)
            // Hapus saja supaya tidak menyumbat antrean selamanya
            print(
              "🗑️ Menghapus antrean ID:${request.id} karena error permanen.",
            );
            await (db.delete(db.pendingRequest)
              ..where((t) => t.id.equals(request.id))).go();
          } else {
            // 🚨 SERVER ERROR (500, dll)
            print("🚨 Server Error: ${response.statusCode}. Berhenti sejenak.");

            final snack = SnackBar(
              content: Text(
                "Sedang melakukan sinkronisasi data dari offline ke online, tetapi ${jsonDecode(response.body)['message']}",
              ),
              backgroundColor: Colors.red,
            );

            snackbarKey.currentState?.showSnackBar(snack);

            break;
          }
        } catch (e) {
          print("📡 Gangguan Jaringan/Timeout pada ID:${request.id}: $e");
          // Jika jaringan putus di tengah-tengah, berhenti total loopnya.
          break;
        }
      }
    } catch (e) {
      print("💥 Critical Error pada processPendingRequests: $e");
    } finally {
      _isSyncing = false; // Buka kunci
      print("🏁 Proses sinkronisasi selesai.");
    }
  }

  Future<void> _deleteFromLocal(int id) async {
    await (db.delete(db.pendingRequest)..where((t) => t.id.equals(id))).go();
  }

  // Fungsi pembantu untuk update status lokal
  Future<void> _updateLocalSessionSynced(String body) async {
    try {
      final bodyData = jsonDecode(body);
      final rawLocalId = bodyData['local_id'];

      if (rawLocalId != null) {
        // PERBAIKAN: Konversi string/dynamic ke int secara aman
        final int? localId = int.tryParse(rawLocalId.toString());

        if (localId != null) {
          await (db.update(db.cashierSessionLocal)..where(
            (t) => t.id.equals(localId),
          )).write(const CashierSessionLocalCompanion(isSynced: Value(true)));
          print("Sesi $localId berhasil di-sync ke lokal database.");
        }
      }
    } catch (e) {
      print("Gagal update isSynced: $e");
    }
  }

  /// Wrapper yang memanggil validasi dari CashierSessionServices
  Future<void> _validateActiveSessionStatus() async {
    try {
      final cashierService = CashierSessionServices();
      await cashierService.validateLocalSessionStatus();
    } catch (e) {
      print('Error saat _validateActiveSessionStatus: $e');
    }
  }

  // // Fungsi pembantu agar kode lebih rapi
  // Future<void> _updateLocalSessionStatus(String body) async {
  //   try {
  //     final bodyData = jsonDecode(body);
  //     final localId = bodyData['local_id'];
  //     if (localId != null) {
  //       await (db.update(db.cashierSessionLocal)..where(
  //         (t) => t.id.equals(localId as int),
  //       )).write(const CashierSessionLocalCompanion(isSynced: Value(true)));
  //     }
  //   } catch (e) {
  //     print("Gagal update isSynced: $e");
  //   }
  // }

  Future<Map<String, dynamic>> executeWithOfflineSupport(
    String endpoint,
    Map<String, dynamic> payload, // Payload asli dari UI
    String category,
  ) async {
    // final url = Uri.parse('${services.baseUrl}$endpoint');
    // final headers = await services.getAuthHeaders();
    final String body = jsonEncode(payload);

    // bool hasInternet = await InternetConnectionChecker.instance.hasConnection;

    // Mutlak Offline
    await addToPendingQueue(endpoint, body, category);
    // 🆕 MODIFIKASI: Kembalikan payload
    return {
      'offline': true,
      'success': true,
      'data': {'transaction': payload},
    };
  }

  // --- FUNGSI HELPER SIMPAN KE TABEL PENDING ---
  Future<void> addToPendingQueue(
    String url,
    String body,
    String category,
  ) async {
    try {
      print("DEBUG: Mencoba insert ke PendingRequest... URL: $url");

      final id = await db
          .into(db.pendingRequest)
          .insert(
            PendingRequestCompanion.insert(
              url: url,
              body: body,
              category: category,
              createdAt: DateTime.now(),
            ),
          );
      print("✅ Berhasil mengamankan [$category] ke antrean offline.");
      print("DEBUG: Berhasil masuk tabel Pending dengan ID: $id");
    } catch (e) {
      print("DEBUG: Gagal Insert ke Drift! Error: $e");
      print("❌ GAGAL menyimpan ke antrean: $e");
    }
  }

  Future<void> syncOutletLogoToLocal(Outlet outletData) async {
    final int srvId = outletData.id; // ID asli dari backend
    final String? imageUrl = outletData.image;

    if (imageUrl == null || imageUrl.isEmpty) return;

    try {
      // 1. Simpan/Update data teks dulu tanpa logoBytes
      await db
          .into(db.outletsLocal)
          .insertOnConflictUpdate(
            OutletsLocalCompanion(
              id: Value(srvId),
              name: Value(outletData.outletName),
              outletCode: Value(outletData.outletCode),
              locationType: Value(outletData.locationType),
              image: Value(imageUrl),
              // logoBytes jangan diisi dulu di sini agar data teks aman
            ),
          );

      // 2. Baru coba download gambarnya
      final response = await http
          .get(Uri.parse(imageUrl))
          .timeout(
            const Duration(seconds: 60),
          ); // Beri waktu lebih lama sedikit

      if (response.statusCode == 200) {
        final Uint8List bytes = response.bodyBytes;

        // 3. Update HANYA logoBytes jika download berhasil
        await (db.update(db.outletsLocal)..where(
          (t) => t.id.equals(srvId),
        )).write(OutletsLocalCompanion(logoBytes: Value(bytes)));

        print("✅ Logo Outlet ID $srvId berhasil disimpan.");
      }
    } catch (e) {
      // Jika timeout, data teks tetap sudah aman tersimpan di langkah 1
      print(
        "⚠️ Logo gagal diunduh (Timeout/Error), tapi data outlet tetap tersimpan.",
      );
    }
  }

  /// Cek dan pull sesi aktif dari server saat internet nyala
  /// Untuk handle tablet replacement saat shift terbuka
  Future<void> _checkAndPullActiveSession() async {
    print('masuk ke pull');
    try {
      final userJson = await storage.read(key: '_user');
      final outletJson = await storage.read(key: '_outlet');

      if (userJson == null || outletJson == null) return;

      final user = jsonDecode(userJson);
      final outlet = jsonDecode(outletJson);
      final userId = user['id'] as int?;
      final outletId = outlet['id'] as int?;

      print('👤 userId dari storage: $userId');

      if (userId == null || outletId == null) return;

      // ==================== LAPIS 1 ====================
      // Ada sesi open di lokal
      final activeSession = await db.getActiveSession(userId: userId);
      if (activeSession != null) {
        if (activeSession.serverId == null) {
          print('⚠️ Sesi open tapi serverId null, tidak bisa sync transaksi.');
          return;
        }

        // ✅ Ambil transaksi lokal terakhir berdasarkan id server (bukan drift id)
        final lastLocalTrx =
            await (db.select(db.transactionsLocal)
                  ..where(
                    (t) => t.cashierSessionLocalId.equals(
                      activeSession.localId ?? '',
                    ),
                  )
                  ..orderBy([
                    (t) =>
                        OrderingTerm(expression: t.id, mode: OrderingMode.desc),
                  ])
                  ..limit(1))
                .getSingleOrNull();

        // Ambil server id dari transaksi lokal terakhir
        // id di transactionsLocal adalah server id (karena kita insert dengan Value(t['id']))
        final lastLocalTrxServerId = lastLocalTrx?.id ?? 0;

        print(
          '🔍 Sesi open, cek transaksi baru setelah server id: $lastLocalTrxServerId',
        );

        final cashierService = CashierSessionServices();
        await cashierService.pullNewTransactions(
          serverId: activeSession.serverId!,
          localId: activeSession.localId,
          afterTransactionId: lastLocalTrxServerId,
        );
        return;
      }

      // ==================== LAPIS 2 ====================
      // Cek sesi synced terakhir (apapun statusnya)
      final lastSyncedSession =
          await (db.select(db.cashierSessionLocal)
                ..where(
                  (t) =>
                      t.userId.equals(userId) & // <-- filter userId
                      t.isSynced.equals(true),
                )
                ..orderBy([
                  (t) =>
                      OrderingTerm(expression: t.id, mode: OrderingMode.desc),
                ])
                ..limit(1))
              .getSingleOrNull();

      print(
        '📊 Summary sesi: totalSalesCash=${lastSyncedSession?.totalSalesCash}, totalSalesQris=${lastSyncedSession?.totalSalesQris}, status=${lastSyncedSession?.status}',
      );

      // ==================== LAPIS 2 ====================
      if (lastSyncedSession != null) {
        if (lastSyncedSession.status == 'closed') {
          final transactions =
              await (db.select(db.transactionsLocal)..where(
                (t) => t.cashierSessionLocalId.equals(
                  lastSyncedSession.localId ?? '',
                ),
              )).get();

          final summaryEmpty =
              (lastSyncedSession.totalSalesCash) == 0.0 &&
              (lastSyncedSession.totalSalesQris) == 0.0 &&
              (lastSyncedSession.totalSalesEWallet) == 0.0 &&
              (lastSyncedSession.totalSalesBankTransfer) == 0.0;

          final hasEmptyItems = transactions.any((trx) {
            final items = jsonDecode(trx.itemsJson) as List;
            return items.isEmpty;
          });

          final transactionsEmpty = transactions.isEmpty;

          if (!summaryEmpty && !hasEmptyItems && !transactionsEmpty) {
            // ✅ FIX: Sesi closed & lengkap → jangan return, lanjut ke Lapis 3
            // karena mungkin ada sesi aktif baru di server
            print(
              '✅ Sesi closed sudah lengkap, cek sesi aktif baru di server...',
            );
            // JANGAN return di sini, fall through ke Lapis 3
          } else {
            if (lastSyncedSession.serverId == null) {
              print('⚠️ serverId null, tidak bisa pull closed session.');
              return;
            }
            if (summaryEmpty) print('🔄 Summary kosong, pull relasi...');
            if (hasEmptyItems) print('🔄 Ada items kosong, pull relasi...');
            if (transactionsEmpty)
              print('🔄 Transaksi belum ada, pull relasi...');

            final cashierService = CashierSessionServices();
            await cashierService.pullSessionRelations(
              lastSyncedSession.serverId!,
              lastSyncedSession.localId,
            );
            // Setelah pull relasi, tetap lanjut ke Lapis 3
          }
        } else {
          // Status bukan closed (open/pending) → skip
          print(
            '⏭️ Sudah ada sesi synced (status: ${lastSyncedSession.status}), skip pull.',
          );
          return;
        }
      }

      // ==================== LAPIS 3 ====================
      // Selalu sampai sini jika tidak ada sesi open di lokal
      print('📲 Cek sesi aktif di server untuk userId: $userId...');
      final cashierService = CashierSessionServices();
      final activeServerSession = await cashierService
          .pullActiveSessionFromServer(userId, outletId);

      if (activeServerSession != null) {
        print('✅ Sesi aktif berhasil diambil: ${activeServerSession.localId}');

        final savedSession =
            await (db.select(db.cashierSessionLocal)..where(
              (t) => t.localId.equals(activeServerSession.localId ?? ''),
            )).getSingleOrNull();

        if (savedSession?.serverId != null) {
          print('🔄 Langsung pull transaksi untuk sesi baru diambil...');
          await cashierService.pullSessionRelations(
            savedSession!.serverId!,
            savedSession.localId,
          );
        }
      } else {
        print('ℹ️ Tidak ada sesi aktif di server untuk user ini.');
      }
    } catch (e, stackTrace) {
      print('Error saat pull sesi aktif: $e');
      print('$stackTrace');
    }
  }
}
