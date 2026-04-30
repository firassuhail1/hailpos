import 'dart:math';

import 'package:intl/intl.dart';

String generateTransactionCode() {
  final now = DateTime.now();

  // 1. Format tanggal standar: YYYYMMDD
  final String date = DateFormat('yyyyMMdd').format(now);

  // 2. Ambil Timestamp dalam Milidetik
  // Kita ambil 6-7 digit terakhir agar kode tidak terlalu panjang tapi tetap unik
  final String millis = now.millisecondsSinceEpoch.toString();
  final String uniqueTime = millis.substring(millis.length - 6);

  // 3. Tambahkan 3 karakter Alfanumerik acak sebagai pengaman tambahan
  // (Berfungsi jika ada 2 transaksi diproses di milidetik yang sama persis)
  const String chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
  final String randomStr =
      List.generate(3, (index) {
        return chars[Random().nextInt(chars.length)];
      }).join();

  // Hasil: TRX20260317-123456-A1B
  // Format: TRX[TANGGAL]-[MILIDETIK]-[RANDOM]
  return "TRX$date-$uniqueTime-$randomStr";
}
