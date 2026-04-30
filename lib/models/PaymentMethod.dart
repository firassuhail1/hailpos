class PaymentMethod {
  final int? id;
  final String type; // 'qris_static', 'qris_dynamic', 'bank_transfer', 'cash'
  final String name; // 'BCA', 'BNI', 'QRIS Static', 'Cash', dll
  final String? qrImage;
  final String? bankName;
  final String? accountName;
  final String? accountNumber;
  final bool isActive;
  final int sortOrder;

  PaymentMethod({
    this.id,
    required this.type,
    required this.name,
    this.qrImage,
    this.bankName,
    this.accountName,
    this.accountNumber,
    this.isActive = true,
    this.sortOrder = 0,
  });

  // Factory untuk parse dari JSON
  factory PaymentMethod.fromJson(Map<String, dynamic> json) {
    try {
      return PaymentMethod(
        id: json['id'],
        type: json['type'] ?? '',
        name: json['name'] ?? '',
        qrImage: json['qr_image'],
        bankName: json['bank_name'],
        accountName: json['account_name'],
        accountNumber: json['account_number'],
        // Menangani berbagai kemungkinan tipe data untuk isActive
        isActive: json['is_active'] == 1 || json['is_active'] == true,
        // Memastikan sort_order adalah int, jika gagal beri default 0
        sortOrder: int.tryParse(json['sort_order']?.toString() ?? '0') ?? 0,
      );
    } catch (e, stacktrace) {
      // Log error untuk memudahkan debugging
      print('Error parsing PaymentMethod: $e');
      print('Stacktrace: $stacktrace');

      // Mengembalikan objek default jika terjadi error parsing
      return PaymentMethod(
        id: 0,
        name: 'Error Loading Data',
        type: '',
        isActive: false,
      );
    }
  }

  // Convert ke JSON untuk kirim ke backend
  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'type': type,
      'name': name,
      if (qrImage != null) 'qr_image': qrImage,
      if (bankName != null) 'bank_name': bankName,
      if (accountName != null) 'account_name': accountName,
      if (accountNumber != null) 'account_number': accountNumber,
      'is_active': isActive ? 1 : 0,
      'sort_order': sortOrder,
    };
  }

  // Helper method untuk mendapatkan icon berdasarkan type
  String getIconName() {
    switch (type) {
      case 'qris_static':
      case 'qris_dynamic':
        return 'qr_code';
      case 'bank_transfer':
        return 'account_balance';
      case 'cash':
        return 'money';
      default:
        return 'payment';
    }
  }

  // Helper method untuk mendapatkan title
  String getTitle() {
    switch (type) {
      case 'bank_transfer':
        return 'Bank Transfer';
      case 'qris_static':
        return 'QRIS';
      case 'qris_dynamic':
        return 'QRIS';
      case 'cash':
        return 'Cash';
      case 'credit':
        return 'Credit';
      case 'open_nota':
        return 'Open Nota';
      default:
        return '';
    }
  }

  // Helper method untuk mendapatkan subtitle
  String getSubtitle() {
    switch (type) {
      case 'bank_transfer':
        return '$bankName - $accountNumber';
      case 'qris_static':
        return 'QR Code tetap (konfirmasi manual)';
      case 'qris_dynamic':
        return 'QR Code dinamis (verifikasi otomatis)';
      case 'cash':
        return 'Pembayaran tunai';
      case 'credit':
        return 'Bayar Nanti / Kredit Pelanggan';
      case 'open_nota':
        return 'Nota Terbuka / Belum Lunas';
      default:
        return '';
    }
  }

  // Copy with method untuk update
  PaymentMethod copyWith({
    int? id,
    String? type,
    String? name,
    String? qrImage,
    String? bankName,
    String? accountName,
    String? accountNumber,
    bool? isActive,
    int? sortOrder,
  }) {
    return PaymentMethod(
      id: id ?? this.id,
      type: type ?? this.type,
      name: name ?? this.name,
      qrImage: qrImage ?? this.qrImage,
      bankName: bankName ?? this.bankName,
      accountName: accountName ?? this.accountName,
      accountNumber: accountNumber ?? this.accountNumber,
      isActive: isActive ?? this.isActive,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }
}
