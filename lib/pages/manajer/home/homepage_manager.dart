import 'package:flutter/material.dart';
import 'package:pos/pages/manajer/screens/manager_dashboard.dart';
import 'package:pos/utils/showdialog.dart';
import 'package:flutter/services.dart';

class HomePageManager extends StatefulWidget {
  const HomePageManager({super.key});

  @override
  State<HomePageManager> createState() => _HomePageManagerState();
}

class _HomePageManagerState extends State<HomePageManager> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, result) async {
          if (didPop) return;

          final bool shouldPop = await confirmDialog(
            context,
            "Peringatan",
            "Apakah anda yakin ingin keluar dari aplikasi?",
          );

          if (context.mounted && shouldPop) {
            SystemNavigator.pop(); // ← ganti ini
          }
        },
        child: ManagerDashboard(),
      ),
    );
  }
}
