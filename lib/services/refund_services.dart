import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:drift/drift.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:pos/database/local_database.dart';
import 'package:pos/services/services.dart';
import 'package:pos/services/sync_services.dart';

final db = localDb;

class RefundService {
  final MainServices services = MainServices();
  final SyncServices syncServices = SyncServices();

  // Check if transaction can be refunded
  Future<Map<String, dynamic>> checkRefundable(int transactionId) async {
    try {
      final headers = await await services.getAuthHeaders();
      final response = await http.get(
        Uri.parse('${services.baseUrl}/transactions/$transactionId/refundable'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data;
      } else {
        throw Exception('Failed to check refundable: ${response.body}');
      }
    } catch (e) {
      throw Exception('Error checking refundable: $e');
    }
  }

  // Get list of refunds
  Future<Map<String, dynamic>> getRefunds({
    int? outletId,
    int? cashierSessionId,
    String? status,
    String? search,
    String? startDate,
    String? endDate,
    int page = 1,
    int perPage = 15,
    String sortBy = 'created_at',
    String sortOrder = 'desc',
  }) async {
    try {
      final headers = await await services.getAuthHeaders();

      // Build query parameters
      final queryParams = <String, String>{
        'page': page.toString(),
        'per_page': perPage.toString(),
        'sort_by': sortBy,
        'sort_order': sortOrder,
      };

      if (outletId != null) queryParams['outlet_id'] = outletId.toString();
      if (cashierSessionId != null) {
        queryParams['cashier_session_id'] = cashierSessionId.toString();
      }
      if (status != null) queryParams['status'] = status;
      if (search != null && search.isNotEmpty) queryParams['search'] = search;
      if (startDate != null) queryParams['start_date'] = startDate;
      if (endDate != null) queryParams['end_date'] = endDate;

      final uri = Uri.parse(
        '${services.baseUrl}/refunds',
      ).replace(queryParameters: queryParams);

      final response = await http.get(uri, headers: headers);

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to load refunds: ${response.body}');
      }
    } catch (e) {
      throw Exception('Error loading refunds: $e');
    }
  }

  // Get refund detail
  Future<Map<String, dynamic>> getRefundDetail(int refundId) async {
    try {
      final headers = await await services.getAuthHeaders();
      final response = await http.get(
        Uri.parse('${services.baseUrl}/refunds/$refundId'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to load refund detail: ${response.body}');
      }
    } catch (e) {
      throw Exception('Error loading refund detail: $e');
    }
  }

  // Create refund request
  // Future<Map<String, dynamic>> createRefund({
  //   required int transactionId,
  //   required int cashierSessionId,
  //   required List<Map<String, dynamic>> items,
  //   bool restockInventory = false,
  //   String? reason,
  // }) async {
  //   try {
  //     final headers = await await services.getAuthHeaders();
  //     final body = json.encode({
  //       'transaction_id': transactionId,
  //       'cashier_session_id': cashierSessionId,
  //       'items': items,
  //       'restock_inventory': restockInventory,
  //       if (reason != null && reason.isNotEmpty) 'reason': reason,
  //     });

  //     final response = await http.post(
  //       Uri.parse('${services.baseUrl}/refunds'),
  //       headers: headers,
  //       body: body,
  //     );

  //     if (response.statusCode == 201 || response.statusCode == 200) {
  //       return json.decode(response.body);
  //     } else {
  //       final errorData = json.decode(response.body);
  //       throw Exception(errorData['message'] ?? 'Failed to create refund');
  //     }
  //   } catch (e) {
  //     throw Exception('Error creating refund: $e');
  //   }
  // }
  Future<Map<String, dynamic>> createRefund({
    required int transactionId,
    required int cashierSessionId,
    required List<Map<String, dynamic>> items,
    bool restockInventory = false,
    String? reason,
    required String transactionCode,
    String? cashierSessionLocalId,
  }) async {
    bool isOffline = false;

    // ----------------------------------------------------------
    // JALUR ONLINE
    // ----------------------------------------------------------
    try {
      final headers = await services.getAuthHeaders();

      // ⚠️  Payload ini harus IDENTIK dengan yang dimasukkan ke queue offline
      //     agar saat sync, payload yang sama bisa langsung di-POST ke API
      final Map<String, dynamic> apiPayload = {
        'transaction_id': transactionId,
        'cashier_session_id': cashierSessionId,
        'items': items,
        'restock_inventory': restockInventory,
        if (reason != null && reason.isNotEmpty) 'reason': reason,
      };

      print("🌐 Attempting online refund for: $transactionCode");

      final response = await http
          .post(
            Uri.parse('${services.baseUrl}/refunds'),
            headers: headers,
            body: json.encode(apiPayload),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 201 || response.statusCode == 200) {
        final responseData = json.decode(response.body);

        // ✅ Online berhasil → simpan ke lokal (isSynced: true)
        try {
          await _saveRefundToLocal(
            refundData: responseData['data'],
            transactionCode: transactionCode,
            cashierSessionLocalId: cashierSessionLocalId,
            isSynced: true,
          );
          print("✅ Refund saved to local after online success");
        } catch (e) {
          print("⚠️ Failed to save refund locally: $e");
        }

        return responseData;
      } else {
        // ❌ Server error (4xx/5xx) — bukan offline, langsung throw
        final errorData = json.decode(response.body);
        print("❌ Server error ${response.statusCode}: ${errorData['message']}");
        throw Exception(
          errorData['message'] ??
              'Gagal membuat refund (${response.statusCode})',
        );
      }
    } on SocketException catch (e) {
      print("🔌 No internet (SocketException): $e");
      isOffline = true;
    }

    // ----------------------------------------------------------
    // JALUR OFFLINE
    // ----------------------------------------------------------
    if (isOffline) {
      print("🔌 Offline: Saving refund locally + adding to pending queue...");

      try {
        // ── Langkah 1: Simpan ke refundsLocal & refundItemsLocal ─────────────
        final localRefundId = await _createRefundOffline(
          transactionId: transactionId,
          transactionCode: transactionCode,
          cashierSessionId: cashierSessionId,
          cashierSessionLocalId: cashierSessionLocalId,
          items: items,
          restockInventory: restockInventory,
          reason: reason,
        );

        // ── Langkah 2: Masukkan ke pending queue ─────────────────────────────
        //
        //    Payload HARUS sama dengan yang dikirim ke API online.
        //    Tambahkan 'local_refund_id' agar sync handler bisa update
        //    isSynced = true & serverId setelah berhasil.
        //
        final Map<String, dynamic> queuePayload = {
          'transaction_id': transactionId,
          'cashier_session_id': cashierSessionId,
          'items': items,
          'restock_inventory': restockInventory,
          if (reason != null && reason.isNotEmpty) 'reason': reason,
          // ─── metadata lokal (tidak dikirim ke API, tapi dipakai sync handler) ───
          '_local_refund_id': localRefundId,
          '_transaction_code': transactionCode,
          '_cashier_session_local_id': cashierSessionLocalId,
        };

        await syncServices.addToPendingQueue(
          '/refunds', // endpoint → POST /refunds (sama dengan online)
          json.encode(queuePayload),
          'REFUND', // category → dikenali oleh sync handler
        );

        print(
          "📋 Refund queued offline: localId=$localRefundId, txCode=$transactionCode",
        );

        return {
          'success': true,
          'offline': true,
          'message': 'Refund disimpan offline. Akan disinkronkan saat online.',
          'local_refund_id': localRefundId,
        };
      } catch (offlineError) {
        throw Exception('Gagal menyimpan refund offline: $offlineError');
      }
    }
  }

  // ============================================================
  // HELPER: Simpan refund dari response server ke lokal
  // Dipanggil saat online berhasil
  // ============================================================
  Future<void> _saveRefundToLocal({
    required Map<String, dynamic> refundData,
    required String transactionCode,
    String? cashierSessionLocalId,
    bool isSynced = true,
  }) async {
    final now = DateTime.now();

    final localRefundId = await db
        .into(db.refundsLocal)
        .insert(
          RefundsLocalCompanion.insert(
            serverId: Value(_toIntOrNull(refundData['id'])),
            refundCode: refundData['refund_code'] as String,
            transactionCode: transactionCode,
            transactionId: Value(_toIntOrNull(refundData['transaction_id'])),
            outletId: _toIntOrNull(refundData['outlet_id']) ?? 0,
            cashierSessionId: Value(
              _toIntOrNull(refundData['cashier_session_id']),
            ),
            cashierSessionLocalId: Value(cashierSessionLocalId),
            requestedByUserId: Value(
              _toIntOrNull(refundData['requested_by_user_id']),
            ),
            approvedByUserId: Value(
              _toIntOrNull(refundData['approved_by_user_id']),
            ),
            refundType: refundData['refund_type'] as String,
            subtotalRefund: Value(_toDouble(refundData['subtotal_refund'])),
            taxRefund: Value(_toDouble(refundData['tax_refund'])),
            serviceChargeRefund: Value(
              _toDouble(refundData['service_charge_refund']),
            ),
            totalRefundAmount: Value(
              _toDouble(refundData['total_refund_amount']),
            ),
            originalPaymentMethod:
                refundData['original_payment_method'] as String,
            refundPaymentMethod: Value(
              refundData['refund_payment_method'] as String? ?? 'cash',
            ),
            restockInventory: Value(
              (refundData['restock_inventory'] as bool?) ?? false,
            ),
            reason: Value(refundData['reason'] as String?),
            status: Value(refundData['status'] as String? ?? 'pending'),
            rejectionReason: Value(refundData['rejection_reason'] as String?),
            approvedAt: Value(
              refundData['approved_at'] != null
                  ? DateTime.tryParse(refundData['approved_at'].toString())
                  : null,
            ),
            completedAt: Value(
              refundData['completed_at'] != null
                  ? DateTime.tryParse(refundData['completed_at'].toString())
                  : null,
            ),
            isSynced: Value(isSynced),
            syncedAt: Value(isSynced ? now : null),
            createdAt:
                DateTime.tryParse(refundData['created_at']?.toString() ?? '') ??
                now,
            updatedAt:
                DateTime.tryParse(refundData['updated_at']?.toString() ?? '') ??
                now,
          ),
        );

    // Insert refund items dari response server
    // Server mengembalikan items via $refund->load(['items'])
    final refundItems = refundData['items'] as List<dynamic>? ?? [];

    for (var ri in refundItems) {
      await db
          .into(db.refundItemsLocal)
          .insert(
            RefundItemsLocalCompanion.insert(
              serverId: Value(_toIntOrNull(ri['id'])),
              refundLocalId: localRefundId,
              refundId: Value(_toIntOrNull(ri['refund_id'])),
              transactionCode: transactionCode,
              transactionItemId: Value(_toIntOrNull(ri['transaction_item_id'])),
              productId: Value(_toIntOrNull(ri['product_id'])),
              productVariantId: Value(_toIntOrNull(ri['product_variant_id'])),
              productName: ri['product_name'] as String,
              variantName: Value(ri['variant_name'] as String?),
              refundQuantity: _toDouble(ri['refund_quantity']),
              originalQuantity: _toDouble(ri['original_quantity']),
              pricePerUnit: _toDouble(ri['price_per_unit']),
              costPricePerUnit: _toDouble(ri['cost_price_per_unit']),
              subtotal: _toDouble(ri['subtotal']),
              batchReturned: Value(
                ri['batch_returned'] != null
                    ? json.encode(ri['batch_returned'])
                    : null,
              ),
              createdAt:
                  DateTime.tryParse(ri['created_at']?.toString() ?? '') ?? now,
              updatedAt:
                  DateTime.tryParse(ri['updated_at']?.toString() ?? '') ?? now,
            ),
          );
    }

    print(
      "💾 Refund #${refundData['id']} saved locally with ${refundItems.length} items",
    );
  }

  // ============================================================
  // HELPER: Buat refund offline dari scratch
  // Dipanggil saat tidak ada koneksi ke server
  // ============================================================
  Future<int> _createRefundOffline({
    required int transactionId,
    required String transactionCode,
    required int cashierSessionId,
    String? cashierSessionLocalId,
    required List<Map<String, dynamic>> items,
    bool restockInventory = false,
    String? reason,
  }) async {
    final now = DateTime.now();
    final user = await services.getUser();
    final outlet = await services.getOutlet();

    // Generate refund code lokal: RFD-YYYYMMDD-XXXXX
    final refundCode =
        'RFD-${DateFormat('yyyyMMdd').format(now)}-${_generateLocalCode()}';

    // Hitung total refund dari item yang dipilih
    // Perlu lookup TransactionItemsLocal untuk dapat harga
    double subtotalRefund = 0;
    double totalRefundAmount = 0;

    // Resolve item details dari TransactionItemsLocal
    // Payload hanya punya transaction_item_id (server ID) dan refund_quantity
    // Kita lookup berdasarkan transactionCode karena tidak ada server_id di lokal
    // CATATAN: Jika transaksi dibuat online, TransactionItemsLocal.id ≠ server transaction_item_id
    // Gunakan transactionCode sebagai anchor, ambil semua items lalu match by index/order
    final localItems =
        await (db.select(db.transactionItemsLocal)
          ..where((it) => it.transactionCode.equals(transactionCode))).get();

    // Build map: server transaction_item_id → local item
    // Jika transaksi dibuat offline, tidak ada server ID → fallback ke urutan list
    // Solusi terbaik: pass product_name + variant_name dari UI saat offline
    // Untuk sekarang: match berdasarkan posisi item (items[i] ↔ localItems[i])
    final resolvedItems = <Map<String, dynamic>>[];

    for (var itemPayload in items) {
      final serverItemId = itemPayload['transaction_item_id'] as int?;
      final refundQty = (itemPayload['refund_quantity'] as num).toDouble();

      // Cari local item yang cocok
      // Prioritas: cocokkan via transaction_item_id jika tersedia di lokal
      // (bisa tersedia jika transaksi sudah pernah sync dari server)
      TransactionItemsLocalData? matchedItem;

      // Fallback: ambil item pertama yang belum di-match (urutan list)
      if (localItems.isNotEmpty) {
        // Gunakan index — ini heuristik, terbaik tanpa server_id di lokal
        final idx = resolvedItems.length;
        if (idx < localItems.length) {
          matchedItem = localItems[idx];
        }
      }

      if (matchedItem != null) {
        final subtotal = refundQty * matchedItem.sellingPrice;
        subtotalRefund += subtotal;
        totalRefundAmount += subtotal;

        resolvedItems.add({
          'local_item': matchedItem,
          'refund_quantity': refundQty,
          'subtotal': subtotal,
          'server_transaction_item_id': serverItemId,
        });
      }
    }

    // Insert RefundsLocal dengan status pending
    final localRefundId = await db
        .into(db.refundsLocal)
        .insert(
          RefundsLocalCompanion.insert(
            refundCode: refundCode,
            transactionCode: transactionCode,
            transactionId: Value(transactionId),
            outletId: outlet?.id ?? 0,
            cashierSessionId: Value(cashierSessionId),
            cashierSessionLocalId: Value(cashierSessionLocalId),
            requestedByUserId: Value(user?.id),
            refundType:
                resolvedItems.length == localItems.length ? 'full' : 'partial',
            subtotalRefund: Value(subtotalRefund),
            taxRefund: const Value(0.0),
            serviceChargeRefund: const Value(0.0),
            totalRefundAmount: Value(totalRefundAmount),
            originalPaymentMethod: 'cash', // akan di-update saat sync
            refundPaymentMethod: const Value('cash'),
            restockInventory: Value(restockInventory),
            reason: Value(reason),
            status: const Value('pending'),
            isSynced: const Value(false),
            createdAt: now,
            updatedAt: now,
          ),
        );

    // Insert RefundItemsLocal
    for (var resolved in resolvedItems) {
      final localItem = resolved['local_item'] as TransactionItemsLocalData;
      final refundQty = resolved['refund_quantity'] as double;
      final subtotal = resolved['subtotal'] as double;

      await db
          .into(db.refundItemsLocal)
          .insert(
            RefundItemsLocalCompanion.insert(
              refundLocalId: localRefundId,
              transactionItemId: Value(
                resolved['server_transaction_item_id'] as int?,
              ),
              transactionCode: transactionCode,
              productId: Value(localItem.productId),
              productVariantId: Value(localItem.productVariantId),
              productName: localItem.productName,
              variantName: Value(localItem.variantName),
              refundQuantity: refundQty,
              originalQuantity: localItem.quantity,
              pricePerUnit: localItem.sellingPrice,
              costPricePerUnit: localItem.costPrice,
              subtotal: subtotal,
              createdAt: now,
              updatedAt: now,
            ),
          );
    }

    print(
      "💾 Offline refund created locally: $refundCode with ${resolvedItems.length} items",
    );
    return localRefundId;
  }

  // Generate 5-char random alphanumeric code untuk refund code offline
  String _generateLocalCode() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final rand = Random();
    return List.generate(5, (_) => chars[rand.nextInt(chars.length)]).join();
  }

  // Approve refund (Manager only)
  Future<Map<String, dynamic>> approveRefund(int refundId) async {
    try {
      final headers = await await services.getAuthHeaders();
      final response = await http.post(
        Uri.parse('${services.baseUrl}/refunds/$refundId/approve'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        final errorData = json.decode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to approve refund');
      }
    } catch (e) {
      throw Exception('Error approving refund: $e');
    }
  }

  // Reject refund (Manager only)
  Future<Map<String, dynamic>> rejectRefund(
    int refundId,
    String rejectionReason,
  ) async {
    try {
      final headers = await await services.getAuthHeaders();
      final body = json.encode({'rejection_reason': rejectionReason});

      final response = await http.post(
        Uri.parse('${services.baseUrl}/refunds/$refundId/reject'),
        headers: headers,
        body: body,
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        final errorData = json.decode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to reject refund');
      }
    } catch (e) {
      throw Exception('Error rejecting refund: $e');
    }
  }

  // Complete refund (serah uang ke customer)
  Future<Map<String, dynamic>> completeRefund(int refundId) async {
    try {
      final headers = await await services.getAuthHeaders();
      final response = await http.post(
        Uri.parse('${services.baseUrl}/refunds/$refundId/complete'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        final errorData = json.decode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to complete refund');
      }
    } catch (e) {
      throw Exception('Error completing refund: $e');
    }
  }

  /// Parse apapun (String "12.50", num 12, null) → double
  double _toDouble(dynamic value, {double fallback = 0.0}) {
    if (value == null) return fallback;
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? fallback;
    return fallback;
  }

  int? _toIntOrNull(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }
}
