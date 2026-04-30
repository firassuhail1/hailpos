class TransaksiItem {
  final String namaProduct;
  final int harga;
  final int quantity;
  final int totalHarga;

  TransaksiItem({
    required this.namaProduct,
    required this.harga,
    required this.quantity,
    required this.totalHarga,
  });

  factory TransaksiItem.fromJson(Map<String, dynamic> json) {
    try {
      return TransaksiItem(
        namaProduct: json['nama_product']?.toString() ?? "-",

        harga: int.tryParse(json['harga']?.toString() ?? '0') ?? 0,

        quantity: int.tryParse(json['quantity']?.toString() ?? '0') ?? 0,

        totalHarga: int.tryParse(json['totalHarga']?.toString() ?? '0') ?? 0,
      );
    } catch (e, stackTrace) {
      // ✅ Log error + stacktrace lengkap
      print('❌ Error parsing TransaksiItem');
      print('📦 Raw JSON: $json');
      print('🧨 Error: $e');
      print('📍 StackTrace:\n$stackTrace');

      // ✅ Fallback agar aplikasi tidak crash
      return TransaksiItem(
        namaProduct: "-",
        harga: 0,
        quantity: 0,
        totalHarga: 0,
      );
    }
  }
}
