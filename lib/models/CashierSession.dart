import 'package:pos/models/CashMovement.dart';
import 'package:pos/models/Transaksi.dart';
import 'package:pos/models/User.dart';
import 'package:flutter/material.dart'; // Untuk Color
import 'package:intl/intl.dart'; // Untuk format mata uang

class CashierSession {
  final int id; // ID dari database (int)
  final String? localId; // 🆕 Tambahkan ini untuk referensi Drift
  final int? outletId;
  final User user; // Foreign ID ke user
  final List<Transaksi>? transaksi; // Foreign ID ke transaksi
  final List<CashMovement>? cashMovement; // Foreign ID ke transaksi
  final DateTime shiftStartTime;
  final DateTime? shiftEndTime; // Nullable
  final double startingCashAmount;
  final double? endingCashAmount; // Nullable
  final double? totalSalesCash; // Nullable
  final double? totalSalesEWallet; // Nullable
  final double? totalSalesTransferBank; // Nullable
  final double? totalSalesQris; // Nullable
  final double? totalSalesGerai; // Nullable
  final double? totalCashIn; // Nullable
  final double? totalCashOut; // Nullable
  final String? notes; // Nullable
  final double? cashDifference; // Nullable
  final String status; // 'open', 'closed', 'abandoned'
  final DateTime createdAt;
  final DateTime updatedAt;

  CashierSession({
    required this.id,
    this.localId,
    this.outletId,
    required this.user,
    this.transaksi,
    this.cashMovement,
    required this.shiftStartTime,
    this.shiftEndTime,
    required this.startingCashAmount,
    this.endingCashAmount,
    this.totalSalesCash,
    this.totalSalesEWallet,
    this.totalSalesTransferBank,
    this.totalSalesQris,
    this.totalSalesGerai,
    this.totalCashIn,
    this.totalCashOut,
    this.notes,
    this.cashDifference,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  // Factory constructor untuk membuat objek CashierSession dari JSON (Map)
  factory CashierSession.fromJson(Map<String, dynamic> json) {
    print('melakukan parsing cashier sessions report...');

    // Helper untuk mengkonversi string DateTime menjadi DateTime? (nullable)
    DateTime? parseDateTime(String? dateTimeString) {
      if (dateTimeString == null) return null;
      return DateTime.parse(
        dateTimeString,
      ).toLocal(); // Pastikan toLocal() jika server kirim UTC
    }

    // Helper untuk mengkonversi string atau int/double ke double?
    double? parseDouble(dynamic value) {
      if (value == null) return null;
      if (value is String) return double.tryParse(value);
      if (value is int) return value.toDouble();
      if (value is double) return value;
      return null;
    }

    final List<dynamic>? transaksiJson =
        json['transaksi']; // Ambil data transaksi dari JSON
    final List<dynamic>? cashMovementJson =
        json['cash_movement']; // Ambil data transaksi dari JSON

    try {
      return CashierSession(
        id: json['id'] as int,
        localId: json['local_id'] as String?,
        outletId: json['outlet_id'] as int?,
        user: User.fromJson(json['user']),
        transaksi:
            transaksiJson !=
                    null // Cek apakah data transaksi ada dan tidak null
                ? transaksiJson
                    .map(
                      (tJson) =>
                          Transaksi.fromJson(tJson as Map<String, dynamic>),
                    )
                    .toList()
                : null, // Jika null, properti transactions juga null
        cashMovement:
            cashMovementJson !=
                    null // Cek apakah data transaksi ada dan tidak null
                ? cashMovementJson
                    .map(
                      (tJson) =>
                          CashMovement.fromJson(tJson as Map<String, dynamic>),
                    )
                    .toList()
                : null, // Jika null, properti cash movement juga null
        shiftStartTime:
            DateTime.parse(json['shift_start_time'] as String).toLocal(),
        shiftEndTime: parseDateTime(json['shift_end_time'] as String?),
        startingCashAmount: parseDouble(json['starting_cash_amount']) ?? 0.0,
        endingCashAmount: parseDouble(json['ending_cash_amount']),
        totalSalesCash: parseDouble(json['total_sales_cash']),
        totalSalesEWallet: parseDouble(json['total_sales_e_wallet']),
        totalSalesTransferBank: parseDouble(json['total_sales_bank_transfer']),
        totalSalesQris: parseDouble(json['total_sales_qris']),
        totalSalesGerai: parseDouble(json['total_sales_gerai']),
        totalCashIn: parseDouble(json['total_cash_in']),
        totalCashOut: parseDouble(json['total_cash_out']),
        notes: json['notes'] as String?,
        cashDifference: parseDouble(json['cash_difference']),
        status: json['status'] as String,
        createdAt: DateTime.parse(json['created_at'] as String).toLocal(),
        updatedAt: DateTime.parse(json['updated_at'] as String).toLocal(),
      );
    } catch (e, stackTrace) {
      print(e);
      print(stackTrace);
      throw ();
    }
  }

  // Method untuk mengubah objek menjadi JSON agar bisa disimpan di Secure Storage
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'local_id': localId,
      'outlet_id': outletId,
      'user': user.toJson(), // Pastikan model User punya toJson()
      'shift_start_time': shiftStartTime.toIso8601String(),
      'shift_end_time': shiftEndTime?.toIso8601String(),
      'starting_cash_amount': startingCashAmount,
      'ending_cash_amount': endingCashAmount,
      'total_sales_cash': totalSalesCash,
      'total_sales_e_wallet': totalSalesEWallet,
      'total_sales_bank_transfer': totalSalesTransferBank,
      'total_sales_qris': totalSalesQris,
      'total_sales_gerai': totalSalesGerai,
      'total_cash_in': totalCashIn,
      'total_cash_out': totalCashOut,
      'notes': notes,
      'cash_difference': cashDifference,
      'status': status,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      // Transaksi dan CashMovement biasanya tidak perlu disimpan di storage sesi aktif
      // tapi jika perlu, tambahkan .map((e) => e.toJson()).toList()
    };
  }

  // Getter untuk selisih dalam format mata uang
  String get formattedCashDifference {
    if (cashDifference == null) return 'Rp0';
    final formatCurrency = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    return formatCurrency.format(cashDifference!.abs());
  }

  // Getter untuk warna selisih
  Color get cashDifferenceColor {
    if (cashDifference == null) return Colors.grey;
    if (cashDifference! > 0) {
      return Colors.green; // Surplus
    } else if (cashDifference! < 0) {
      return Colors.red; // Defisit
    } else {
      return Colors.grey; // Sesuai
    }
  }

  // Getter untuk mendapatkan tanggal shift (tanpa waktu)
  DateTime get shiftDateOnly =>
      DateTime(shiftStartTime.year, shiftStartTime.month, shiftStartTime.day);
}
