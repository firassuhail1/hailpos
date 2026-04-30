import 'dart:convert';
import 'dart:math';
import 'package:drift/drift.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:pos/database/local_database.dart';
import 'package:pos/models/CartItems.dart';
import 'package:pos/models/OrderType.dart';
import 'package:pos/models/Promotion.dart';
import 'package:pos/services/cashier_session_services.dart';
import 'package:pos/services/services.dart';
import 'package:pos/services/sync_services.dart';
import 'package:pos/utils/generate_transaction_code.dart';

class TransaksiServices {
  final MainServices services = MainServices();
  final SyncServices _syncServices = SyncServices();
  final db = localDb;

  /// Pembayaran Cash (Original)
  Future<Map<String, dynamic>> pembayaran(
    String customerName,
    String? customerId,
    OrderType orderType,
    String? tableNumber,
    List<CartItems>? cartItems,
    List<FreeItem> freeItems,
    double totalAmount,
    double cashAmount,
    double changeAmount,
    double cartPromoDiscount,
  ) async {
    if (cartItems == null || cartItems.isEmpty) return {"success": false};

    // Hitung total modal (HPP) dari semua item
    final double totalCost = cartItems.fold<double>(0.0, (total, item) {
      // Ambil cost price dari variant, jika tidak ada ambil dari product inventory
      final double itemCostPrice =
          item.variant?.inventory.costPrice ??
          item.product.inventory?.costPrice ??
          0.0;
      return total + (item.quantity * itemCostPrice);
    });

    final double totalItemDiscounts = cartItems.fold<double>(0.0, (
      total,
      item,
    ) {
      // Selisih harga asli dengan harga setelah diskon item/tiered
      return total + (item.promoDiscountAmount ?? 0);
    });

    final outlet = await services.getOutlet();
    final user = await services.getUser();

    // Gunakan service cashier session untuk dapat data terbaru
    final cashierSession = await CashierSessionServices().getCashierSession();

    if (cashierSession == null) {
      return {"success": false, "message": "Sesi kasir tidak ditemukan."};
    }

    final String transactionCode = generateTransactionCode();
    final int queueNumber = await db.getNextQueueNumber();

    // Prepare JSON Payload
    final Map<String, dynamic> payload = {
      'outlet_id': outlet?.id,
      // Jika session server masih 0 (offline), kirim null agar Laravel cari via local_id
      'cashier_session_id':
          (cashierSession.id != 0) ? cashierSession.id : cashierSession.localId,
      'cashier_session_local_id': cashierSession.localId, // Sangat Penting!
      'transaction_code': transactionCode,
      'subtotal': cartItems.fold<double>(
        0.0,
        (total, item) =>
            total +
            (item.quantity *
                (item.isManual == true
                    ? (item.product.defaultSellingPrice)
                    : (item.product.inventory?.sellingPrice ?? 0))),
      ),
      'total_amount': totalAmount,
      'gross_profit': cartItems.fold<double>(
        0.0,
        (total, item) =>
            total +
            (item.quantity *
                ((item.product.inventory?.sellingPrice ?? 0) -
                    (item.product.inventory?.costPrice ?? 0))),
      ),
      'payment_method': 'cash',
      'amount_paid': cashAmount,
      'change_amount': changeAmount,
      'order_type': orderType.value,
      'queue_number': queueNumber,
      'customer_name': customerName,
      'table_number': tableNumber,
      'item_discount_total': totalItemDiscounts,
      'cart_promo_discount': cartPromoDiscount,
      'total_discount': totalItemDiscounts + cartPromoDiscount,
      'tax_amount': cartItems.fold<double>(
        0.0,
        (total, item) => total + (item.taxAmount),
      ),
      'service_charge_amount': cartItems.fold<double>(
        0.0,
        (total, item) => total + (item.serviceAmount),
      ),
      'items':
          cartItems
              .map(
                (item) => {
                  'is_manual': item.isManual,
                  'product_id': item.product.id,
                  'product_name': item.product.namaProduct,
                  'variant_id': item.variant?.id,
                  'variant_name': item.variant?.variantName,
                  'quantity': item.quantity,
                  'selling_price':
                      item.getEffectivePrice() -
                      (item.promoDiscountAmount ?? 0),
                  'cost_price':
                      item.variant?.inventory.costPrice ??
                      item.inventory?.costPrice ??
                      0,
                  'base_price': item.getBasePrice(),
                  'subtotal': item.totalHarga,
                  'tax_amount': item.taxAmount,
                  'promo_discount_amount': item.promoDiscountAmount,
                  'promotion_id': item.promotionId,
                  'has_tier_discount': item.appliedTier != null,
                  'tier_info':
                      item.appliedTier != null
                          ? {
                            'min_quantity': item.appliedTier!.minQuantity,
                            'price': item.appliedTier!.price,
                          }
                          : null,
                },
              )
              .toList(),
      'free_items':
          freeItems
              .map(
                (f) => {
                  'product_id': f.productId,
                  'variant_id': f.variantId,
                  'quantity': f.quantity,
                  'promotion_id': f.promotionId,
                },
              )
              .toList(),
    };

    // Panggil SyncServices yang sudah kita buat tadi
    // Pastikan SyncServices sudah di-inject atau diinisialisasi di class ini
    final result = await _syncServices.executeWithOfflineSupport(
      '/transactions/cash',
      payload,
      'TRANSACTION', // Kategori untuk antrean FIFO
    );

    print(
      'dari payload, cashier session id nya : ${payload['cashier_session_id']}',
    );
    // final int internalSessionId =
    //     int.tryParse(payload['cashier_session_id'].toString()) ?? 0;
    final int internalSessionId = cashierSession.id;
    final String? internalSessionLocalId = cashierSession.localId;
    final int outletId = int.tryParse(payload['outlet_id'].toString()) ?? 0;
    final int? userId = user?.id;

    final String trxCode = payload['transaction_code'];
    final String method = payload['payment_method'];

    // Ambil nilai finansial dari payload
    // final double totalAmount =
    //     double.tryParse(payload['total_amount'].toString()) ?? 0;
    final double subtotal =
        double.tryParse(payload['subtotal'].toString()) ?? 0;
    final double grossProfit =
        double.tryParse(payload['gross_profit'].toString()) ?? 0;
    final double taxAmount =
        double.tryParse(payload['tax_amount'].toString()) ?? 0;
    final double discount = (payload['total_discount'] as num).toDouble();
    final double serviceCharge =
        double.tryParse(payload['service_charge_amount'].toString()) ?? 0;
    final double amountPaid =
        double.tryParse(payload['amount_paid'].toString()) ?? 0;
    final double changeAmountt =
        double.tryParse(payload['change_amount'].toString()) ?? 0;

    await db.transaction(() async {
      // --- AKSI 2: Simpan ke TransactionsLocal (Terstruktur) ---
      await db
          .into(db.transactionsLocal)
          .insert(
            TransactionsLocalCompanion.insert(
              transactionCode: trxCode,
              cashierSessionId: internalSessionId,
              cashierSessionLocalId: Value(internalSessionLocalId),
              outletId: outletId,
              userId: Value(userId),
              customerName: Value(payload['customer_name']),
              tableNumber: Value(payload['table_number']),
              orderType: payload['order_type'],
              subtotal: Value(subtotal),
              discount: Value(discount),
              taxAmount: Value(taxAmount),
              serviceChargeAmount: Value(serviceCharge),
              totalAmount: totalAmount,
              grossProfit: Value(grossProfit),
              totalCost: Value(totalCost),
              paymentMethod: method,
              amountPaid: amountPaid,
              changeAmount: Value(changeAmountt),
              itemsJson: jsonEncode(payload['items']),
              createdAt: DateTime.now(),
              updatedAt: DateTime.now(),
            ),
          );

      // --- AKSI 3: Simpan Items ke TransactionItemsLocal secara Bulk ---
      for (var item in payload['items']) {
        await db
            .into(db.transactionItemsLocal)
            .insert(
              TransactionItemsLocalCompanion.insert(
                transactionCode: trxCode,
                productId: Value(
                  int.tryParse(item['product_id']?.toString() ?? ''),
                ),
                productName: item['product_name'],
                variantName: Value(item['variant_name']),
                quantity: double.tryParse(item['quantity'].toString()) ?? 0,
                basePrice: double.tryParse(item['base_price'].toString()) ?? 0,
                sellingPrice:
                    double.tryParse(item['selling_price'].toString()) ?? 0,
                costPrice: Value(
                  double.tryParse(item['cost_price']?.toString() ?? '0') ?? 0,
                ),

                subtotal: double.tryParse(item['subtotal'].toString()) ?? 0,
                taxAmount: Value(
                  double.tryParse(item['tax_amount']?.toString() ?? '0') ?? 0,
                ),
                createdAt: DateTime.now(),
              ),
            );
      }

      // --- AKSI 4: Update Akumulator Info Shift ---
      await _updateShiftAccumulator(
        sessionId: internalSessionId,
        sessionLocalId: internalSessionLocalId,
        method: method,
        amount: totalAmount,
      );
    });

    // Langsung pemicu sync background jika ada sinyal
    _syncServices.processPendingRequests();

    return result;
  }

  /// ✅ QRIS STATIC PAYMENT
  Future<Map<String, dynamic>> processQrisStaticPayment({
    required String customerName,
    String? customerId,
    required OrderType orderType,
    String? tableNumber,
    required List<CartItems> cartItems,
    required List<FreeItem> freeItems,
    required double totalAmount,
    required int paymentMethodId,
    required double cartPromoDiscount,
  }) async {
    if (cartItems.isEmpty) return {"success": false};

    // Hitung total modal (HPP) dari semua item
    final double totalCost = cartItems.fold<double>(0.0, (total, item) {
      // Ambil cost price dari variant, jika tidak ada ambil dari product inventory
      final double itemCostPrice =
          item.variant?.inventory.costPrice ??
          item.product.inventory?.costPrice ??
          0.0;
      return total + (item.quantity * itemCostPrice);
    });

    final double totalItemDiscounts = cartItems.fold<double>(0.0, (
      total,
      item,
    ) {
      // Selisih harga asli dengan harga setelah diskon item/tiered
      return total + (item.promoDiscountAmount ?? 0);
    });

    final outlet = await services.getOutlet();
    final user = await services.getUser();

    final cashierSession = await CashierSessionServices().getCashierSession();

    if (outlet == null || cashierSession == null) {
      return {
        "success": false,
        "message": "Outlet or cashier session not found",
      };
    }

    final String transactionCode = generateTransactionCode();
    final int queueNumber = await db.getNextQueueNumber();

    final double calculatedSubtotal = cartItems.fold<double>(
      0.0,
      (total, item) =>
          total +
          (item.quantity *
              (item.isManual == true
                  ? (item.product.defaultSellingPrice)
                  : (item.product.inventory?.sellingPrice ?? 0))),
    );

    final Map<String, dynamic> payload = {
      'outlet_id': outlet.id,
      // Gunakan null jika server ID masih 0 agar Laravel mencari lewat local_id
      // 'cashier_session_id': cashierSession.id != 0 ? cashierSession.id : null,
      'cashier_session_id':
          (cashierSession.id != 0) ? cashierSession.id : cashierSession.localId,
      'cashier_session_local_id': cashierSession.localId, // ID Lokal dari Drift
      'transaction_code': transactionCode,
      'queue_number': queueNumber,
      'customer_name': customerName,
      'order_type': orderType.value,
      'table_number': tableNumber,
      'subtotal': calculatedSubtotal,
      'total_amount': totalAmount,
      'gross_profit': cartItems.fold<double>(
        0.0,
        (total, item) =>
            total +
            (item.quantity *
                ((item.product.inventory?.sellingPrice ?? 0) -
                    (item.product.inventory?.costPrice ?? 0))),
      ),
      'payment_method_id': paymentMethodId,
      'payment_method': 'qris_static',
      'amount_paid': totalAmount,
      'change_amount': 0,
      'item_discount_total': totalItemDiscounts,
      'cart_promo_discount': cartPromoDiscount,
      'total_discount': totalItemDiscounts + cartPromoDiscount,
      'tax_amount': cartItems.fold<double>(
        0.0,
        (total, item) => total + (item.taxAmount),
      ),
      'service_charge_amount': cartItems.fold<double>(
        0.0,
        (total, item) => total + (item.serviceAmount),
      ),
      'items':
          cartItems.map((item) {
            return {
              'is_manual': item.isManual,
              'product_id': item.product.id,
              'product_name': item.product.namaProduct,
              'variant_id': item.variant?.id,
              'variant_name': item.variant?.variantName,
              'quantity': item.quantity,
              'selling_price':
                  item.getEffectivePrice() - (item.promoDiscountAmount ?? 0),
              'cost_price':
                  item.variant?.inventory.costPrice ??
                  item.inventory?.costPrice ??
                  0,
              'base_price': item.getBasePrice(),
              'subtotal': item.totalHarga,
              'tax_amount': item.taxAmount,
              'promo_discount_amount': item.promoDiscountAmount,
              'promotion_id': item.promotionId,
              'has_tier_discount': item.appliedTier != null,
              'tier_info':
                  item.appliedTier != null
                      ? {
                        'min_quantity': item.appliedTier!.minQuantity,
                        'price': item.appliedTier!.price,
                      }
                      : null,
            };
          }).toList(),
      'free_items':
          freeItems.map((f) {
            return {
              'product_id': f.productId,
              'variant_id': f.variantId,
              'quantity': f.quantity,
              'base_price': f.basePrice,
              'selling_price': f.sellingPrice,
              'original_price': f.originalPrice,
              'discount_amount': f.discountAmount,
              'promotion_id': f.promotionId,
              'promotion_code': f.promotionCode,
              'note': f.note,
            };
          }).toList(),
    };

    // Gunakan fungsi universal kita
    final result = await _syncServices.executeWithOfflineSupport(
      '/transactions/qris-static',
      payload,
      'TRANSACTION', // Kategori tetap TRANSACTION agar urutan FIFO terjaga
    );

    print('payload : $payload');

    print(
      'dari payload, cashier session id nya : ${payload['cashier_session_id']}',
    );
    // final int internalSessionId =
    //     int.tryParse(payload['cashier_session_id'].toString()) ?? 0;
    final int internalSessionId = cashierSession.id;
    final String? internalSessionLocalId = cashierSession.localId;
    final int outletId = int.tryParse(payload['outlet_id'].toString()) ?? 0;
    final int? userId = user?.id;

    final String trxCode = payload['transaction_code'];
    final String method = payload['payment_method'];

    // Ambil nilai finansial dari payload
    // final double totalAmount =
    //     double.tryParse(payload['total_amount'].toString()) ?? 0;
    final double subtotal =
        double.tryParse(payload['subtotal'].toString()) ?? 0;
    final double grossProfit =
        double.tryParse(payload['gross_profit'].toString()) ?? 0;
    final double taxAmount =
        double.tryParse(payload['tax_amount'].toString()) ?? 0;
    final double discount = (payload['total_discount'] as num).toDouble();
    final double serviceCharge =
        double.tryParse(payload['service_charge_amount'].toString()) ?? 0;
    final double amountPaid =
        double.tryParse(payload['amount_paid'].toString()) ?? 0;
    final double changeAmountt =
        double.tryParse(payload['change_amount'].toString()) ?? 0;

    await db.transaction(() async {
      // --- AKSI 2: Simpan ke TransactionsLocal (Terstruktur) ---
      await db
          .into(db.transactionsLocal)
          .insert(
            TransactionsLocalCompanion.insert(
              transactionCode: trxCode,
              cashierSessionId: internalSessionId,
              cashierSessionLocalId: Value(internalSessionLocalId),
              outletId: outletId,
              userId: Value(userId),
              customerName: Value(payload['customer_name']),
              tableNumber: Value(payload['table_number']),
              orderType: payload['order_type'],
              subtotal: Value(subtotal),
              discount: Value(discount),
              taxAmount: Value(taxAmount),
              totalCost: Value(totalCost),
              serviceChargeAmount: Value(serviceCharge),
              totalAmount: totalAmount,
              grossProfit: Value(grossProfit),
              paymentMethod: method,
              amountPaid: amountPaid,
              changeAmount: Value(changeAmountt),
              itemsJson: jsonEncode(payload['items']),
              createdAt: DateTime.now(),
              updatedAt: DateTime.now(),
            ),
          );

      // --- AKSI 3: Simpan Items ke TransactionItemsLocal secara Bulk ---
      for (var item in payload['items']) {
        await db
            .into(db.transactionItemsLocal)
            .insert(
              TransactionItemsLocalCompanion.insert(
                transactionCode: trxCode,
                productId: Value(
                  int.tryParse(item['product_id']?.toString() ?? ''),
                ),
                productName: item['product_name'],
                variantName: Value(item['variant_name']),
                quantity: double.tryParse(item['quantity'].toString()) ?? 0,
                basePrice: double.tryParse(item['base_price'].toString()) ?? 0,
                sellingPrice:
                    double.tryParse(item['selling_price'].toString()) ?? 0,
                costPrice: Value(
                  double.tryParse(item['cost_price']?.toString() ?? '0') ?? 0,
                ),
                subtotal: double.tryParse(item['subtotal'].toString()) ?? 0,
                taxAmount: Value(
                  double.tryParse(item['tax_amount']?.toString() ?? '0') ?? 0,
                ),
                createdAt: DateTime.now(),
              ),
            );
      }

      // --- AKSI 4: Update Akumulator Info Shift ---
      await _updateShiftAccumulator(
        sessionId: internalSessionId,
        sessionLocalId: internalSessionLocalId,
        method: method,
        amount: totalAmount,
      );
    });

    // Pemicu Sinkronisasi Background
    _syncServices.processPendingRequests();

    return result;
  }

  /// ✅ QRIS DYNAMIC PAYMENT (via Midtrans)
  // Future<Map<String, dynamic>?> processQrisDynamicPayment({
  //   required List<CartItems> cartItems,
  //   required double totalAmount,
  //   required int paymentMethodId,
  // }) async {
  //   final url = Uri.parse("${services.baseUrl}/transactions/qris-dynamic");

  //   try {
  //     final items =
  //         cartItems
  //             .map(
  //               (item) => {
  //                 'product_id': item.product.id,
  //                 'variant_id': item.variant?.id,
  //                 'quantity': item.quantity,
  //                 'selling_price': item.getBasePrice(),
  //                 'cost_price': item.product.inventory?.costPrice ?? 0,
  //                 'subtotal': item.totalHarga,
  //               },
  //             )
  //             .toList();

  //     final outlet = await services.getOutlet();
  //     final cashier = await CashierSessionServices().getCashierSession();
  //     final response = await http.post(
  //       url,
  //       headers: await services.getAuthHeaders(),
  //       body: jsonEncode({
  //         'outlet_id': outlet?.id,
  //         'cashier_session_id': cashier?.id,
  //         'items': items,
  //         'total_amount': totalAmount,
  //         'payment_method_id': paymentMethodId,
  //       }),
  //     );

  //     if (response.statusCode == 200) {
  //       return jsonDecode(response.body);
  //     } else {
  //       return null;
  //     }
  //   } catch (e) {
  //     throw Exception('Error: $e');
  //   }
  // }

  /// ✅ BANK TRANSFER PAYMENT
  Future<Map<String, dynamic>> processBankTransferPayment({
    required String customerName,
    String? customerId,
    required OrderType orderType,
    String? tableNumber,
    required List<CartItems> cartItems,
    required List<FreeItem> freeItems,
    required double totalAmount,
    required int paymentMethodId,
    required double cartPromoDiscount,
  }) async {
    if (cartItems.isEmpty) return {"success": false};

    // Hitung total modal (HPP) dari semua item
    final double totalCost = cartItems.fold<double>(0.0, (total, item) {
      // Ambil cost price dari variant, jika tidak ada ambil dari product inventory
      final double itemCostPrice =
          item.variant?.inventory.costPrice ??
          item.product.inventory?.costPrice ??
          0.0;
      return total + (item.quantity * itemCostPrice);
    });

    final double totalItemDiscounts = cartItems.fold<double>(0.0, (
      total,
      item,
    ) {
      // Selisih harga asli dengan harga setelah diskon item/tiered
      return total + (item.promoDiscountAmount ?? 0);
    });

    final outlet = await services.getOutlet();
    final user = await services.getUser();

    final cashierSession = await CashierSessionServices().getCashierSession();

    if (outlet == null || cashierSession == null) {
      return {
        "success": false,
        "message": "Outlet or cashier session not found",
      };
    }

    final String transactionCode = generateTransactionCode();
    final int queueNumber = await db.getNextQueueNumber();

    final double calculatedSubtotal = cartItems.fold<double>(
      0.0,
      (total, item) =>
          total +
          (item.quantity *
              (item.isManual == true
                  ? (item.product.defaultSellingPrice)
                  : (item.product.inventory?.sellingPrice ?? 0))),
    );

    final Map<String, dynamic> payload = {
      'outlet_id': outlet.id,
      // Menggunakan ID server jika tersedia, jika tidak kirim null
      'cashier_session_id':
          (cashierSession.id != 0) ? cashierSession.id : cashierSession.localId,
      'cashier_session_local_id': cashierSession.localId, // Sangat Penting!
      'transaction_code': transactionCode,
      'customer_name': customerName,
      'queue_number': queueNumber,
      'order_type': orderType.value,
      'table_number': tableNumber,
      'subtotal': calculatedSubtotal,
      'total_amount': totalAmount,
      'gross_profit': cartItems.fold<double>(
        0.0,
        (total, item) =>
            total +
            (item.quantity *
                ((item.product.inventory?.sellingPrice ?? 0) -
                    (item.product.inventory?.costPrice ?? 0))),
      ),
      'amount_paid': totalAmount,
      'change_amount': 0,
      'payment_method_id': paymentMethodId,
      'payment_method': 'bank_transfer',
      'item_discount_total': totalItemDiscounts,
      'cart_promo_discount': cartPromoDiscount,
      'total_discount': totalItemDiscounts + cartPromoDiscount,
      'tax_amount': cartItems.fold<double>(
        0.0,
        (total, item) => total + (item.taxAmount),
      ),
      'service_charge_amount': cartItems.fold<double>(
        0.0,
        (total, item) => total + (item.serviceAmount),
      ),
      'items':
          cartItems.map((item) {
            return {
              'is_manual': item.isManual,
              'product_id': item.product.id,
              'product_name': item.product.namaProduct,
              'variant_id': item.variant?.id,
              'variant_name': item.variant?.variantName,
              'quantity': item.quantity,
              'selling_price':
                  item.getEffectivePrice() - (item.promoDiscountAmount ?? 0),
              'cost_price':
                  item.variant?.inventory.costPrice ??
                  item.inventory?.costPrice ??
                  0,
              'base_price': item.getBasePrice(),
              'subtotal': item.totalHarga,
              'tax_amount': item.taxAmount,
              'has_tier_discount': item.appliedTier != null,
              'tier_info':
                  item.appliedTier != null
                      ? {
                        'min_quantity': item.appliedTier!.minQuantity,
                        'price': item.appliedTier!.price,
                      }
                      : null,
              'promo_discount_amount': item.promoDiscountAmount,
              'promotion_id': item.promotionId,
            };
          }).toList(),
      'free_items':
          freeItems.map((f) {
            return {
              'product_id': f.productId,
              'variant_id': f.variantId,
              'quantity': f.quantity,
              'original_price': f.originalPrice,
              'discount_amount': f.discountAmount,
              'promotion_id': f.promotionId,
              'promotion_code': f.promotionCode,
              'note': f.note,
            };
          }).toList(),
    };

    // Eksekusi melalui SyncServices universal
    final result = await _syncServices.executeWithOfflineSupport(
      '/transactions/bank-transfer',
      payload,
      'TRANSACTION',
    );

    print(
      'dari payload, cashier session id nya : ${payload['cashier_session_id']}',
    );
    // final int internalSessionId =
    //     int.tryParse(payload['cashier_session_id'].toString()) ?? 0;
    final int internalSessionId = cashierSession.id;
    final String? internalSessionLocalId = cashierSession.localId;
    final int outletId = int.tryParse(payload['outlet_id'].toString()) ?? 0;
    final int? userId = user?.id;

    final String trxCode = payload['transaction_code'];
    final String method = payload['payment_method'];

    // Ambil nilai finansial dari payload
    // final double totalAmount =
    //     double.tryParse(payload['total_amount'].toString()) ?? 0;
    final double subtotal =
        double.tryParse(payload['subtotal'].toString()) ?? 0;
    final double grossProfit =
        double.tryParse(payload['gross_profit'].toString()) ?? 0;
    final double taxAmount =
        double.tryParse(payload['tax_amount'].toString()) ?? 0;
    final double discount = (payload['total_discount'] as num).toDouble();
    final double serviceCharge =
        double.tryParse(payload['service_charge_amount'].toString()) ?? 0;
    final double amountPaid =
        double.tryParse(payload['amount_paid'].toString()) ?? 0;
    final double changeAmountt =
        double.tryParse(payload['change_amount'].toString()) ?? 0;

    await db.transaction(() async {
      // --- AKSI 2: Simpan ke TransactionsLocal (Terstruktur) ---
      await db
          .into(db.transactionsLocal)
          .insert(
            TransactionsLocalCompanion.insert(
              transactionCode: trxCode,
              cashierSessionId: internalSessionId,
              cashierSessionLocalId: Value(internalSessionLocalId),
              outletId: outletId,
              userId: Value(userId),
              customerName: Value(payload['customer_name']),
              tableNumber: Value(payload['table_number']),
              orderType: payload['order_type'],
              subtotal: Value(subtotal),
              discount: Value(discount),
              taxAmount: Value(taxAmount),
              serviceChargeAmount: Value(serviceCharge),
              totalAmount: totalAmount,
              grossProfit: Value(grossProfit),
              totalCost: Value(totalCost),
              paymentMethod: method,
              amountPaid: amountPaid,
              changeAmount: Value(changeAmountt),
              itemsJson: jsonEncode(payload['items']),
              createdAt: DateTime.now(),
              updatedAt: DateTime.now(),
            ),
          );

      // --- AKSI 3: Simpan Items ke TransactionItemsLocal secara Bulk ---
      for (var item in payload['items']) {
        await db
            .into(db.transactionItemsLocal)
            .insert(
              TransactionItemsLocalCompanion.insert(
                transactionCode: trxCode,
                productId: Value(
                  int.tryParse(item['product_id']?.toString() ?? ''),
                ),
                productName: item['product_name'],
                variantName: Value(item['variant_name']),
                quantity: double.tryParse(item['quantity'].toString()) ?? 0,
                basePrice: double.tryParse(item['base_price'].toString()) ?? 0,
                sellingPrice:
                    double.tryParse(item['selling_price'].toString()) ?? 0,
                costPrice: Value(
                  double.tryParse(item['cost_price']?.toString() ?? '0') ?? 0,
                ),
                subtotal: double.tryParse(item['subtotal'].toString()) ?? 0,
                taxAmount: Value(
                  double.tryParse(item['tax_amount']?.toString() ?? '0') ?? 0,
                ),
                createdAt: DateTime.now(),
              ),
            );
      }

      // --- AKSI 4: Update Akumulator Info Shift ---
      await _updateShiftAccumulator(
        sessionId: internalSessionId,
        sessionLocalId: internalSessionLocalId,
        method: method,
        amount: totalAmount,
      );
    });

    // Memicu sinkronisasi antrean di background
    _syncServices.processPendingRequests();

    return result;
  }

  /// Pembayaran Non-Cash (Transfer Bank, QRIS, E-Wallet) midtrans
  Future<Map<String, dynamic>?> processQrisDynamicPayment({
    required String customerName,
    String? customerId,
    required OrderType orderType,
    String? tableNumber,
    required List<CartItems> cartItems,
    required List<FreeItem> freeItems,
    required double totalAmount,
    required String paymentMethod,
    String? bank,
    String? ewalletType,
    required int paymentMethodId,
    required double cartPromoDiscount,
  }) async {
    try {
      final outlet = await services.getOutlet();
      final user = await services.getUser();

      final cashierSession = await CashierSessionServices().getCashierSession();

      if (outlet == null || cashierSession == null) return null;

      // Hitung total modal (HPP) dari semua item
      final double totalCost = cartItems.fold<double>(0.0, (total, item) {
        // Ambil cost price dari variant, jika tidak ada ambil dari product inventory
        final double itemCostPrice =
            item.variant?.inventory.costPrice ??
            item.product.inventory?.costPrice ??
            0.0;
        return total + (item.quantity * itemCostPrice);
      });

      final double totalItemDiscounts = cartItems.fold<double>(0.0, (
        total,
        item,
      ) {
        // Selisih harga asli dengan harga setelah diskon item/tiered
        return total + (item.promoDiscountAmount ?? 0);
      });

      final String transactionCode = generateTransactionCode();
      final int queueNumber = await db.getNextQueueNumber();

      final double calculatedSubtotal = cartItems.fold<double>(
        0.0,
        (total, item) =>
            total +
            (item.quantity *
                (item.isManual == true
                    ? (item.product.defaultSellingPrice)
                    : (item.product.inventory?.sellingPrice ?? 0))),
      );

      final Map<String, dynamic> payload = {
        'outlet_id': outlet.id,
        // ID Server (null jika offline agar Laravel mencari lewat local_id)
        'cashier_session_id': cashierSession.id != 0 ? cashierSession.id : null,
        'cashier_session_local_id':
            cashierSession.localId, // Field tambahan untuk sync
        'transaction_code': transactionCode,
        'queue_number': queueNumber,
        'order_type': orderType.value,
        'customer_name': customerName,
        'table_number': tableNumber,
        'subtotal': calculatedSubtotal,
        'total_amount': totalAmount,
        'gross_profit': cartItems.fold<double>(
          0.0,
          (total, item) =>
              total +
              (item.quantity *
                  ((item.product.inventory?.sellingPrice ?? 0) -
                      (item.product.inventory?.costPrice ?? 0))),
        ),
        'payment_method_id': paymentMethodId,
        'payment_method': paymentMethod,
        'bank': bank,
        'ewallet_type': ewalletType,
        'amount_paid': totalAmount,
        'change_amount': 0,
        'item_discount_total': totalItemDiscounts,
        'cart_promo_discount': cartPromoDiscount,
        'total_discount': totalItemDiscounts + cartPromoDiscount,
        'tax_amount': cartItems.fold<double>(
          0.0,
          (total, item) => total + (item.taxAmount),
        ),
        'service_charge_amount': cartItems.fold<double>(
          0.0,
          (total, item) => total + (item.serviceAmount),
        ),
        'items':
            cartItems.map((item) {
              return {
                'is_manual': item.isManual,
                'product_id': item.product.id,
                'product_name': item.product.namaProduct,
                'variant_id': item.variant?.id,
                'variant_name': item.variant?.variantName,
                'quantity': item.quantity,
                'base_price': item.getBasePrice(),
                'selling_price':
                    item.getEffectivePrice() - (item.promoDiscountAmount ?? 0),
                'cost_price':
                    item.variant?.inventory.costPrice ??
                    item.inventory?.costPrice ??
                    0,
                'subtotal': item.totalHarga,
                'tax_amount': item.taxAmount,
                'has_tier_discount': item.appliedTier != null,
                'tier_info':
                    item.appliedTier != null
                        ? {
                          'min_quantity': item.appliedTier!.minQuantity,
                          'price': item.appliedTier!.price,
                        }
                        : null,
                'promo_discount_amount': item.promoDiscountAmount,
                'promotion_id': item.promotionId,
              };
            }).toList(),
        'free_items':
            freeItems.map((f) {
              return {
                'product_id': f.productId,
                'variant_id': f.variantId,
                'quantity': f.quantity,
                'original_price': f.originalPrice,
                'discount_amount': f.discountAmount,
                'promotion_id': f.promotionId,
                'promotion_code': f.promotionCode,
                'note': f.note,
              };
            }).toList(),
      };

      // Gunakan SyncServices universal
      final result = await _syncServices.executeWithOfflineSupport(
        '/transactions/qris-dynamic',
        payload,
        'TRANSACTION',
      );

      print(
        'dari payload, cashier session id nya : ${payload['cashier_session_id']}',
      );
      // final int internalSessionId =
      //     int.tryParse(payload['cashier_session_id'].toString()) ?? 0;
      final int internalSessionId = cashierSession.id;
      final String? internalSessionLocalId = cashierSession.localId;
      final int outletId = int.tryParse(payload['outlet_id'].toString()) ?? 0;
      final int? userId = user?.id;

      final String trxCode = payload['transaction_code'];
      final String method = payload['payment_method'];

      // Ambil nilai finansial dari payload
      // final double totalAmount =
      //     double.tryParse(payload['total_amount'].toString()) ?? 0;
      final double subtotal =
          double.tryParse(payload['subtotal'].toString()) ?? 0;
      final double grossProfit =
          double.tryParse(payload['gross_profit'].toString()) ?? 0;
      final double taxAmount =
          double.tryParse(payload['tax_amount'].toString()) ?? 0;
      final double discount = (payload['total_discount'] as num).toDouble();
      final double serviceCharge =
          double.tryParse(payload['service_charge_amount'].toString()) ?? 0;
      final double amountPaid =
          double.tryParse(payload['amount_paid'].toString()) ?? 0;
      final double changeAmountt =
          double.tryParse(payload['change_amount'].toString()) ?? 0;

      await db.transaction(() async {
        // --- AKSI 2: Simpan ke TransactionsLocal (Terstruktur) ---
        await db
            .into(db.transactionsLocal)
            .insert(
              TransactionsLocalCompanion.insert(
                transactionCode: trxCode,
                cashierSessionId: internalSessionId,
                cashierSessionLocalId: Value(internalSessionLocalId),
                outletId: outletId,
                userId: Value(userId),
                customerName: Value(payload['customer_name']),
                tableNumber: Value(payload['table_number']),
                orderType: payload['order_type'],
                subtotal: Value(subtotal),
                discount: Value(discount),
                taxAmount: Value(taxAmount),
                serviceChargeAmount: Value(serviceCharge),
                totalAmount: totalAmount,
                grossProfit: Value(grossProfit),
                totalCost: Value(totalCost),
                paymentMethod: method,
                amountPaid: amountPaid,
                changeAmount: Value(changeAmountt),
                itemsJson: jsonEncode(payload['items']),
                createdAt: DateTime.now(),
                updatedAt: DateTime.now(),
              ),
            );

        // --- AKSI 3: Simpan Items ke TransactionItemsLocal secara Bulk ---
        for (var item in payload['items']) {
          await db
              .into(db.transactionItemsLocal)
              .insert(
                TransactionItemsLocalCompanion.insert(
                  transactionCode: trxCode,
                  productId: Value(
                    int.tryParse(item['product_id']?.toString() ?? ''),
                  ),
                  productName: item['product_name'],
                  variantName: Value(item['variant_name']),
                  quantity: double.tryParse(item['quantity'].toString()) ?? 0,
                  basePrice:
                      double.tryParse(item['base_price'].toString()) ?? 0,
                  sellingPrice:
                      double.tryParse(item['selling_price'].toString()) ?? 0,
                  costPrice: Value(
                    double.tryParse(item['cost_price']?.toString() ?? '0') ?? 0,
                  ),
                  subtotal: double.tryParse(item['subtotal'].toString()) ?? 0,
                  taxAmount: Value(
                    double.tryParse(item['tax_amount']?.toString() ?? '0') ?? 0,
                  ),
                  createdAt: DateTime.now(),
                ),
              );
        }

        // --- AKSI 4: Update Akumulator Info Shift ---
        await _updateShiftAccumulator(
          sessionId: internalSessionId,
          sessionLocalId: internalSessionLocalId,
          method: method,
          amount: totalAmount,
        );
      });

      // Pemicu Sinkronisasi Background
      _syncServices.processPendingRequests();

      // Return data hasil response server (misal: qr_code, payment_url)
      if (result['success'] == true) {
        return result['data'];
      }
      return null;
    } catch (e) {
      print('Error process non-cash payment: $e');
      return null;
    }
  }

  /// ✅ Create transaction with receivable (DP/Credit)
  Future<Map<String, dynamic>> createReceivableTransaction({
    required OrderType orderType,
    String? tableNumber,
    required List<CartItems> cartItems,
    required List<FreeItem> freeItems,
    required double totalAmount,
    required String customerName,
    String? customerContact,
    required double dpAmount,
    required int paymentMethodId,
    required String paymentMethod,
    required String paymentMethodPayment,
    String? bank,
    String? ewalletType,
    required double cartPromoDiscount,
  }) async {
    if (cartItems.isEmpty) return {"success": false};

    // Hitung total modal (HPP) dari semua item
    final double totalCost = cartItems.fold<double>(0.0, (total, item) {
      // Ambil cost price dari variant, jika tidak ada ambil dari product inventory
      final double itemCostPrice =
          item.variant?.inventory.costPrice ??
          item.product.inventory?.costPrice ??
          0.0;
      return total + (item.quantity * itemCostPrice);
    });

    final double totalItemDiscounts = cartItems.fold<double>(0.0, (
      total,
      item,
    ) {
      // Selisih harga asli dengan harga setelah diskon item/tiered
      return total + (item.promoDiscountAmount ?? 0);
    });

    try {
      final outlet = await services.getOutlet();
      final user = await services.getUser();
      final cashierSession = await CashierSessionServices().getCashierSession();

      if (outlet == null || user == null || cashierSession == null) {
        return {"success": false, "message": "Data tidak lengkap"};
      }

      final String transactionCode = generateTransactionCode();
      final int queueNumber = await db.getNextQueueNumber();

      // Kalkulasi logika Receivable (Tetap dipertahankan untuk kebutuhan struk offline)
      final String localInvoiceNumber = _generateOfflineInvoiceNumber();
      final int creditDays = outlet.defaultCreditDays ?? 30;
      final DateTime dueDate = DateTime.now().add(Duration(days: creditDays));
      final double outstandingAmount = totalAmount - dpAmount;
      final String status = dpAmount > 0 ? 'partially_paid' : 'unpaid';

      final double calculatedSubtotal = cartItems.fold<double>(
        0.0,
        (total, item) =>
            total +
            (item.quantity *
                (item.isManual == true
                    ? (item.product.defaultSellingPrice)
                    : (item.product.inventory?.sellingPrice ?? 0))),
      );

      // Payload Lengkap
      final Map<String, dynamic> payload = {
        'outlet_id': outlet.id,
        'cashier_session_id': cashierSession.id != 0 ? cashierSession.id : null,
        'cashier_session_local_id':
            cashierSession.localId, // Penting untuk sinkronisasi
        'transaction_code': transactionCode,
        'queue_number': queueNumber,
        'order_type': orderType.value,
        'table_number': tableNumber,
        'subtotal': calculatedSubtotal,
        'total_amount': totalAmount,
        'gross_profit': cartItems.fold<double>(
          0.0,
          (total, item) =>
              total +
              (item.quantity *
                  ((item.product.inventory?.sellingPrice ?? 0) -
                      (item.product.inventory?.costPrice ?? 0))),
        ),
        'payment_method_id': paymentMethodId,
        'payment_method': paymentMethod,
        'payment_method_payment': paymentMethodPayment,
        'bank': bank,
        'ewallet_type': ewalletType,

        // Receivable data
        'customer_name': customerName,
        'customer_contact': customerContact,
        'dp_amount': dpAmount,
        'change_amount': 0,
        'item_discount_total': totalItemDiscounts,
        'cart_promo_discount': cartPromoDiscount,
        'total_discount': totalItemDiscounts + cartPromoDiscount,
        'invoice_number': localInvoiceNumber,
        'due_date': dueDate.toIso8601String(),
        'outstanding_amount': outstandingAmount,
        'status': status,

        'tax_amount': cartItems.fold<double>(
          0.0,
          (total, item) => total + (item.taxAmount),
        ),
        'service_charge_amount': cartItems.fold<double>(
          0.0,
          (total, item) => total + (item.serviceAmount),
        ),

        'items':
            cartItems.map((item) {
              return {
                'is_manual': item.isManual,
                'product_id': item.product.id,
                'product_name': item.product.namaProduct,
                'variant_id': item.variant?.id,
                'variant_name': item.variant?.variantName,
                'quantity': item.quantity,
                'base_price': item.getBasePrice(),
                'selling_price':
                    item.getEffectivePrice() - (item.promoDiscountAmount ?? 0),
                'cost_price':
                    item.variant?.inventory.costPrice ??
                    item.inventory?.costPrice ??
                    0,
                'subtotal': item.totalHarga,
                'tax_amount': item.taxAmount,
                'has_tier_discount': item.appliedTier != null,
                'tier_info':
                    item.appliedTier != null
                        ? {
                          'min_quantity': item.appliedTier!.minQuantity,
                          'price': item.appliedTier!.price,
                        }
                        : null,
                'promo_discount_amount': item.promoDiscountAmount,
                'promotion_id': item.promotionId,
              };
            }).toList(),
        'free_items':
            freeItems.map((f) {
              return {
                'product_id': f.productId,
                'variant_id': f.variantId,
                'quantity': f.quantity,
                'original_price': f.originalPrice,
                'discount_amount': f.discountAmount,
                'promotion_id': f.promotionId,
                'promotion_code': f.promotionCode,
                'note': f.note,
              };
            }).toList(),
      };

      // Eksekusi menggunakan dukungan offline terpusat
      final result = await _syncServices.executeWithOfflineSupport(
        '/receivables',
        payload,
        'TRANSACTION',
      );

      print(
        'dari payload, cashier session id nya : ${payload['cashier_session_id']}',
      );
      // final int internalSessionId =
      //     int.tryParse(payload['cashier_session_id'].toString()) ?? 0;
      final int internalSessionId = cashierSession.id;
      final String? internalSessionLocalId = cashierSession.localId;
      final int outletId = int.tryParse(payload['outlet_id'].toString()) ?? 0;
      final int? userId = user.id;

      final String trxCode = payload['transaction_code'];
      final String method = payload['payment_method'];

      // Ambil nilai finansial dari payload
      // final double totalAmount =
      //     double.tryParse(payload['total_amount'].toString()) ?? 0;
      final double subtotal =
          double.tryParse(payload['subtotal'].toString()) ?? 0;
      final double grossProfit =
          double.tryParse(payload['gross_profit'].toString()) ?? 0;
      final double taxAmount =
          double.tryParse(payload['tax_amount'].toString()) ?? 0;
      final double discount = (payload['total_discount'] as num).toDouble();
      final double serviceCharge =
          double.tryParse(payload['service_charge_amount'].toString()) ?? 0;
      final double amountPaid =
          double.tryParse(payload['dp_amount'].toString()) ?? 0;
      final double changeAmountt =
          double.tryParse(payload['change_amount'].toString()) ?? 0;

      await db.transaction(() async {
        // --- AKSI 2: Simpan ke TransactionsLocal (Terstruktur) ---
        await db
            .into(db.transactionsLocal)
            .insert(
              TransactionsLocalCompanion.insert(
                transactionCode: trxCode,
                cashierSessionId: internalSessionId,
                cashierSessionLocalId: Value(internalSessionLocalId),
                outletId: outletId,
                userId: Value(userId),
                customerName: Value(payload['customer_name']),
                tableNumber: Value(payload['table_number']),
                orderType: payload['order_type'],
                subtotal: Value(subtotal),
                discount: Value(discount),
                taxAmount: Value(taxAmount),
                serviceChargeAmount: Value(serviceCharge),
                totalAmount: totalAmount,
                grossProfit: Value(grossProfit),
                totalCost: Value(totalCost),
                paymentMethod: method,
                amountPaid: amountPaid,
                changeAmount: Value(changeAmountt),
                itemsJson: jsonEncode(payload['items']),
                createdAt: DateTime.now(),
                updatedAt: DateTime.now(),
              ),
            );

        // --- AKSI 3: Simpan Items ke TransactionItemsLocal secara Bulk ---
        for (var item in payload['items']) {
          await db
              .into(db.transactionItemsLocal)
              .insert(
                TransactionItemsLocalCompanion.insert(
                  transactionCode: trxCode,
                  productId: Value(
                    int.tryParse(item['product_id']?.toString() ?? ''),
                  ),
                  productName: item['product_name'],
                  variantName: Value(item['variant_name']),
                  quantity: double.tryParse(item['quantity'].toString()) ?? 0,
                  basePrice:
                      double.tryParse(item['base_price'].toString()) ?? 0,
                  sellingPrice:
                      double.tryParse(item['selling_price'].toString()) ?? 0,
                  costPrice: Value(
                    double.tryParse(item['cost_price']?.toString() ?? '0') ?? 0,
                  ),
                  subtotal: double.tryParse(item['subtotal'].toString()) ?? 0,
                  taxAmount: Value(
                    double.tryParse(item['tax_amount']?.toString() ?? '0') ?? 0,
                  ),
                  createdAt: DateTime.now(),
                ),
              );
        }

        // --- AKSI 4: Update Akumulator Info Shift ---
        await _updateShiftAccumulator(
          sessionId: internalSessionId,
          sessionLocalId: internalSessionLocalId,
          method: method,
          amount: totalAmount,
        );
      });

      // Trigger sync background
      _syncServices.processPendingRequests();

      // Logika khusus untuk struk offline
      if (result['offline'] == true) {
        return {
          "success": true,
          "offline": true,
          "data": {
            "transaction": payload,
            "receivable": {
              "invoice_number": localInvoiceNumber,
              "customer_name": customerName,
              "customer_contact": customerContact,
              "due_date": DateFormat('yyyy-MM-dd').format(dueDate),
              "total_amount": totalAmount,
              "received_amount": dpAmount,
              "outstanding_amount": outstandingAmount,
              "status": status,
            },
            "message": "Piutang disimpan offline",
          },
        };
      }

      return result;
    } catch (e) {
      print('Error createReceivableTransaction: $e');
      return {"success": false, "message": "Error: $e"};
    }
  }

  /// Check payment status (untuk polling)
  Future<String> checkPaymentStatus(String transactionCode) async {
    try {
      final headers = await services.getAuthHeaders();

      var uri = Uri.parse(
        '${services.baseUrl}/transactions/check/$transactionCode',
      );

      var response = await http.get(uri, headers: headers);

      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        if (data['success'] == true) {
          return data['status']; // pending, completed, cancelled, expired
        }
      }

      return 'error';
    } catch (e) {
      print('Error check payment status: $e');
      return 'error';
    }
  }

  // Helper untuk format tanggal YYYYMMDD
  String _formatDate(DateTime date) =>
      "${date.year}${date.month.toString().padLeft(2, '0')}${date.day.toString().padLeft(2, '0')}";

  // Simulasi nomor invoice piutang (Karena offline, kita pakai random/timestamp
  // agar tidak bentrok saat sync, atau pakai index dari Drift jika mau lebih rapi)
  String _generateOfflineInvoiceNumber() {
    final dateStr = _formatDate(DateTime.now());
    final randomSuffix = Random().nextInt(99999).toString().padLeft(5, '0');
    return 'INV-REC-$dateStr-$randomSuffix';
  }

  Future<void> _updateShiftAccumulator({
    required int sessionId,
    String? sessionLocalId,
    required String method,
    required double amount,
  }) async {
    try {
      // 1. Ambil data sesi saat ini
      // final session =
      //     await (db.select(db.cashierSessionLocal)..where(
      //       (t) =>
      //           t.id.equals(sessionId) | t.localId.equals(sessionLocalId ?? ""),
      //     )).getSingle();

      final session =
          await (db.select(db.cashierSessionLocal)..where(
            (t) =>
                t.id.equals(sessionId) | t.localId.equals(sessionLocalId ?? ""),
          )).getSingleOrNull();

      if (session == null) {
        print(
          '❌ Session tidak ditemukan: sessionId=$sessionId, localId=$sessionLocalId',
        );
        return;
      }

      // 2. Siapkan variabel update
      double cash = session.totalSalesCash;
      double qris = session.totalSalesQris;
      double ewallet = session.totalSalesEWallet;
      double bank = session.totalSalesBankTransfer;

      // 3. Tambahkan saldo berdasarkan metode pembayaran
      // Sesuaikan case dengan enum payment_method di server Anda
      switch (method) {
        case 'cash':
          cash += amount;
          break;
        case 'qris_static':
        case 'qris_dynamic':
          qris += amount;
          break;
        case 'e_wallet':
          ewallet += amount;
          break;
        case 'bank_transfer':
          bank += amount;
          break;
      }

      // 4. Update ke database
      await (db.update(db.cashierSessionLocal)..where(
        (t) => t.id.equals(sessionId) | t.localId.equals(sessionLocalId ?? ""),
      )).write(
        // <--- Tambahkan filter localId di sini!
        CashierSessionLocalCompanion(
          totalSalesCash: Value(cash),
          totalSalesQris: Value(qris),
          totalSalesEWallet: Value(ewallet),
          totalSalesBankTransfer: Value(bank),
          updatedAt: Value(DateTime.now()),
        ),
      );
    } catch (e) {
      print('❌ ERROR di _updateShiftAccumulator: $e');
      // Opsional: rethrow jika ingin membatalkan transaksi utama
      rethrow;
    }
  }
}
