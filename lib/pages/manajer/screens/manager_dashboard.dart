import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_multi_formatter/flutter_multi_formatter.dart';
import 'package:pos/controller/outlet_activity_controller.dart';
import 'package:pos/controller/sales_report_controller.dart';
import 'package:pos/models/Toko.dart';
import 'package:pos/pages/common_widgets/drawer/common_drawer.dart';
import 'package:pos/pages/manajer/screens/widgets/outlet_activity_logs.dart';
import 'package:pos/services/main_cash_balance_services.dart';
import 'package:pos/services/services.dart';
import 'package:pos/widgets/selection/inventory_method_selection.dart';
import 'package:pos/widgets/selection/make_to_method_selection.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import 'package:pos/utils/flushbar.dart';
import 'package:pos/utils/secure_storage.dart';
import 'package:pos/utils/formatter.dart';
import 'package:pos/models/MainCashBalance.dart';
import 'package:pos/models/User.dart';

class ManagerDashboard extends StatefulWidget {
  const ManagerDashboard({super.key});

  @override
  State<ManagerDashboard> createState() => _ManagerDashboardState();
}

class _ManagerDashboardState extends State<ManagerDashboard> {
  final MainServices services = MainServices();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  MainCashBalance? mainCashBalance;

  String? inventoryMethod;
  String? makeToMethod;

  String period = 'today';
  double totalPenjualan = 0;
  int totalTransaksi = 0;

  User? user;
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    fetchMainCashBalance();
    isMethodTenantSetting();

    // ✅ Load dashboard data hari ini
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SalesReportController>().loadDashboard(period: period);
      context.read<SalesReportController>().setPeriod(period);
    });
  }

  Future<void> fetchMainCashBalance() async {
    final getUser = await services.getUser();
    setState(() {
      user = getUser;
      isLoading = true;
      errorMessage = null;
    });
    try {
      final result = await MainCashBalanceServices().fetchMainCashBalance();

      if (!mounted) return;
      setState(() {
        mainCashBalance = result;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = e.toString();
        isLoading = false;
      });
      print('Error di _fetchMainCashBalance: $e');
    }
  }

  Future<void> isMethodTenantSetting() async {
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

  Future<void> _processTopUp({
    required String amount,
    required String description,
  }) async {
    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder:
            (context) =>
                Center(child: CircularProgressIndicator(color: Colors.cyan)),
      );

      double amount_parse = double.parse(amount.replaceAll('.', ''));
      if (amount_parse <= 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Jumlah harus angka positif dan valid.'),
          ),
        );
        return;
      }

      await MainCashBalanceServices().depositToMainCash(
        mainCashBalance!,
        amount_parse,
        description.isNotEmpty ? description : 'Top Up Saldo',
        user!.id,
      );

      Navigator.pop(context);

      await flushbar(
        context,
        "Saldo berhasil ditambahkan!",
        Color(0xFF10B981),
        Icons.check_circle,
      );

      await fetchMainCashBalance();
    } catch (e) {
      Navigator.pop(context);
      flushbar(context, e.toString(), Colors.red.shade600, Icons.error);
    }
  }

  Future<void> _processWithdrawal({
    required String amount,
    required String description,
  }) async {
    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder:
            (context) =>
                Center(child: CircularProgressIndicator(color: Colors.orange)),
      );

      double amount_parse = double.parse(amount.replaceAll('.', ''));
      if (amount_parse <= 0) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Jumlah harus angka positif dan valid.'),
          ),
        );
        return;
      }

      if (amount_parse > (mainCashBalance?.currentBalance ?? 0)) {
        Navigator.pop(context);
        flushbar(
          context,
          "Saldo tidak mencukupi untuk penarikan",
          Colors.red.shade600,
          Icons.error,
        );
        return;
      }

      await MainCashBalanceServices().withdrawFromMainCash(
        mainCashBalance!,
        amount_parse,
        description.isNotEmpty ? description : 'Penarikan Dana Owner',
        user!.id,
      );

      if (!mounted) return;
      Navigator.pop(context);

      await flushbar(
        context,
        "Penarikan berhasil!",
        Color(0xFF10B981),
        Icons.check_circle,
      );

      await fetchMainCashBalance();
    } catch (e) {
      Navigator.pop(context);
      flushbar(context, e.toString(), Colors.red.shade600, Icons.error);
    }
  }

  void _showTopUpDialog(BuildContext context) {
    final _formKey = GlobalKey<FormState>();
    final _amountController = TextEditingController(text: "0");
    final _descriptionController = TextEditingController();
    final FocusNode _amountFocus = FocusNode();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => Dialog(
            insetPadding: EdgeInsets.all(20),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Container(
              padding: EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Tambah Saldo',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.cyan[800],
                          ),
                        ),
                        IconButton(
                          icon: Icon(Icons.close, color: Colors.grey),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                    SizedBox(height: 16),
                    TextFormField(
                      controller: _amountController,
                      focusNode: _amountFocus,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        CurrencyInputFormatter(
                          thousandSeparator: ThousandSeparator.Period,
                          mantissaLength: 0,
                        ),
                      ],
                      decoration: InputDecoration(
                        labelText: 'Nominal',
                        prefixIcon: Icon(
                          Icons.attach_money,
                          color: Colors.cyan,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: Colors.cyan),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: Colors.cyan, width: 2),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Masukkan nominal';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 16),
                    TextFormField(
                      controller: _descriptionController,
                      decoration: InputDecoration(
                        labelText: 'Deskripsi (Opsional)',
                        prefixIcon: Icon(Icons.description, color: Colors.cyan),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: Colors.cyan),
                        ),
                      ),
                      maxLines: 2,
                    ),
                    SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              padding: EdgeInsets.symmetric(vertical: 14),
                              side: BorderSide(color: Colors.cyan),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            onPressed: () => Navigator.pop(context),
                            child: Text(
                              'Batal',
                              style: TextStyle(color: Colors.cyan),
                            ),
                          ),
                        ),
                        SizedBox(width: 16),
                        Expanded(
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.cyan,
                              padding: EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            onPressed: () async {
                              if (_formKey.currentState!.validate()) {
                                final amount = _amountController.text
                                    .replaceAll('.', '')
                                    .replaceAll(' Rp', '');

                                await _processTopUp(
                                  amount: amount,
                                  description: _descriptionController.text,
                                );

                                Navigator.pop(context);
                              }
                            },
                            child: Text(
                              'Simpan',
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
    );

    Future.delayed(Duration(milliseconds: 100), () {
      _amountFocus.requestFocus();
    });
  }

  void _showWithdrawalDialog(BuildContext context) {
    final _formKey = GlobalKey<FormState>();
    final _amountController = TextEditingController(text: "0");
    final _descriptionController = TextEditingController();
    final FocusNode _amountFocus = FocusNode();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => Dialog(
            insetPadding: EdgeInsets.all(20),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Container(
              padding: EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Tarik Saldo',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.orange[800],
                          ),
                        ),
                        IconButton(
                          icon: Icon(Icons.close, color: Colors.grey),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                    SizedBox(height: 8),
                    Container(
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.orange.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.info_outline,
                            color: Colors.orange,
                            size: 20,
                          ),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Saldo tersedia: Rp ${formatter(mainCashBalance?.currentBalance ?? 0)}',
                              style: TextStyle(
                                color: Colors.orange[800],
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 16),
                    TextFormField(
                      controller: _amountController,
                      focusNode: _amountFocus,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        CurrencyInputFormatter(
                          thousandSeparator: ThousandSeparator.Period,
                          mantissaLength: 0,
                        ),
                      ],
                      decoration: InputDecoration(
                        labelText: 'Nominal Penarikan',
                        prefixIcon: Icon(Icons.money_off, color: Colors.orange),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: Colors.orange),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(
                            color: Colors.orange,
                            width: 2,
                          ),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Masukkan nominal';
                        }
                        double amount = double.parse(value.replaceAll('.', ''));
                        if (amount > (mainCashBalance?.currentBalance ?? 0)) {
                          return 'Saldo tidak mencukupi';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 16),
                    TextFormField(
                      controller: _descriptionController,
                      decoration: InputDecoration(
                        labelText: 'Deskripsi (Opsional)',
                        prefixIcon: Icon(
                          Icons.description,
                          color: Colors.orange,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: Colors.orange),
                        ),
                      ),
                      maxLines: 2,
                    ),
                    SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              padding: EdgeInsets.symmetric(vertical: 14),
                              side: BorderSide(color: Colors.orange),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            onPressed: () => Navigator.pop(context),
                            child: Text(
                              'Batal',
                              style: TextStyle(color: Colors.orange),
                            ),
                          ),
                        ),
                        SizedBox(width: 16),
                        Expanded(
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.orange,
                              padding: EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            onPressed: () async {
                              if (_formKey.currentState!.validate()) {
                                final amount = _amountController.text
                                    .replaceAll('.', '')
                                    .replaceAll(' Rp', '');

                                await _processWithdrawal(
                                  amount: amount,
                                  description: _descriptionController.text,
                                );
                                if (!mounted) return;
                                Navigator.pop(context);
                              }
                            },
                            child: Text(
                              'Tarik Saldo',
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
    );

    Future.delayed(Duration(milliseconds: 100), () {
      _amountFocus.requestFocus();
    });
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
      drawer: CommonDrawer(currentRoute: 'dashboard'),
      body: RefreshIndicator(
        onRefresh: () async {
          await fetchMainCashBalance();
          await context
              .read<OutletActivityController>()
              .refreshRecentActivities();
          await context.read<OutletActivityController>().refreshAllActivities();
        },
        color: Colors.cyan,
        backgroundColor: Colors.white, // Background spinner
        strokeWidth: 3.0,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildSaldoCard(),
            const SizedBox(height: 20),
            _buildQuickStats(),
            const SizedBox(height: 20),
            RecentActivityWidget(),
          ],
        ),
      ),
    );
  }

  Widget _buildSaldoCard() {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: _boxDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.account_balance_wallet,
                    color: Colors.grey[600],
                    size: 20,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Saldo Toko',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  GestureDetector(
                    onTap: () => _showTopUpDialog(context),
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.cyan.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.add, color: Colors.cyan, size: 16),
                          SizedBox(width: 4),
                          Text(
                            'Top Up',
                            style: TextStyle(color: Colors.cyan, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(width: 8),
                  GestureDetector(
                    onTap: () => _showWithdrawalDialog(context),
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.orange.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.remove, color: Colors.orange, size: 16),
                          SizedBox(width: 4),
                          Text(
                            'Tarik',
                            style: TextStyle(
                              color: Colors.orange,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // SizedBox(width: 8),
                  // GestureDetector(
                  //   onTap: () {},
                  //   child: Icon(
                  //     Icons.history,
                  //     color: Colors.grey[600],
                  //     size: 20,
                  //   ),
                  // ),
                ],
              ),
            ],
          ),
          SizedBox(height: 12),
          if (isLoading)
            Row(
              children: [
                Text(
                  'Rp ',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                ),
                Shimmer.fromColors(
                  baseColor: Colors.grey[300]!,
                  highlightColor: Colors.grey[100]!,
                  child: Container(width: 150, height: 32, color: Colors.white),
                ),
              ],
            )
          else if (errorMessage != null)
            // ✅ Error state — tidak tampilkan angka 0
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.orange.withOpacity(0.07),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.orange.withOpacity(0.2)),
              ),
              child: Row(
                children: [
                  Icon(Icons.wifi_off_rounded, color: Colors.orange, size: 18),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Saldo tidak dapat dimuat.\nPeriksa koneksi internet.',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.orange[800],
                        height: 1.4,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: fetchMainCashBalance,
                    child: Container(
                      padding: EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.orange.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Icon(
                        Icons.refresh_rounded,
                        color: Colors.orange,
                        size: 16,
                      ),
                    ),
                  ),
                ],
              ),
            )
          else
            Text(
              'Rp ${formatter(mainCashBalance?.currentBalance ?? 0)}',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
            ),

          SizedBox(height: 16),
          // Container(
          //   padding: EdgeInsets.all(12),
          //   decoration: BoxDecoration(
          //     color: Colors.grey[100],
          //     borderRadius: BorderRadius.circular(8),
          //   ),
          //   child: Row(
          //     children: [
          //       Expanded(
          //         child: Text(
          //           'https://toko-cerdas.co/tokooooo',
          //           style: TextStyle(color: Colors.grey[700], fontSize: 13),
          //           overflow: TextOverflow.ellipsis,
          //         ),
          //       ),
          //       SizedBox(width: 8),
          //       Icon(Icons.copy, color: Colors.grey[600], size: 18),
          //     ],
          //   ),
          // ),
          // SizedBox(height: 12),
          // Row(
          //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
          //   children: [
          //     GestureDetector(
          //       onTap: () {},
          //       child: Text(
          //         'Kustom URL',
          //         style: TextStyle(color: Colors.cyan, fontSize: 13),
          //       ),
          //     ),
          //     Row(
          //       children: [
          //         Icon(
          //           Icons.remove_red_eye_outlined,
          //           color: Colors.cyan,
          //           size: 16,
          //         ),
          //         SizedBox(width: 4),
          //         Text(
          //           'Tampilan',
          //           style: TextStyle(color: Colors.cyan, fontSize: 13),
          //         ),
          //         SizedBox(width: 16),
          //         Icon(Icons.share_outlined, color: Colors.cyan, size: 16),
          //         SizedBox(width: 4),
          //         Text(
          //           'Sebarkan',
          //           style: TextStyle(color: Colors.cyan, fontSize: 13),
          //         ),
          //       ],
          //     ),
          //   ],
          // ),
        ],
      ),
    );
  }

  Widget _buildQuickStats() {
    return Consumer<SalesReportController>(
      builder: (context, controller, child) {
        final currentPeriod = controller.dashboardData?.summary.currentPeriod;
        final isLoadingDashboard =
            controller.isLoading && controller.dashboardData == null;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Ringkasan Hari Ini',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                if (controller.dashboardData?.summary.growth != null)
                  _buildGrowthBadge(
                    controller.dashboardData!.summary.growth.salesGrowth,
                    controller.currentPeriod, // ✅ pass period
                  ),
              ],
            ),
            SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    icon: Icons.trending_up,
                    title: 'Penjualan',
                    value:
                        isLoadingDashboard
                            ? null
                            : 'Rp ${formatter(currentPeriod?.totalSales ?? 0)}',
                    color: Colors.green,
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    icon: Icons.shopping_cart,
                    title: 'Transaksi',
                    value:
                        isLoadingDashboard
                            ? null
                            : '${currentPeriod?.totalTransactions ?? 0}',
                    color: Colors.blue,
                  ),
                ),
              ],
            ),
            SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    icon: Icons.account_balance,
                    title: 'Laba Kotor',
                    value:
                        isLoadingDashboard
                            ? null
                            : 'Rp ${formatter(currentPeriod?.totalProfit ?? 0)}',
                    color: Colors.purple,
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    icon: Icons.receipt_long,
                    title: 'Rata-rata',
                    value:
                        isLoadingDashboard
                            ? null
                            : 'Rp ${formatter(currentPeriod?.avgTransactionValue ?? 0)}',
                    color: Colors.orange,
                  ),
                ),
              ],
            ),
            if (controller.error != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.orange.withOpacity(0.2)),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.wifi_off_rounded,
                        color: Colors.orange,
                        size: 16,
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Data tidak dapat dimuat, periksa koneksi internet',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.orange[800],
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap:
                            () => context
                                .read<SalesReportController>()
                                .loadDashboard(period: period),
                        child: Icon(
                          Icons.refresh_rounded,
                          color: Colors.orange,
                          size: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildGrowthBadge(double growth, String period) {
    final isPositive = growth >= 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: (isPositive ? Colors.green : Colors.red).withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isPositive
                    ? Icons.arrow_upward_rounded
                    : Icons.arrow_downward_rounded,
                size: 12,
                color: isPositive ? Colors.green[700] : Colors.red[700],
              ),
              SizedBox(width: 2),
              Text(
                '${growth.abs().toStringAsFixed(1)}%',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: isPositive ? Colors.green[700] : Colors.red[700],
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 2),
        Text(
          _getComparisonLabel(period), // ✅ dinamis
          style: TextStyle(fontSize: 10, color: Colors.grey[500]),
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String title,
    required String? value, // ✅ nullable untuk loading state
    required Color color,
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
          value == null
              ? Shimmer.fromColors(
                baseColor: Colors.grey[300]!,
                highlightColor: Colors.grey[100]!,
                child: Container(
                  height: 20,
                  width: 100,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              )
              : Text(
                value,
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

  String _getComparisonLabel(String period) {
    switch (period) {
      case 'today':
        return 'vs kemarin';
      case 'this_week':
        return 'vs minggu lalu';
      case 'this_month':
        return 'vs bulan lalu';
      case 'this_year':
        return 'vs tahun lalu';
      default:
        return 'vs periode sebelumnya';
    }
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
