import 'package:flutter/material.dart';
import 'package:pos/models/User.dart';
// import 'package:pos/pages/common_widgets/overtime/overtime_monitoring.dart';
// import 'package:pos/pages/common_widgets/payroll/payroll_list_page.dart';
import 'package:pos/pages/common_widgets/pengaturan/pengaturan.dart';
// import 'package:pos/pages/common_widgets/salary_component/salary_component_list_page.dart';
import 'package:pos/pages/owner/screens/beranda/expenses/expense_list_page.dart';
import 'package:pos/pages/owner/screens/beranda/fixed_asset/fixed_asset.dart';
import 'package:pos/pages/owner/screens/beranda/manajemen_karyawan/manajemen_karyawan.dart';
import 'package:pos/pages/owner/screens/beranda/manajemen_outlet/manajemen_outlets.dart';
import 'package:pos/pages/owner/screens/beranda/observe_jadwal/observe_jadwal.dart';
import 'package:pos/pages/owner/screens/beranda/observe_produk/observe_produk.dart';
import 'package:pos/pages/owner/screens/beranda/owner_dashboard.dart';
import 'package:pos/pages/owner/screens/laporan/financials/owner_financial_report.dart';
import 'package:pos/pages/owner/screens/laporan/sales/owner_sales_report.dart';
import 'package:pos/pages/owner/screens/laporan/shift/owner_shift_report.dart';
import 'package:pos/pages/owner/screens/laporan/tax/tax_report.dart';
import 'package:pos/services/services.dart';
import 'package:pos/utils/capitalize.dart';
import 'package:pos/utils/logout.dart';

class OwnerDrawer extends StatefulWidget {
  final String currentRoute; // Tambahkan parameter ini

  const OwnerDrawer({super.key, required this.currentRoute});

  @override
  State<OwnerDrawer> createState() => _OwnerDrawerState();
}

class _OwnerDrawerState extends State<OwnerDrawer> {
  User? user;

  @override
  void initState() {
    super.initState();
    _fetchUser();
  }

  Future<void> _fetchUser() async {
    final _user = await MainServices().getUser();
    setState(() {
      user = _user;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      child: Container(
        color: Colors.white,
        child: Column(
          children: [
            // Header Drawer
            Container(
              width: double.infinity,
              height: 280,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.cyan.shade400, Colors.cyan.shade700],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Stack(
                children: [
                  // Decorative circles background
                  Positioned(
                    top: -50,
                    right: -50,
                    child: Container(
                      width: 200,
                      height: 200,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withOpacity(0.1),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: -30,
                    left: -30,
                    child: Container(
                      width: 150,
                      height: 150,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withOpacity(0.08),
                      ),
                    ),
                  ),

                  // Content
                  Padding(
                    padding: EdgeInsets.fromLTRB(24, 60, 24, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Avatar with shadow
                        Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.2),
                                blurRadius: 12,
                                offset: Offset(0, 4),
                              ),
                            ],
                          ),
                          child: CircleAvatar(
                            radius: 40,
                            backgroundColor: Colors.white,
                            child: Icon(
                              Icons.person,
                              size: 45,
                              color: Colors.cyan.shade600,
                            ),
                          ),
                        ),

                        SizedBox(height: 20),

                        // Name and Role
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                user?.name.capitalize() ?? 'Owner',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  shadows: [
                                    Shadow(
                                      color: Colors.black.withOpacity(0.3),
                                      offset: Offset(0, 2),
                                      blurRadius: 4,
                                    ),
                                  ],
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),

                        SizedBox(height: 8),

                        // Role badge
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.25),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.verified_user,
                                size: 14,
                                color: Colors.white,
                              ),
                              SizedBox(width: 6),
                              Text(
                                user?.role.toUpperCase() ?? 'OWNER',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ],
                          ),
                        ),

                        SizedBox(height: 12),

                        // Email/Phone
                        Row(
                          children: [
                            Icon(
                              Icons.email_outlined,
                              size: 16,
                              color: Colors.white.withOpacity(0.9),
                            ),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                user?.email ??
                                    user?.noHp ??
                                    'owner@hailpostokocerdas.com',
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.9),
                                  fontSize: 14,
                                  fontWeight: FontWeight.w400,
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
                        MaterialPageRoute(builder: (_) => OwnerDashboard()),
                      );
                    },
                    isActive: widget.currentRoute == 'dashboard',
                  ),
                  Divider(height: 1, indent: 16, endIndent: 16),

                  _buildDrawerSection('MANAJEMEN OPERASIONAL'),
                  _buildDrawerItem(
                    icon: Icons.business,
                    title: 'Kelola Outlet',
                    color: Colors.cyan.shade800,
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (_) => ManajementOutlet()),
                        (Route<dynamic> route) {
                          return route
                              .isFirst; // Jika ingin benar-benar sampai ke akar paling bawah
                        },
                      );
                    },
                    isActive: widget.currentRoute == 'outlet',
                  ),
                  _buildDrawerItem(
                    icon: Icons.group,
                    title: 'Kelola Karyawan',
                    color: Colors.pink.shade800,
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (_) => ManajemenKaryawan()),
                        (Route<dynamic> route) {
                          return route
                              .isFirst; // Jika ingin benar-benar sampai ke akar paling bawah
                        },
                      );
                    },
                    isActive: widget.currentRoute == 'karyawan',
                  ),
                  _buildDrawerItem(
                    icon: Icons.card_travel,
                    title: 'Kelola Produk',
                    color: const Color.fromARGB(255, 20, 81, 173),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (_) => ObserveProduk()),
                        (Route<dynamic> route) {
                          return route
                              .isFirst; // Jika ingin benar-benar sampai ke akar paling bawah
                        },
                      );
                    },
                    isActive: widget.currentRoute == 'produk',
                  ),
                  _buildDrawerItem(
                    icon: Icons.schedule,
                    title: 'Kelola Jadwal',
                    color: const Color.fromARGB(255, 20, 155, 173),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (_) => ObserveJadwal()),
                        (Route<dynamic> route) {
                          return route
                              .isFirst; // Jika ingin benar-benar sampai ke akar paling bawah
                        },
                      );
                    },
                    isActive: widget.currentRoute == 'jadwal',
                  ),

                  // _buildDrawerItem(
                  //   icon: Icons.discount,
                  //   title: 'Kelola Promosi',
                  //   color: const Color.fromARGB(255, 11, 148, 27),
                  //   onTap: () {
                  //     Navigator.pop(context);
                  //     Navigator.pushAndRemoveUntil(
                  //       context,
                  //       MaterialPageRoute(builder: (_) => PromotionListPage()),
                  //       (route) => false,
                  //     );
                  //   },
                  //   isActive: widget.currentRoute == 'promosi',
                  // ),
                  // Divider(height: 1, indent: 16, endIndent: 16),
                  // _buildDrawerSection('MANAJEMEN BISNIS'),
                  // _buildDrawerItem(
                  //   icon: Icons.track_changes,
                  //   title: 'Sales Target',
                  //   color: Colors.cyan.shade800,
                  //   onTap: () {
                  //     Navigator.pop(context);
                  //     Navigator.pushAndRemoveUntil(
                  //       context,
                  //       MaterialPageRoute(
                  //         builder: (_) => SalesTargetListPage(),
                  //       ),
                  //       (route) => false,
                  //     );
                  //   },
                  //   isActive: widget.currentRoute == 'sales_target',
                  // ),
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
                        MaterialPageRoute(
                          builder: (_) => OwnerSalesReportPage(),
                        ),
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
                          builder: (_) => OwnerFinancialDashboardPage(),
                        ),
                        (Route<dynamic> route) {
                          return route
                              .isFirst; // Jika ingin benar-benar sampai ke akar paling bawah
                        },
                      );
                    },
                    isActive: widget.currentRoute == 'financial_report',
                  ),
                  _buildDrawerItem(
                    icon: Icons.work_rounded,
                    title: 'Shift Report',
                    color: Colors.cyan[900]!,
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                          builder: (_) => OwnerCashierSessionReportPage(),
                        ),
                        (Route<dynamic> route) {
                          return route
                              .isFirst; // Jika ingin benar-benar sampai ke akar paling bawah
                        },
                      );
                    },
                    isActive: widget.currentRoute == 'shift_report',
                  ),
                  _buildDrawerItem(
                    icon: Icons.receipt_long_outlined,
                    title: 'Expenses',
                    color: Colors.red[900]!,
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
                  _buildDrawerItem(
                    icon: Icons.percent,
                    title: 'Tax Report',
                    color: Colors.purple[900]!,
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (_) => TaxReportScreen()),
                        (Route<dynamic> route) {
                          return route
                              .isFirst; // Jika ingin benar-benar sampai ke akar paling bawah
                        },
                      );
                    },
                    isActive: widget.currentRoute == 'tax_report',
                  ),

                  // Divider(height: 1, indent: 16, endIndent: 16),
                  // _buildDrawerSection('MANAJEMEN GAJI'),
                  // _buildDrawerItem(
                  //   icon: Icons.assessment,
                  //   title: 'Penggajian',
                  //   color: Colors.cyan.shade800,
                  //   onTap: () {
                  //     Navigator.pop(context);
                  //     Navigator.push(
                  //       context,
                  //       MaterialPageRoute(builder: (_) => PayrollListPage()),
                  //     );
                  //   },
                  //   isActive: widget.currentRoute == 'payroll',
                  // ),
                  // _buildDrawerItem(
                  //   icon: Icons.assessment,
                  //   title: 'Overtime',
                  //   color: Colors.cyan.shade800,
                  //   onTap: () {
                  //     Navigator.pop(context);
                  //     Navigator.push(
                  //       context,
                  //       MaterialPageRoute(
                  //         builder: (_) => OvertimeMonitoringPage(),
                  //       ),
                  //     );
                  //   },
                  //   isActive: widget.currentRoute == 'overtime',
                  // ),
                  // _buildDrawerItem(
                  //   icon: Icons.assessment,
                  //   title: 'Komponen Gaji',
                  //   color: Colors.cyan.shade800,
                  //   onTap: () {
                  //     Navigator.pop(context);
                  //     Navigator.push(
                  //       context,
                  //       MaterialPageRoute(
                  //         builder: (_) => SalaryComponentListPage(),
                  //       ),
                  //     );
                  //   },
                  //   isActive: widget.currentRoute == 'salary_component',
                  // ),
                  Divider(height: 1, indent: 16, endIndent: 16),
                  _buildDrawerSection('MANAJEMEN ASSET'),
                  _buildDrawerItem(
                    icon: Icons.assessment,
                    title: 'Fixed Asset',
                    color: Colors.cyan.shade800,
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                          builder: (_) => FixedAssetListScreen(),
                        ),
                        (Route<dynamic> route) {
                          return route
                              .isFirst; // Jika ingin benar-benar sampai ke akar paling bawah
                        },
                      );
                    },
                    isActive: widget.currentRoute == 'fixed_asset',
                  ),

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
                    isActive: widget.currentRoute == 'settings',
                  ),
                  // _buildDrawerItem(
                  //   icon: Icons.help_outline,
                  //   title: 'Bantuan',
                  //   onTap: () {},
                  //   isActive: widget.currentRoute == 'help',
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
