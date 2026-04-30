import 'package:flutter/material.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:pos/models/Outlet.dart';
import 'package:pos/models/User.dart';
import 'package:pos/pages/common_widgets/inventory_shrinkage/inventory_shrinkage_list_page.dart';
import 'package:pos/pages/common_widgets/pengaturan/pengaturan.dart';
import 'package:pos/pages/common_widgets/pos/pos.dart';
import 'package:pos/pages/common_widgets/schedules/my_schedule.dart';
import 'package:pos/pages/karyawan/screens/karyawan_dashboard.dart';
import 'package:pos/pages/common_widgets/shift_swap/my_shift_swaps.dart';
import 'package:pos/pages/karyawan/screens/transaction/cashier_transaction_report_page.dart';
import 'package:pos/services/services.dart';
import 'package:pos/utils/capitalize.dart';
import 'package:pos/utils/logout.dart';

class KaryawanDrawer extends StatefulWidget {
  final String currentRoute; // Tambahkan parameter ini

  const KaryawanDrawer({super.key, required this.currentRoute});

  @override
  State<KaryawanDrawer> createState() => _KaryawanDrawerState();
}

class _KaryawanDrawerState extends State<KaryawanDrawer> {
  final MainServices services = MainServices();

  User? user;
  Outlet? outlet;
  String? makeToMethod;

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  Future<void> _initializeData() async {
    String? _makeToMethod = await services.getMakeToMethod();
    final _user = await services.getUser();
    final _outlet = await services.getOutlet();

    setState(() {
      user = _user;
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
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.cyan.shade400, Colors.cyan.shade700],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Stack(
                children: [
                  // Decorative pattern background
                  Positioned(
                    top: -80,
                    right: -80,
                    child: Container(
                      width: 250,
                      height: 250,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withOpacity(0.08),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 40,
                    right: 20,
                    child: Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withOpacity(0.06),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: -40,
                    left: -40,
                    child: Container(
                      width: 180,
                      height: 180,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withOpacity(0.07),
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
                        // Avatar with glow effect
                        Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.white.withOpacity(0.3),
                                blurRadius: 20,
                                spreadRadius: 2,
                              ),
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

                        SizedBox(height: 24),

                        // Name with shadow
                        Text(
                          user?.name.capitalize() ?? 'Karyawan',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                            shadows: [
                              Shadow(
                                color: Colors.black.withOpacity(0.3),
                                offset: Offset(0, 2),
                                blurRadius: 6,
                              ),
                            ],
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),

                        SizedBox(height: 4),

                        // Outlet Name
                        Text(
                          outlet?.outletName.capitalize() ?? "Outlet Name",
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.85),
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.8,
                          ),
                        ),
                        // Email/Phone with icon
                        Expanded(
                          child: Text(
                            user?.email ??
                                user?.noHp ??
                                'karyawan@hailpostokopintar.com',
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
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (_) => KaryawanDashboard()),
                        (route) => false,
                      );
                    },
                    isActive: widget.currentRoute == 'dashboard',
                  ),

                  Divider(height: 1, indent: 16, endIndent: 16),
                  _buildDrawerSection('POS'),
                  _buildDrawerItem(
                    icon: MdiIcons.cashRegister,
                    title: 'Kasir',
                    // color: Colors.cyan.shade800,
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => Pos()),
                      );
                    },
                    isActive: widget.currentRoute == 'pos',
                  ),

                  Divider(height: 1, indent: 16, endIndent: 16),
                  _buildDrawerSection('JADWAL'),
                  _buildDrawerItem(
                    icon: Icons.schedule,
                    title: 'Jadwal Saya',
                    // color: Colors.green.shade700,
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (_) => MySchedulePage()),
                        (Route<dynamic> route) {
                          return route
                              .isFirst; // Jika ingin benar-benar sampai ke akar paling bawah
                        },
                      );
                    },
                    isActive: widget.currentRoute == 'my_schedule',
                  ),
                  _buildDrawerItem(
                    icon: Icons.swap_horiz_rounded,
                    title: 'Daftar Pertukaran Shift',
                    // color: Colors.green.shade700,
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (_) => MyShiftSwapsPage()),
                        (Route<dynamic> route) {
                          return route
                              .isFirst; // Jika ingin benar-benar sampai ke akar paling bawah
                        },
                      );
                    },
                    isActive: widget.currentRoute == 'shift_swap',
                  ),

                  Divider(height: 1, indent: 16, endIndent: 16),
                  _buildDrawerSection('REPORT'),
                  _buildDrawerItem(
                    icon: Icons.history,
                    title: 'Riwayat Transaksi',
                    // color: Colors.grey.shade800,
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                          builder: (_) => CashierTransactionReportPage(),
                        ),
                        (Route<dynamic> route) {
                          return route
                              .isFirst; // Jika ingin benar-benar sampai ke akar paling bawah
                        },
                      );
                    },
                    isActive: widget.currentRoute == 'transaction',
                  ),
                  _buildDrawerItem(
                    icon: Icons.trending_down,
                    title: 'Penyusutan',
                    // color: Colors.red.shade800,
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                          builder: (_) => InventoryShrinkageListPage(),
                        ),
                        (Route<dynamic> route) {
                          return route
                              .isFirst; // Jika ingin benar-benar sampai ke akar paling bawah
                        },
                      );
                    },
                    isActive: widget.currentRoute == 'penyusutan',
                  ),

                  // _buildDrawerItem(
                  //   icon: Icons.receipt_long,
                  //   title: 'Slip Gaji',
                  //   // color: Colors.red.shade800,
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
                  //   icon: Icons.receipt_long,
                  //   title: 'Request Overtime',
                  //   // color: Colors.red.shade800,
                  //   onTap: () {
                  //     Navigator.pop(context);
                  //     Navigator.push(
                  //       context,
                  //       MaterialPageRoute(builder: (_) => OvertimeListPage()),
                  //     );
                  //   },
                  //   isActive: widget.currentRoute == 'overtime',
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
                    isActive: widget.currentRoute == 'pengaturan',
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
          fontSize: 10,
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
