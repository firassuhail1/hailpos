import 'package:flutter/material.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:pos/models/Outlet.dart';
import 'package:pos/models/User.dart';
import 'package:pos/pages/common_widgets/attendance/manager/leave_request_pending.dart';
import 'package:pos/pages/common_widgets/financial_report/financial_report.dart';
import 'package:pos/pages/common_widgets/inventory_shrinkage/shrinkage_report_page.dart';
import 'package:pos/pages/common_widgets/manajemen_bahan_baku/manajemen_raw_material.dart';
import 'package:pos/pages/common_widgets/manajemen_expense/expense_list_page.dart';
import 'package:pos/pages/common_widgets/manajemen_jadwal/manajemen_jadwal.dart';
import 'package:pos/pages/common_widgets/manajemen_product/manajemen_produk.dart';
import 'package:pos/pages/common_widgets/manajemen_promotion/manajemen_promotion.dart';
import 'package:pos/pages/common_widgets/manajemen_resep/manajemen_resep.dart';
// import 'package:pos/pages/common_widgets/overtime/overtime_approval_page.dart';
// import 'package:pos/pages/common_widgets/overtime/overtime_list_page.dart';
// import 'package:pos/pages/common_widgets/payroll/payroll_list_page.dart';
import 'package:pos/pages/common_widgets/pembelian/pembelian.dart';
import 'package:pos/pages/common_widgets/pengaturan/pengaturan.dart';
import 'package:pos/pages/common_widgets/pengaturan_meja/pengaturan_meja.dart';
import 'package:pos/pages/common_widgets/pos/pos.dart';
import 'package:pos/pages/common_widgets/sales_report/sales_report.dart';
import 'package:pos/pages/common_widgets/sales_target/sales_target_list.dart';
import 'package:pos/pages/common_widgets/shift_swap/manager_approval_swap_shift.dart';
import 'package:pos/pages/manajer/screens/manager_dashboard.dart';
import 'package:pos/services/services.dart';
import 'package:pos/utils/capitalize.dart';
import 'package:pos/utils/logout.dart';

class CommonDrawer extends StatefulWidget {
  final String currentRoute; // Tambahkan parameter ini

  const CommonDrawer({super.key, required this.currentRoute});

  @override
  State<CommonDrawer> createState() => _CommonDrawerState();
}

class _CommonDrawerState extends State<CommonDrawer> {
  User? user;
  Outlet? outlet;
  String? makeToMethod;

  @override
  void initState() {
    super.initState();
    _fetchUser();
    _fetchOutlet();
  }

  Future<void> _fetchUser() async {
    String? _makeToMethod = await MainServices().getMakeToMethod();
    final _user = await MainServices().getUser();
    setState(() {
      user = _user;
      makeToMethod = _makeToMethod;
    });
  }

  Future<void> _fetchOutlet() async {
    String? _makeToMethod = await MainServices().getMakeToMethod();
    final _outlet = await MainServices().getOutlet();
    setState(() {
      outlet = _outlet;
      makeToMethod = _makeToMethod;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Container(
        color: Colors.white,
        child: Column(
          children: [
            // Header Drawer
            Container(
              width: double.infinity,
              height: 280,
              decoration: BoxDecoration(color: Colors.grey.shade200),
              child: Stack(
                children: [
                  // Background Image / Icon
                  Positioned.fill(
                    child:
                        outlet?.image != null
                            ? Image.network(
                              outlet!.image!,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  color: Colors.cyan.shade100,
                                  child: Icon(
                                    Icons.store,
                                    size: 80,
                                    color: Colors.cyan.shade300,
                                  ),
                                );
                              },
                            )
                            : Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Colors.cyan.shade300,
                                    Colors.cyan.shade600,
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                              ),
                              child: Center(
                                child: Icon(
                                  Icons.store,
                                  size: 80,
                                  color: Colors.white.withOpacity(0.3),
                                ),
                              ),
                            ),
                  ),

                  // Gradient Overlay (gelap di bawah)
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.transparent,
                            Colors.black.withOpacity(0.3),
                            Colors.black.withOpacity(0.7),
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          stops: [0.0, 0.5, 1.0],
                        ),
                      ),
                    ),
                  ),

                  // Content (Text di bawah)
                  Positioned(
                    left: 24,
                    right: 24,
                    bottom: 24,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user?.name ?? 'Manager',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            shadows: [
                              Shadow(
                                color: Colors.black.withOpacity(0.5),
                                offset: Offset(0, 1),
                                blurRadius: 4,
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 6),
                        Row(
                          children: [
                            Icon(
                              Icons.store,
                              size: 16,
                              color: Colors.white.withOpacity(0.9),
                            ),
                            SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                outlet?.outletName.capitalize() ?? "-",
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.9),
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                              Icons.email_outlined,
                              size: 14,
                              color: Colors.white.withOpacity(0.8),
                            ),
                            SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                user?.email ??
                                    user?.noHp ??
                                    'manager@hailpos.com',
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.8),
                                  fontSize: 13,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Menu Items
            Expanded(
              child: ListView(
                padding: EdgeInsets.symmetric(vertical: 8),
                children: [
                  _buildDrawerItem(
                    icon: Icons.dashboard_rounded,
                    title: 'Dashboard',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => ManagerDashboard()),
                      );
                    },
                    isActive: widget.currentRoute == 'dashboard',
                  ),
                  Divider(height: 1, indent: 16, endIndent: 16),

                  _buildDrawerSection('MANAJEMEN OPERASIONAL'),
                  _buildDrawerItem(
                    icon: Icons.shopping_bag_outlined,
                    title: 'Daftar Produk',
                    color: Colors.cyan.shade800,
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (_) => ManajemenProduk()),
                        (Route<dynamic> route) {
                          return route
                              .isFirst; // Jika ingin benar-benar sampai ke akar paling bawah
                        },
                      );
                    },
                    isActive: widget.currentRoute == 'product',
                  ),
                  _buildDrawerItem(
                    icon: Icons.trending_down,
                    title: 'Penyusutan Produk',
                    color: Colors.cyan.shade800,
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ShrinkageReportPage(),
                        ),
                        (Route<dynamic> route) {
                          return route
                              .isFirst; // Jika ingin benar-benar sampai ke akar paling bawah
                        },
                      );
                    },
                    isActive: widget.currentRoute == 'shrinkage-report',
                  ),

                  if (makeToMethod == "make_to_order") ...[
                    _buildDrawerItem(
                      icon: Icons.construction,
                      title: 'Daftar Bahan Baku',
                      color: Colors.blue.shade800,
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ManajemenRawMaterial(),
                          ),
                          (Route<dynamic> route) {
                            return route
                                .isFirst; // Jika ingin benar-benar sampai ke akar paling bawah
                          },
                        );
                      },
                      isActive: widget.currentRoute == 'raw_material',
                    ),
                    _buildDrawerItem(
                      icon: Icons.receipt,
                      title: 'Resep',
                      color: Colors.green[700]!,
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(builder: (_) => ManajemenResep()),
                          (Route<dynamic> route) {
                            return route
                                .isFirst; // Jika ingin benar-benar sampai ke akar paling bawah
                          },
                        );
                      },
                      isActive: widget.currentRoute == 'resep',
                    ),
                  ],
                  _buildDrawerItem(
                    icon: Icons.schedule_outlined,
                    title: 'Kelola Jadwal',
                    color: Colors.pink.shade800,
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (_) => ManajemenJadwal()),
                        (Route<dynamic> route) {
                          return route
                              .isFirst; // Jika ingin benar-benar sampai ke akar paling bawah
                        },
                      );
                    },
                    isActive: widget.currentRoute == 'jadwal',
                  ),
                  _buildDrawerItem(
                    icon: Icons.shopping_cart_outlined,
                    title: 'Pembelian',
                    color: Colors.deepPurple[700]!,
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (_) => Pembelian()),
                        (Route<dynamic> route) {
                          return route
                              .isFirst; // Jika ingin benar-benar sampai ke akar paling bawah
                        },
                      );
                    },
                    isActive: widget.currentRoute == 'purchase',
                  ),
                  _buildDrawerItem(
                    icon: Icons.receipt_long_outlined,
                    title: 'Pengeluaran',
                    color: Colors.orange[900]!,
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (_) => ExpenseListPage()),
                        (Route<dynamic> route) {
                          return route
                              .isFirst; // Jika ingin benar-benar sampai ke akar paling bawah
                        },
                      );
                    },
                    isActive: widget.currentRoute == 'expenses',
                  ),

                  Divider(height: 1, indent: 16, endIndent: 16),
                  _buildDrawerSection('POS'),
                  _buildDrawerItem(
                    icon: MdiIcons.cashRegister,
                    title: 'Kasir',
                    color: Colors.cyan.shade800,
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (_) => Pos()),
                        (Route<dynamic> route) {
                          return route
                              .isFirst; // Jika ingin benar-benar sampai ke akar paling bawah
                        },
                      );
                    },
                    isActive: widget.currentRoute == 'pos',
                  ),

                  _buildDrawerItem(
                    icon: MdiIcons.table,
                    title: 'Meja',
                    color: Colors.green.shade800,
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (_) => PengaturanMeja()),
                        (Route<dynamic> route) {
                          return route
                              .isFirst; // Jika ingin benar-benar sampai ke akar paling bawah
                        },
                      );
                    },
                    isActive: widget.currentRoute == 'table',
                  ),
                  Divider(height: 1, indent: 16, endIndent: 16),
                  _buildDrawerSection('MANAJEMEN BISNIS'),
                  _buildDrawerItem(
                    icon: Icons.track_changes,
                    title: 'Sales Target',
                    color: Colors.cyan.shade800,
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                          builder: (_) => SalesTargetListPage(),
                        ),
                        (Route<dynamic> route) {
                          return route
                              .isFirst; // Jika ingin benar-benar sampai ke akar paling bawah
                        },
                      );
                    },
                    isActive: widget.currentRoute == 'sales_target',
                  ),
                  _buildDrawerItem(
                    icon: Icons.discount,
                    title: 'Promo Diskon',
                    color: const Color.fromARGB(255, 24, 143, 0),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (_) => PromotionListPage()),
                        (Route<dynamic> route) {
                          return route
                              .isFirst; // Jika ingin benar-benar sampai ke akar paling bawah
                        },
                      );
                    },
                    isActive: widget.currentRoute == 'promotion',
                  ),

                  Divider(height: 1, indent: 16, endIndent: 16),
                  _buildDrawerSection('LAPORAN & ANALISIS'),
                  _buildDrawerItem(
                    icon: Icons.assessment_outlined,
                    title: 'Sales Report',
                    color: Colors.blue[900]!,
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (_) => SalesReportPage()),
                        (Route<dynamic> route) {
                          return route
                              .isFirst; // Jika ingin benar-benar sampai ke akar paling bawah
                        },
                      );
                    },
                    isActive: widget.currentRoute == 'sales_report',
                  ),
                  _buildDrawerItem(
                    icon: Icons.account_balance_wallet_outlined,
                    title: 'Financial Report',
                    color: Colors.green[900]!,
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                          builder: (_) => FinancialReportPage(),
                        ),
                        (Route<dynamic> route) {
                          return route
                              .isFirst; // Jika ingin benar-benar sampai ke akar paling bawah
                        },
                      );
                    },
                    isActive: widget.currentRoute == 'financial_report',
                  ),

                  Divider(height: 1, indent: 16, endIndent: 16),
                  _buildDrawerSection('Permintaan Karyawan'),
                  _buildDrawerItem(
                    icon: Icons.swap_horiz_rounded,
                    title: 'Persetujuan Swap Shift',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ManagerApprovalPage(),
                        ),
                        (Route<dynamic> route) {
                          return route
                              .isFirst; // Jika ingin benar-benar sampai ke akar paling bawah
                        },
                      );
                    },
                  ),
                  _buildDrawerItem(
                    icon: Icons.event_note,
                    title: 'Izin',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                          builder: (_) => LeaveManagementPage(),
                        ),
                        (Route<dynamic> route) {
                          return route
                              .isFirst; // Jika ingin benar-benar sampai ke akar paling bawah
                        },
                      );
                    },
                  ),

                  // Divider(height: 1, indent: 16, endIndent: 16),
                  // _buildDrawerSection('Gaji'),
                  // _buildDrawerItem(
                  //   icon: Icons.playlist_add_check_circle_outlined,
                  //   title: 'Daftar Gaji',
                  //   onTap: () {
                  //     Navigator.pop(context);
                  //     Navigator.push(
                  //       context,
                  //       MaterialPageRoute(builder: (_) => PayrollListPage()),
                  //     );
                  //   },
                  // ),
                  // _buildDrawerItem(
                  //   icon: Icons.playlist_add_check_circle_outlined,
                  //   title: 'Overtime',
                  //   onTap: () {
                  //     Navigator.pop(context);
                  //     Navigator.push(
                  //       context,
                  //       MaterialPageRoute(builder: (_) => OvertimeListPage()),
                  //     );
                  //   },
                  // ),
                  // _buildDrawerItem(
                  //   icon: Icons.playlist_add_check_circle_outlined,
                  //   title: 'Permintaan Overtime',
                  //   onTap: () {
                  //     Navigator.pop(context);
                  //     Navigator.push(
                  //       context,
                  //       MaterialPageRoute(
                  //         builder: (_) => OvertimeApprovalPage(),
                  //       ),
                  //     );
                  //   },
                  // ),
                  Divider(height: 1, indent: 16, endIndent: 16),
                  _buildDrawerSection('PENGATURAN'),
                  _buildDrawerItem(
                    icon: Icons.settings_outlined,
                    title: 'Pengaturan',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (_) => SettingsPage()),
                        (Route<dynamic> route) {
                          return route
                              .isFirst; // Jika ingin benar-benar sampai ke akar paling bawah
                        },
                      );
                    },
                  ),
                  // _buildDrawerItem(
                  //   icon: Icons.help_outline,
                  //   title: 'Bantuan',
                  //   onTap: () {},
                  // ),
                ],
              ),
            ),

            // Footer Drawer
            Container(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 2),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: Colors.grey.shade200)),
              ),
              child: _buildDrawerItem(
                icon: Icons.logout,
                title: 'Keluar',
                color: Colors.red,
                onTap: () async {
                  confirmLogout(context, isUnauthorized: true);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawerSection(String title) {
    return Padding(
      padding: EdgeInsets.fromLTRB(24, 16, 24, 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.grey[600],
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildDrawerItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? color,
    bool isActive = false,
  }) {
    return ListTile(
      leading: Icon(
        icon,
        color: isActive ? Colors.cyan : (color ?? Colors.grey[700]),
        size: 24,
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 15,
          fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
          color: isActive ? Colors.cyan : Colors.grey[800],
        ),
      ),
      contentPadding: EdgeInsets.symmetric(horizontal: 24, vertical: 4),
      dense: true,
      onTap: onTap,
      tileColor: isActive ? Colors.cyan.withOpacity(0.1) : null,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    );
  }
}
