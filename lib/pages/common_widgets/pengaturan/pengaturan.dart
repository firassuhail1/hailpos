import 'package:flutter/material.dart';
import 'package:pos/pages/common_widgets/pengaturan/change_password.dart';
import 'package:pos/pages/common_widgets/pengaturan/edit_profile.dart';
import 'package:pos/pages/common_widgets/pengaturan/payment_settings.dart';
import 'package:pos/services/services.dart';
import 'package:pos/models/User.dart';
import 'package:pos/utils/capitalize.dart';
import 'package:pos/widgets/pengaturan/pengaturan_pajak/pengaturan_pajak.dart';
import 'package:pos/widgets/pengaturan/pengaturan_printer.dart';
import 'package:pos/widgets/pengaturan/pengaturan_struk.dart';
import 'package:pos/widgets/pengaturan/pengaturan_transaksi/pengaturan_transaksi.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({Key? key}) : super(key: key);

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  User? user;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    try {
      final _user = await MainServices().getUser();
      setState(() {
        user = _user;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        title: Text(
          'Pengaturan',
          style: TextStyle(
            color: Colors.grey[800],
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body:
          isLoading
              ? Center(child: CircularProgressIndicator(color: Colors.cyan))
              : SingleChildScrollView(
                child: Column(
                  children: [
                    // Profile Header
                    _buildProfileHeader(),

                    SizedBox(height: 16),

                    // Account Settings Section
                    _buildSectionTitle('Akun'),
                    _buildSettingsCard([
                      _buildSettingsItem(
                        icon: Icons.person_outline,
                        title: 'Edit Profil',
                        subtitle: 'Ubah nama dan informasi profil',
                        onTap: () async {
                          final result = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => EditProfilePage(),
                            ),
                          );

                          if (result) {
                            _loadUserData();
                          }
                        },
                      ),
                      Divider(height: 1, indent: 56),
                      _buildSettingsItem(
                        icon: Icons.lock_outline,
                        title: 'Ganti Password',
                        subtitle: 'Ubah password akun Anda',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ChangePasswordPage(),
                            ),
                          );
                        },
                      ),
                      if (user?.role == 'manager' || user?.role == "owner") ...[
                        Divider(height: 1, indent: 56),
                        _buildSettingsItem(
                          icon: Icons.payment,
                          title: 'Pengaturan Pembayaran',
                          subtitle: 'Ubah pengaturan pembayaran anda',
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => PaymentSettingsPage(),
                              ),
                            );
                          },
                        ),
                      ],
                      if (user?.role == 'manager' || user?.role == "owner") ...[
                        Divider(height: 1, indent: 56),
                        _buildSettingsItem(
                          icon: Icons.percent,
                          title: 'Pengaturan Pajak',
                          subtitle: 'Ubah pengaturan pajak anda',
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => TaxListPage()),
                            );
                          },
                        ),
                      ],
                      if (user?.role == 'manager' || user?.role == "owner") ...[
                        Divider(height: 1, indent: 56),
                        _buildSettingsItem(
                          icon: Icons.handshake,
                          title: 'Pengaturan Transaksi',
                          subtitle: 'Ubah pengaturan pajak anda',
                          onTap: () async {
                            final outlet = await MainServices().getOutlet();

                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder:
                                    (_) => TransactionSettingsPage(
                                      outletId: outlet!.id,
                                      outletName: outlet.outletName,
                                    ),
                              ),
                            );
                          },
                        ),
                      ],
                      Divider(height: 1, indent: 56),
                      _buildSettingsItem(
                        icon: Icons.print,
                        title: 'Pengaturan Printer',
                        subtitle: 'Ubah pengaturan printer anda',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => PengaturanPrinter(),
                            ),
                          );
                        },
                      ),
                      Divider(height: 1, indent: 56),
                      _buildSettingsItem(
                        icon: Icons.receipt,
                        title: 'Pengaturan Struk',
                        subtitle: 'Ubah pengaturan printer anda',
                        onTap: () async {
                          final outlet = await MainServices().getOutlet();

                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => PengaturanStruk(outlet: outlet!),
                            ),
                          );
                        },
                      ),
                    ]),

                    SizedBox(height: 16),

                    // App Settings Section
                    // _buildSectionTitle('Aplikasi'),
                    // _buildSettingsCard([
                    //   // _buildSettingsItem(
                    //   //   icon: Icons.notifications_outlined,
                    //   //   title: 'Notifikasi',
                    //   //   subtitle: 'Kelola notifikasi aplikasi',
                    //   //   trailing: Switch(
                    //   //     value: true,
                    //   //     onChanged: (value) {
                    //   //       // TODO: Implement notification toggle
                    //   //     },
                    //   //     activeColor: Colors.cyan,
                    //   //   ),
                    //   // ),
                    //   // Divider(height: 1, indent: 56),
                    //   // _buildSettingsItem(
                    //   //   icon: Icons.language_outlined,
                    //   //   title: 'Bahasa',
                    //   //   subtitle: 'Indonesia',
                    //   //   onTap: () {
                    //   //     // TODO: Implement language selection
                    //   //   },
                    //   // ),
                    // ]),
                    SizedBox(height: 16),

                    // Info Section
                    _buildSectionTitle('Informasi'),
                    _buildSettingsCard([
                      _buildSettingsItem(
                        icon: Icons.info_outline,
                        title: 'Tentang Aplikasi',
                        subtitle: 'Versi 1.0.0',
                        onTap: () => _showAboutDialog(),
                      ),
                      // Divider(height: 1, indent: 56),
                      // _buildSettingsItem(
                      //   icon: Icons.privacy_tip_outlined,
                      //   title: 'Kebijakan Privasi',
                      //   subtitle: 'Baca kebijakan privasi kami',
                      //   onTap: () {
                      //     // TODO: Open privacy policy
                      //   },
                      // ),
                    ]),

                    SizedBox(height: 32),
                  ],
                ),
              ),
    );
  }

  Widget _buildProfileHeader() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(24),
      color: Colors.white,
      child: Column(
        children: [
          Stack(
            children: [
              CircleAvatar(
                radius: 50,
                backgroundColor: Colors.cyan.shade100,
                child: Text(
                  (user?.name ?? 'K')[0].toUpperCase(),
                  style: TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                    color: Colors.cyan.shade700,
                  ),
                ),
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  padding: EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.cyan,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: Icon(Icons.edit, size: 16, color: Colors.white),
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          Text(
            user?.name.capitalize() ?? 'Karyawan',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.grey[800],
            ),
          ),
          SizedBox(height: 4),
          Text(
            user?.email ?? 'Email tidak tersedia',
            style: TextStyle(fontSize: 14, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: EdgeInsets.fromLTRB(24, 8, 24, 8),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          title.toUpperCase(),
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: Colors.grey[600],
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }

  Widget _buildSettingsCard(List<Widget> children) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }

  Widget _buildSettingsItem({
    required IconData icon,
    required String title,
    String? subtitle,
    VoidCallback? onTap,
    Widget? trailing,
  }) {
    return ListTile(
      leading: Container(
        padding: EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.cyan.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: Colors.cyan, size: 24),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w500,
          color: Colors.grey[800],
        ),
      ),
      subtitle:
          subtitle != null
              ? Text(
                subtitle,
                style: TextStyle(fontSize: 13, color: Colors.grey[600]),
              )
              : null,
      trailing:
          trailing ??
          (onTap != null
              ? Icon(Icons.chevron_right, color: Colors.grey[400])
              : null),
      onTap: onTap,
      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    );
  }

  // About Dialog
  void _showAboutDialog() {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: Column(
              children: [
                Icon(Icons.store, size: 60, color: Colors.cyan),
                SizedBox(height: 12),
                Text('Hailpos'),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Versi 1.0.0',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 8),
                Text(
                  'Aplikasi Point of Sale untuk membantu mengelola toko Anda dengan lebih mudah dan efisien.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey[600]),
                ),
                SizedBox(height: 16),
                Text(
                  '© 2025 Hailpos Toko Pintar',
                  style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('Tutup'),
              ),
            ],
          ),
    );
  }
}
