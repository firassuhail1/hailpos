import 'package:pos/models/Outlet.dart';
import 'package:pos/models/TransaksiItem.dart';

class Transaksi {
  final int id;
  final Outlet outlet;
  final List<TransaksiItem> daftarBarang;
  final double totalBayar;
  final double jumlahBayar;
  final double kembalian;
  final DateTime createdAt;
  final DateTime updatedAt;

  Transaksi({
    required this.id,
    required this.outlet,
    required this.daftarBarang,
    required this.totalBayar,
    required this.jumlahBayar,
    required this.kembalian,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Transaksi.fromJson(Map<String, dynamic> json) {
    List<TransaksiItem> items = [];
    try {
      final List<dynamic> decodedItems = json['items'] ?? [];
      items = decodedItems.map((item) => TransaksiItem.fromJson(item)).toList();
    } catch (e) {
      print('Error parsing daftar_barang: $e');
    }

    return Transaksi(
      id: json['id'],
      outlet: Outlet.fromJson(json['outlet']),
      daftarBarang: items,
      totalBayar:
          double.tryParse(json['total_amount']?.toString() ?? '0') ?? 0.0,
      jumlahBayar:
          double.tryParse(json['amount_paid']?.toString() ?? '0') ?? 0.0,
      kembalian:
          double.tryParse(json['change_amount']?.toString() ?? '0') ?? 0.0,
      createdAt:
          json['created_at'] is int
              ? DateTime.fromMillisecondsSinceEpoch(
                json['created_at'],
              ).toLocal()
              : DateTime.parse(json['created_at'].toString()).toLocal(),
      updatedAt:
          json['updated_at'] is int
              ? DateTime.fromMillisecondsSinceEpoch(
                json['updated_at'],
              ).toLocal()
              : DateTime.parse(json['updated_at'].toString()).toLocal(),
    );
  }
}
