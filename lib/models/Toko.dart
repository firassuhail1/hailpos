class Toko {
  final int id;
  final String storeName;
  final String ownerName;
  final String kodeToko;
  final String alamat;
  final String noHp;
  final String jenisToko;
  final String email;
  final bool statusPublic;
  final bool pembulatanHarga;
  final bool deringScan;
  final bool isStokSentral;
  final bool isHargaSentral;
  final String? inventoryMethod;
  final String? makeToMethod;
  final DateTime createdAt;
  final DateTime updatedAt;

  Toko({
    required this.id,
    required this.storeName,
    required this.ownerName,
    required this.kodeToko,
    required this.alamat,
    required this.noHp,
    required this.jenisToko,
    required this.email,
    required this.statusPublic,
    required this.pembulatanHarga,
    required this.deringScan,
    required this.isStokSentral,
    required this.isHargaSentral,
    this.inventoryMethod,
    this.makeToMethod,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Toko.fromJson(Map<String, dynamic> json) {
    try {
      return Toko(
        id: json['id'] ?? 0,
        storeName: json['store_name'] ?? 'Unknown Store',
        ownerName: json['owner_name'] ?? 'Unknown Owner',
        kodeToko: json['store_code'] ?? '-',
        alamat: json['alamat'] ?? '-',
        noHp: json['no_hp'] ?? '-',
        jenisToko: json['jenis_toko'] ?? '-',
        email: json['email'] ?? '-',

        statusPublic: _toBool(json['status_public']),
        pembulatanHarga: _toBool(json['pembulatan_harga']),
        deringScan: _toBool(json['dering_scan']),
        isStokSentral: _toBool(json['is_stock_centralized']),
        isHargaSentral: _toBool(json['is_price_centralized']),

        inventoryMethod: json['inventory_method'],
        makeToMethod: json['make_to_method'],

        createdAt:
            DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
        updatedAt:
            DateTime.tryParse(json['updated_at'] ?? '') ?? DateTime.now(),
      );
    } catch (e) {
      // Log untuk debugging
      print("❌ Error parsing Toko: $e");
      print("❌ Data JSON bermasalah: $json");

      // Kembalikan fallback agar app tidak crash
      return Toko(
        id: 0,
        storeName: "Unknown Store",
        ownerName: "Unknown Owner",
        kodeToko: "-",
        alamat: "-",
        noHp: "-",
        jenisToko: "-",
        email: "-",
        statusPublic: false,
        pembulatanHarga: false,
        deringScan: false,
        isStokSentral: false,
        isHargaSentral: false,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
    }
  }

  Map<String, dynamic> toJson() {
    try {
      return {
        'id': id,
        'store_name': storeName,
        'owner_name': ownerName,
        'store_code': kodeToko,
        'alamat': alamat,
        'no_hp': noHp,
        'jenis_toko': jenisToko,
        'email': email,
        'status_public': statusPublic ? 1 : 0,
        'pembulatan_harga': pembulatanHarga ? 1 : 0,
        'dering_scan': deringScan ? 1 : 0,
        'is_stock_centralized': isStokSentral ? 1 : 0,
        'is_price_centralized': isHargaSentral ? 1 : 0,
        'inventory_method': inventoryMethod,
        'make_to_method': makeToMethod,
        'created_at': createdAt.toIso8601String(),
        'updated_at': updatedAt.toIso8601String(),
      };
    } catch (e) {
      print("❌ Error converting Toko toJson: $e");

      return {
        'id': 0,
        'store_name': 'Unknown Store',
        'owner_name': 'Unknown Owner',
        'store_code': '-',
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      };
    }
  }

  // ✅ Helper agar konversi boolean aman
  static bool _toBool(dynamic value) {
    if (value == null) return false;
    if (value is bool) return value;
    if (value is int) return value == 1;
    if (value is String) return value == "1" || value.toLowerCase() == "true";
    return false;
  }
}
