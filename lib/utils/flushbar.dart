import 'package:another_flushbar/flushbar.dart';
import 'package:flutter/material.dart';
import 'package:pos/widgets/pengaturan/pengaturan_printer.dart';

Future<void> flushbar(
  BuildContext context,
  String message,
  Color colors,
  IconData icon,
) async {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Row(
        children: [
          Icon(icon, color: Colors.white),
          SizedBox(width: 12),
          Expanded(child: Text(message)),
        ],
      ),
      backgroundColor: colors,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.all(16),
    ),
  );
  // // 1. Buat objek Flushbar dan simpan ke variabel
  // final Flushbar myFlushbar = Flushbar(
  //   flushbarPosition: FlushbarPosition.TOP,
  //   margin: const EdgeInsets.all(16),
  //   borderRadius: BorderRadius.circular(12),
  //   backgroundColor: colors,
  //   icon: Icon(icon, color: Colors.white),
  //   // Durasi tetap ada, tetapi klik akan menutupnya lebih awal
  //   duration: const Duration(milliseconds: 2000),
  //   messageText: Text(message, style: const TextStyle(color: Colors.white)),

  //   // 2. Tambahkan properti onTap
  //   // 'f' adalah instance Flushbar yang sedang ditampilkan
  //   onTap: (f) {
  //     f.dismiss(); // Tutup Flushbar ketika diklik
  //   },
  // );

  // // 3. Tampilkan Flushbar
  // await myFlushbar.show(context);
}

void flushbarV2(
  BuildContext context,
  String message,
  Color colors,
  IconData icon,
) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Row(
        children: [
          Icon(icon, color: Colors.white),
          SizedBox(width: 12),
          Text(message),
        ],
      ),
      backgroundColor: colors,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ),
  );
}

void showConnectionFlushbar(BuildContext context, String message) {
  Flushbar(
    margin: const EdgeInsets.all(16),
    borderRadius: BorderRadius.circular(12),
    backgroundColor: Colors.red.shade600,
    icon: const Icon(Icons.info, color: Colors.white),
    duration: const Duration(seconds: 3),
    messageText: Text(message, style: const TextStyle(color: Colors.white)),
    mainButton: TextButton(
      onPressed: () {
        Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => PengaturanPrinter()));
      },
      child: const Text(
        'Buka Pengaturan',
        style: TextStyle(color: Colors.white),
      ),
    ),
  ).show(context);
}
