import 'package:flutter/material.dart';
import 'package:pos/pages/auth/login_page.dart';
import 'package:pos/utils/secure_storage.dart';
import 'package:pos/services/auth_services.dart';
import 'package:pos/utils/showdialog.dart';
import 'package:shared_preferences/shared_preferences.dart';

final AuthServices authServices = AuthServices();

Future<void> confirmLogout(
  BuildContext context, {
  bool isUnauthorized = false,
}) async {
  final confirm = await confirmDialog(
    context,
    "Peringatan",
    "Apakah anda yakin ingin keluar?",
  );

  if (confirm == true) {
    if (isUnauthorized) {
      // ⬇️ PAKSA LOGOUT TANPA API
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();

      await storage.delete(key: '_token');
      await storage.delete(key: '_user');
      await storage.delete(key: '_outlet');
      // await storage.delete(key: '_cashier_session');

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => LoginPage()),
        (_) => false,
      );
      return; // ⬅️ PENTING
    } else {
      // logout normal
      final result = await authServices.logout();
      if (result) {
        await storage.delete(key: '_token');
        await storage.delete(key: '_user');
        await storage.delete(key: '_outlet');
        // await storage.delete(key: '_cashier_session');

        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => LoginPage()),
          (_) => false,
        );
      }
    }
  }

  // if (confirm == true) {
  //   await logout(context);
  // }
}

// Future<void> logout(BuildContext context) async {
//   try {
//     await storage.delete(key: '_token'); // Hapus token
//     print("Token berhasil dihapus");
//     Navigator.of(context).pushAndRemoveUntil(
//       MaterialPageRoute(builder: (context) => LandingPage()),
//       (route) => false,
//     );
//   } catch (e) {
//     print("Gagal menghapus token: $e");
//   }
// }
