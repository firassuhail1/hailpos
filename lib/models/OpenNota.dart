import 'package:pos/models/CartItems.dart';
import 'package:pos/models/Product.dart';
import 'package:pos/models/ProductInventory.dart';
import 'package:pos/models/ProductPricingTier.dart';
import 'package:pos/models/ProductVariant.dart';
import 'package:pos/models/User.dart';

class OpenNota {
  final int id;
  final String transactionCode;
  final String? customerName;
  final String? tableNumber;
  final double subtotal;
  final double discount;
  final double taxAmount;
  final double serviceChargeAmount;
  final double totalAmount;
  final double downPayment;
  final double remainingPayment;
  final double amountPaid;
  final String status;
  final DateTime openedAt;
  final DateTime? closedAt;
  final User? openedBy;
  final User? closedBy;
  final List<OpenNotaPayment> payments;
  final List<CartItems> items;
  final String? notes;

  OpenNota({
    required this.id,
    required this.transactionCode,
    this.customerName,
    this.tableNumber,
    required this.subtotal,
    required this.discount,
    required this.taxAmount,
    required this.serviceChargeAmount,
    required this.totalAmount,
    required this.downPayment,
    required this.remainingPayment,
    required this.amountPaid,
    required this.status,
    required this.openedAt,
    this.closedAt,
    this.openedBy,
    this.closedBy,
    this.payments = const [],
    this.items = const [],
    this.notes,
  });

  double get paymentProgress {
    if (totalAmount == 0) return 0;
    return (amountPaid / totalAmount) * 100;
  }

  factory OpenNota.fromJson(Map<String, dynamic> json) {
    try {
      return OpenNota(
        id: json['id'],
        transactionCode: json['transaction_code'],
        customerName: json['customer_name'],
        tableNumber: json['table_number'],
        subtotal: double.parse(json['subtotal'].toString()),
        discount: double.parse(json['discount'].toString()),
        taxAmount: double.parse(json['tax_amount'].toString()),
        serviceChargeAmount: double.parse(
          json['service_charge_amount'].toString(),
        ),
        totalAmount: double.parse(json['total_amount'].toString()),
        downPayment: double.parse(json['down_payment'].toString()),
        remainingPayment: double.parse(json['remaining_payment'].toString()),
        amountPaid: double.parse(json['amount_paid'].toString()),
        status: json['status'],
        openedAt: DateTime.parse(json['opened_at']),
        closedAt:
            json['closed_at'] != null
                ? DateTime.parse(json['closed_at'])
                : null,
        openedBy:
            json['opened_by'] != null ? User.fromJson(json['opened_by']) : null,
        closedBy:
            json['closed_by'] != null ? User.fromJson(json['closed_by']) : null,
        payments:
            json['open_nota_payments'] != null
                ? (json['open_nota_payments'] as List)
                    .map((p) => OpenNotaPayment.fromJson(p))
                    .toList()
                : [],
        items:
            json['transaction_items'] != null
                ? (json['transaction_items'] as List)
                    .map((i) => CartItems.fromJson(i))
                    .toList()
                : [],
        notes: json['notes'],
      );
    } catch (e, stackTrace) {
      // Bisa diganti dengan debugPrint atau print sesuai kebutuhan
      print('Error parsing OpenNota: $e');
      print('$stackTrace');
      rethrow; // opsional, kalau mau tetap lempar error
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'transaction_code': transactionCode,
      'customer_name': customerName,
      'table_number': tableNumber,
      'total_amount': totalAmount,
      'down_payment': downPayment,
      'remaining_payment': remainingPayment,
      'amount_paid': amountPaid,
      'status': status,
      'opened_at': openedAt.toIso8601String(),
      'closed_at': closedAt?.toIso8601String(),
      'notes': notes,
    };
  }
}

class OpenNotaPayment {
  final int id;
  final int transactionId;
  final String paymentType;
  final String paymentMethod;
  final double amount;
  final String? bank;
  final String? ewalletType;
  final String? referenceNumber;
  final String? notes;
  final DateTime paidAt;
  final User? user;

  OpenNotaPayment({
    required this.id,
    required this.transactionId,
    required this.paymentType,
    required this.paymentMethod,
    required this.amount,
    this.bank,
    this.ewalletType,
    this.referenceNumber,
    this.notes,
    required this.paidAt,
    this.user,
  });

  factory OpenNotaPayment.fromJson(Map<String, dynamic> json) {
    return OpenNotaPayment(
      id: json['id'],
      transactionId: json['transaction_id'],
      paymentType: json['payment_type'],
      paymentMethod: json['payment_method'],
      amount: double.parse(json['amount'].toString()),
      bank: json['bank'],
      ewalletType: json['ewallet_type'],
      referenceNumber: json['reference_number'],
      notes: json['notes'],
      paidAt: DateTime.parse(json['paid_at']),
      user: json['user'] != null ? User.fromJson(json['user']) : null,
    );
  }

  String get paymentMethodLabel {
    switch (paymentMethod) {
      case 'cash':
        return 'Cash';
      case 'bank_transfer':
        return 'Transfer Bank ${bank ?? ''}';
      case 'e_wallet':
        return 'E-Wallet ${ewalletType ?? ''}';
      case 'qris_static':
        return 'QRIS';
      case 'qris_dynamic':
        return 'QRIS';
      default:
        return paymentMethod;
    }
  }

  String get paymentTypeLabel {
    switch (paymentType) {
      case 'down_payment':
        return 'DP';
      case 'installment':
        return 'Cicilan';
      case 'final_payment':
        return 'Pelunasan';
      default:
        return paymentType;
    }
  }
}

class TransactionItem {
  final int? id;

  // Sama dengan CartItems
  final Product? product;
  final ProductVariant? variant;
  final String? variantName;
  final int? outletId;
  double quantity;

  double? subtotal;
  double? totalHarga;
  double? totalBayar;

  bool isPlusMinusInvisible;
  ProductInventory? inventory;
  ProductPricingTier? appliedTier;

  // Promo fields
  double? promoDiscountAmount;
  int? promotionId;
  Map<String, dynamic>? appliedPromotion;

  TransactionItem({
    this.id,
    this.product,
    this.variant,
    this.variantName,
    this.outletId,
    required this.quantity,
    this.subtotal,
    this.totalHarga,
    this.totalBayar,
    this.isPlusMinusInvisible = false,
    this.inventory,
    this.appliedTier,
    this.promoDiscountAmount,
    this.promotionId,
    this.appliedPromotion,
  });

  // ============================
  // ✅ FROM JSON (Response API)
  // ============================
  factory TransactionItem.fromJson(Map<String, dynamic> json) {
    return TransactionItem(
      id: json['id'],
      product:
          json['product'] != null ? Product.fromJson(json['product']) : null,
      variant:
          json['product_variant'] != null
              ? ProductVariant.fromJson(json['product_variant'])
              : null,
      variantName:
          json['product_variant'] != null
              ? json['product_variant']['variant_name']
              : "",
      outletId: json['outlet_id'],
      quantity: double.parse(json['quantity'].toString()),
      subtotal:
          json['subtotal'] != null
              ? double.parse(json['subtotal'].toString())
              : null,
      totalHarga:
          json['total_harga'] != null
              ? double.parse(json['total_harga'].toString())
              : null,
      totalBayar:
          json['total_bayar'] != null
              ? double.parse(json['total_bayar'].toString())
              : null,
      isPlusMinusInvisible: json['is_plus_minus_invisible'] ?? false,
      inventory:
          json['inventory'] != null
              ? ProductInventory.fromJson(json['inventory'])
              : null,
      appliedTier:
          json['applied_tier'] != null
              ? ProductPricingTier.fromJson(json['applied_tier'])
              : null,
      promoDiscountAmount:
          json['promo_discount_amount'] != null
              ? double.parse(json['promo_discount_amount'].toString())
              : null,
      promotionId: json['promotion_id'],
      appliedPromotion: json['applied_promotion'],
    );
  }

  // ============================
  // ✅ TO JSON (Kirim ke Server)
  // ============================
  Map<String, dynamic> toJson() {
    return {
      'product_id': product?.id,
      'variant_id': variant?.id,
      'outlet_id': outletId,
      'quantity': quantity,
      'subtotal': subtotal,
      'total_harga': totalHarga,
      'total_bayar': totalBayar,
      'is_plus_minus_invisible': isPlusMinusInvisible,
      'inventory': inventory?.toJson(),
      'applied_tier': appliedTier?.toJson(),
      'promo_discount_amount': promoDiscountAmount,
      'promotion_id': promotionId,
      'applied_promotion': appliedPromotion,
    };
  }

  // Copy with (untuk update)
  TransactionItem copyWith({
    Product? product,
    ProductVariant? variant,
    int? outletId,
    double? quantity,
    double? subtotal,
    double? totalHarga,
    double? totalBayar,
    bool? isPlusMinusInvisible,
    ProductInventory? inventory,
    ProductPricingTier? appliedTier,
  }) {
    return TransactionItem(
      product: product ?? this.product,
      variant: variant ?? this.variant,
      outletId: outletId ?? this.outletId,
      quantity: quantity ?? this.quantity,
      subtotal: subtotal ?? this.subtotal,
      totalHarga: totalHarga ?? this.totalHarga,
      totalBayar: totalBayar ?? this.totalBayar,
      isPlusMinusInvisible: isPlusMinusInvisible ?? this.isPlusMinusInvisible,
      inventory: inventory ?? this.inventory,
      appliedTier: appliedTier ?? this.appliedTier,
    );
  }
}

class OpenNotaStatistics {
  final int totalOpenNotas;
  final double totalOutstandingAmount;
  final double totalDownPayments;
  final OpenNota? oldestOpenNota;

  OpenNotaStatistics({
    required this.totalOpenNotas,
    required this.totalOutstandingAmount,
    required this.totalDownPayments,
    this.oldestOpenNota,
  });

  factory OpenNotaStatistics.fromJson(Map<String, dynamic> json) {
    return OpenNotaStatistics(
      totalOpenNotas: json['total_open_notas'],
      totalOutstandingAmount: double.parse(
        json['total_outstanding_amount'].toString(),
      ),
      totalDownPayments: double.parse(json['total_down_payments'].toString()),
      oldestOpenNota:
          json['oldest_open_nota'] != null
              ? OpenNota.fromJson(json['oldest_open_nota'])
              : null,
    );
  }
}
