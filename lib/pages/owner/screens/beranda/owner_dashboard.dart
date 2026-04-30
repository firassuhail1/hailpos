import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:pos/controller/owner_sales_report_controller.dart';
import 'package:pos/models/Toko.dart';
import 'package:pos/pages/owner/screens/beranda/log_activity/widgets/activity_logs.dart';
import 'package:pos/pages/owner/screens/drawer/owner_drawer.dart';
import 'package:pos/services/services.dart';
import 'package:pos/utils/logout.dart';
import 'package:pos/widgets/selection/inventory_method_selection.dart';
import 'package:pos/widgets/selection/make_to_method_selection.dart';
import 'package:pos/utils/secure_storage.dart'; // Menggunakan SecureStorage yang support web & mobile
import 'package:pos/utils/formatter.dart';
import 'package:pos/models/User.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

class OwnerDashboard extends StatefulWidget {
  const OwnerDashboard({super.key});

  @override
  State<OwnerDashboard> createState() => _OwnerDashboardState();
}

class _OwnerDashboardState extends State<OwnerDashboard> {
  final MainServices services = MainServices();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  // Ubah dari late menjadi nullable
  OwnerSalesReportController? controller;

  String? inventoryMethod;
  String? makeToMethod;

  double totalPenjualan = 0;
  int totalTransaksi = 0;

  User? user;
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _initializeData();
    _fetchUser();
  }

  Future<void> _fetchUser() async {
    final _user = await services.getUser();

    if (mounted) {
      setState(() {
        user = _user;
      });
    }
  }

  // Gabungkan semua inisialisasi data di satu method
  Future<void> _initializeData() async {
    await isMethodTenantSetting();

    // Pastikan widget masih mounted
    if (!mounted) return;

    // Inisialisasi controller setelah widget mounted
    controller = context.read<OwnerSalesReportController>();

    // Load sales report
    await controller?.loadSalesReport();

    // ✅ CEK APAKAH DATA NULL SETELAH LOAD
    if (mounted && controller?.reportData == null) {
      // Jika data null, panggil logout
      await confirmLogout(context, isUnauthorized: true);
      return;
    }

    if (mounted) {
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> isMethodTenantSetting() async {
    // Menggunakan storage dari secure_storage.dart yang support web & mobile
    String? _toko = await storage.read(key: '_tenant');

    if (_toko == null || !mounted) return;

    final toko = Toko.fromJson(jsonDecode(_toko));

    if (!mounted) return;

    setState(() {
      inventoryMethod = toko.inventoryMethod;
      makeToMethod = toko.makeToMethod;
    });

    if ((inventoryMethod == null || inventoryMethod == "") && mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const InventoryMethodSelection()),
      );
    }

    if ((makeToMethod == null || makeToMethod == "") && mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const MakeToMethodSelection()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.cyan,
        leading: IconButton(
          icon: Icon(Icons.menu, color: Colors.white),
          onPressed: () => _scaffoldKey.currentState?.openDrawer(),
        ),
        title: Row(
          children: [
            const Text(
              'Hailpos',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.notifications_outlined, color: Colors.white),
            onPressed: () {},
          ),
          const SizedBox(width: 8),
        ],
      ),
      drawer: OwnerDrawer(currentRoute: 'dashboard'),
      body: RefreshIndicator(
        onRefresh: () async {
          await Provider.of<OwnerSalesReportController>(
            context,
            listen: false,
          ).loadSalesReport();
        },
        color: Colors.cyan,
        backgroundColor: Colors.white, // Background spinner
        strokeWidth: 3.0,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Gunakan Consumer untuk auto-rebuild saat data berubah
            Consumer<OwnerSalesReportController>(
              builder: (context, ctrl, _) {
                return _buildQuickStats(ctrl);
              },
            ),
            const SizedBox(height: 20),
            OwnerActivityWidget(),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickStats(OwnerSalesReportController ctrl) {
    // Cek apakah data sudah ada
    final hasData = ctrl.reportData != null;
    final totalSales = ctrl.reportData?.kpi.totalSales ?? 0;
    final totalTransactions = ctrl.reportData?.kpi.totalTransactions ?? 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Ringkasan Bulan Ini',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                icon: Icons.trending_up,
                title: 'Penjualan',
                value: hasData ? 'Rp ${formatter(totalSales)}' : null,
                color: Colors.green,
                isLoading: !hasData,
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                icon: Icons.shopping_cart,
                title: 'Transaksi',
                value: hasData ? totalTransactions.toString() : null,
                color: Colors.blue,
                isLoading: !hasData,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String title,
    required String? value,
    required Color color,
    bool isLoading = false,
  }) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: _boxDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
            ],
          ),
          SizedBox(height: 12),
          Text(title, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
          SizedBox(height: 4),
          // Shimmer effect hanya untuk value
          isLoading
              ? _buildShimmerValue()
              : Text(
                value ?? '0',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[800],
                ),
              ),
        ],
      ),
    );
  }

  // Widget shimmer untuk value
  Widget _buildShimmerValue() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Container(
        width: double.infinity,
        height: 22,
        decoration: BoxDecoration(
          color: Colors.grey[300],
          borderRadius: BorderRadius.circular(4),
        ),
      ),
    );
  }

  BoxDecoration _boxDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.05),
          blurRadius: 10,
          offset: Offset(0, 2),
        ),
      ],
    );
  }
}
