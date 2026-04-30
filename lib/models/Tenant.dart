class Tenant {
  final int? id;
  final String storeName;
  final String storeCode;
  final String? slug;
  final String ownerName;
  final String? ownerBirthDate;
  final String alamat;
  final String? provinsi;
  final String? kota;
  final String? kecamatan;
  final String? desa;
  final String? kodePos;
  final String noHp;
  final String jenisToko;
  final String? kategoriBisnis;
  final String email;

  // KYC Data
  final String? nik;
  final String? ktpImage;
  final String? npwp;
  final String? npwpImage;

  // Bank Data
  final String? bankName;
  final String? bankAccountNumber;
  final String? bankAccountName;
  final String? bankBookImage;

  // Settings
  final bool statusActive;
  final bool statusPublic;
  final bool pembulatanHarga;
  final bool deringScan;
  final bool isStockCentralized;
  final bool isPriceCentralized;
  final bool allowOutletCustomProducts;

  final DateTime? createdAt;
  final DateTime? updatedAt;

  Tenant({
    this.id,
    required this.storeName,
    required this.storeCode,
    this.slug,
    required this.ownerName,
    this.ownerBirthDate,
    required this.alamat,
    this.provinsi,
    this.kota,
    this.kecamatan,
    this.desa,
    this.kodePos,
    required this.noHp,
    required this.jenisToko,
    this.kategoriBisnis,
    required this.email,
    this.nik,
    this.ktpImage,
    this.npwp,
    this.npwpImage,
    this.bankName,
    this.bankAccountNumber,
    this.bankAccountName,
    this.bankBookImage,
    this.statusActive = true,
    this.statusPublic = true,
    this.pembulatanHarga = true,
    this.deringScan = true,
    this.isStockCentralized = true,
    this.isPriceCentralized = true,
    this.allowOutletCustomProducts = true,
    this.createdAt,
    this.updatedAt,
  });

  factory Tenant.fromJson(Map<String, dynamic> json) {
    return Tenant(
      id: json['id'],
      storeName: json['store_name'] ?? '',
      storeCode: json['store_code'] ?? '',
      slug: json['slug'],
      ownerName: json['owner_name'] ?? '',
      ownerBirthDate: json['owner_birth_date'],
      alamat: json['alamat'] ?? '',
      provinsi: json['provinsi'],
      kota: json['kota'],
      kecamatan: json['kecamatan'],
      desa: json['desa'],
      kodePos: json['kode_pos'],
      noHp: json['no_hp'] ?? '',
      jenisToko: json['jenis_toko'] ?? '',
      kategoriBisnis: json['kategori_bisnis'],
      email: json['email'] ?? '',
      nik: json['nik'],
      ktpImage: json['ktp_image'],
      npwp: json['npwp'],
      npwpImage: json['npwp_image'],
      bankName: json['bank_name'],
      bankAccountNumber: json['bank_account_number'],
      bankAccountName: json['bank_account_name'],
      bankBookImage: json['bank_book_image'],
      statusActive: json['status_active'] == 1 || json['status_active'] == true,
      statusPublic: json['status_public'] == 1 || json['status_public'] == true,
      pembulatanHarga:
          json['pembulatan_harga'] == 1 || json['pembulatan_harga'] == true,
      deringScan: json['dering_scan'] == 1 || json['dering_scan'] == true,
      isStockCentralized:
          json['is_stock_centralized'] == 1 ||
          json['is_stock_centralized'] == true,
      isPriceCentralized:
          json['is_price_centralized'] == 1 ||
          json['is_price_centralized'] == true,
      allowOutletCustomProducts:
          json['allow_outlet_custom_products'] == 1 ||
          json['allow_outlet_custom_products'] == true,
      createdAt:
          json['created_at'] != null
              ? DateTime.parse(json['created_at'])
              : null,
      updatedAt:
          json['updated_at'] != null
              ? DateTime.parse(json['updated_at'])
              : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'store_name': storeName,
      'store_code': storeCode,
      'slug': slug,
      'owner_name': ownerName,
      'owner_birth_date': ownerBirthDate,
      'alamat': alamat,
      'provinsi': provinsi,
      'kota': kota,
      'kecamatan': kecamatan,
      'desa': desa,
      'kode_pos': kodePos,
      'no_hp': noHp,
      'jenis_toko': jenisToko,
      'kategori_bisnis': kategoriBisnis,
      'email': email,
      'nik': nik,
      'ktp_image': ktpImage,
      'npwp': npwp,
      'npwp_image': npwpImage,
      'bank_name': bankName,
      'bank_account_number': bankAccountNumber,
      'bank_account_name': bankAccountName,
      'bank_book_image': bankBookImage,
      'status_active': statusActive,
      'status_public': statusPublic,
      'pembulatan_harga': pembulatanHarga,
      'dering_scan': deringScan,
      'is_stock_centralized': isStockCentralized,
      'is_price_centralized': isPriceCentralized,
      'allow_outlet_custom_products': allowOutletCustomProducts,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }
}
