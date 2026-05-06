import 'dart:async';
import 'package:flutter/material.dart';
import 'package:pos/pages/karyawan/home/homepage_karyawan.dart';
import 'package:pos/pages/manajer/home/homepage_manager.dart';
import 'package:pos/services/services.dart';
import 'package:pos/services/sync_services.dart';
import 'package:pos/services/user_outlet_role_services.dart';
import 'package:pos/utils/secure_storage.dart';
import 'package:pos/utils/logout.dart';
import 'package:pos/utils/showdialog.dart';
import 'dart:convert';
import 'package:pos/models/Outlet.dart';
import 'package:pos/models/User.dart';
import 'package:pos/models/UserOutletRole.dart';

class ChooseOutletPage extends StatefulWidget {
  const ChooseOutletPage({Key? key}) : super(key: key);

  @override
  State<ChooseOutletPage> createState() => _ChooseOutletPageState();
}

class _ChooseOutletPageState extends State<ChooseOutletPage> {
  final UserOutletRoleService userOutletRoleService = UserOutletRoleService();

  List<UserOutletRole> _availableOutlets = [];
  bool isLoading = true;

  int _logoutCountdown = 3;
  Timer? _logoutTimer;

  @override
  void initState() {
    super.initState();

    _initialize();
  }

  void _initialize() async {
    final outlet = await MainServices().getOutlet();

    if (outlet != null) {
      String? _user = await storage.read(key: '_user');
      User? user = User.fromJson(json.decode(_user!));

      if (user.role == "manager") {
        // Navigasi ke halaman dashboard staf
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => HomePageManager()),
          (route) => false,
        );
      } else {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => HomePageKaryawan()),
          (route) => false,
        );
      }
    } else {
      _fetchUserOutlets();
    }
  }

  Future<void> _fetchUserOutlets() async {
    String? _user = await storage.read(key: '_user');

    if (_user != null) {
      final userJson = User.fromJson(jsonDecode(_user));

      final result = await userOutletRoleService.getUserOutletRoleByUser(
        userJson.id,
      );

      if (mounted)
        setState(() {
          _availableOutlets = result;
          isLoading = false;
        });

      // cek apakah data user outlet role (outlet dengan user ini) hanya satu outlet
      if (_availableOutlets.length == 1) {
        // jika iya, maka langsung buat otomatis ter select
        _selectOutlet(_availableOutlets[0].outlet, _availableOutlets[0]);
      }

      // 🚨 JIKA KOSONG → MULAI COUNTDOWN LOGOUT
      if (_availableOutlets.isEmpty) {
        _startAutoLogoutCountdown();
      }
    }
  }

  void _startAutoLogoutCountdown() {
    _logoutTimer?.cancel();

    _logoutTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      if (_logoutCountdown == 0) {
        timer.cancel();
        confirmLogout(context, isUnauthorized: true);
      } else {
        setState(() {
          _logoutCountdown--;
        });
      }
    });
  }

  Future<void> _selectOutlet(
    Outlet outlet,
    UserOutletRole userOutletRole,
  ) async {
    // Simpan ID outlet yang dipilih ke penyimpanan lokal
    await storage.write(key: '_outlet', value: jsonEncode(outlet.toJson()));

    if (!mounted) return; // Penting: cek mounted sebelum navigasi

    String? _user = await storage.read(key: '_user');
    User? user = User.fromJson(json.decode(_user!));

    SyncServices().syncOutletLogoToLocal(outlet);

    // Tidak di-await agar tidak delay navigasi
    SyncServices().processPendingRequests();

    if (user.role == "manager") {
      // Navigasi ke halaman dashboard staf
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => HomePageManager()),
      );
    } else {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => HomePageKaryawan()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: LayoutBuilder(
        builder: (context, constraints) {
          // Determine device type based on width
          final isDesktop = constraints.maxWidth > 1024;
          final isTablet =
              constraints.maxWidth > 600 && constraints.maxWidth <= 1024;
          final isMobile = constraints.maxWidth <= 600;

          return CustomScrollView(
            slivers: [
              // Professional App Bar dengan gradient - responsive
              SliverAppBar(
                expandedHeight: isDesktop ? 250 : (isTablet ? 220 : 200),
                floating: false,
                pinned: true,
                automaticallyImplyLeading: false,
                flexibleSpace: FlexibleSpaceBar(
                  background: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFF00BCD4), Color(0xFF0097A7)],
                      ),
                    ),
                    child: SafeArea(
                      child: Padding(
                        padding: EdgeInsets.all(
                          isDesktop ? 40.0 : (isTablet ? 32.0 : 24.0),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Icon(
                              Icons.store_rounded,
                              color: Colors.white,
                              size: isDesktop ? 56 : (isTablet ? 48 : 40),
                            ),
                            SizedBox(height: isDesktop ? 20 : 16),
                            Text(
                              'Pilih Outlet',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: isDesktop ? 36 : (isTablet ? 32 : 28),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Pilih outlet untuk memulai aktivitas Anda',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: isDesktop ? 18 : (isTablet ? 17 : 16),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                backgroundColor: const Color(0xFF00BCD4),
                elevation: 0,
              ),

              // Content Area - Responsive
              SliverToBoxAdapter(
                child: Center(
                  child: Container(
                    constraints: BoxConstraints(
                      maxWidth: isDesktop ? 1200 : double.infinity,
                    ),
                    decoration: const BoxDecoration(color: Colors.white),
                    child:
                        isLoading
                            ? SizedBox(
                              height: 400,
                              child: Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    CircularProgressIndicator(
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        Color(0xFF00BCD4),
                                      ),
                                      strokeWidth: isDesktop ? 4 : 3,
                                    ),
                                    const SizedBox(height: 16),
                                    Text(
                                      'Memuat outlet...',
                                      style: TextStyle(
                                        color: Colors.grey,
                                        fontSize: isDesktop ? 18 : 16,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                            : _availableOutlets.isEmpty
                            ? _buildEmptyState(isDesktop, isTablet, isMobile)
                            : _buildOutletList(isDesktop, isTablet, isMobile),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildEmptyState(bool isDesktop, bool isTablet, bool isMobile) {
    return SingleChildScrollView(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: MediaQuery.of(context).size.height / 2,
        ),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: isDesktop ? 48.0 : (isTablet ? 40.0 : 24.0),
            vertical: isDesktop ? 48.0 : (isTablet ? 40.0 : 32.0),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: EdgeInsets.all(isDesktop ? 32 : (isTablet ? 28 : 24)),
                decoration: BoxDecoration(
                  color: const Color(0xFF00BCD4).withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.store_outlined,
                  size: isDesktop ? 80 : (isTablet ? 72 : 64),
                  color: Color(0xFF00BCD4),
                ),
              ),
              SizedBox(height: isDesktop ? 32 : 24),
              Text(
                'Tidak Ada Outlet',
                style: TextStyle(
                  fontSize: isDesktop ? 28 : (isTablet ? 24 : 22),
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF333333),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Text(
                  'Tidak ada outlet yang tersedia untuk Anda saat ini.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: isDesktop ? 18 : (isTablet ? 17 : 16),
                    color: Colors.grey,
                    height: 1.5,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Text(
                  'Anda tidak memiliki akses ke outlet manapun saat ini, sesi anda telah berakhir, silahkan logout, lalu login kembali.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: isDesktop ? 18 : (isTablet ? 17 : 16),
                    color: Colors.grey,
                    height: 1.5,
                  ),
                ),
              ),
              SizedBox(height: isDesktop ? 40 : 32),

              // Modern button layout - Responsive
              if (isDesktop || isTablet)
                // Horizontal layout for desktop/tablet
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: isDesktop ? 24 : 16,
                  runSpacing: 16,
                  children: [
                    // _buildActionButton(
                    //   icon: Icons.refresh_rounded,
                    //   label: 'Refresh',
                    //   onPressed: () {
                    //     setState(() {
                    //       isLoading = true;
                    //     });
                    //     _fetchUserOutlets();
                    //   },
                    //   isPrimary: true,
                    //   isDesktop: isDesktop,
                    //   isTablet: isTablet,
                    // ),
                    _buildActionButton(
                      icon: Icons.logout_rounded,
                      label: 'Logout',
                      onPressed: () {
                        confirmLogout(context, isUnauthorized: true);
                      },
                      isPrimary: false,
                      isDesktop: isDesktop,
                      isTablet: isTablet,
                    ),
                  ],
                )
              else
                // Vertical layout for mobile
                Column(
                  children: [
                    // _buildActionButton(
                    //   icon: Icons.refresh_rounded,
                    //   label: 'Refresh',
                    //   onPressed: () {
                    //     setState(() {
                    //       isLoading = true;
                    //     });
                    //     _fetchUserOutlets();
                    //   },
                    //   isPrimary: true,
                    //   isDesktop: false,
                    //   isTablet: false,
                    //   fullWidth: true,
                    // ),
                    // const SizedBox(height: 12),
                    _buildActionButton(
                      icon: Icons.logout_rounded,
                      label: 'Logout',
                      onPressed: () {
                        confirmLogout(context);
                      },
                      isPrimary: false,
                      isDesktop: false,
                      isTablet: false,
                      fullWidth: true,
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
    required bool isPrimary,
    required bool isDesktop,
    required bool isTablet,
    bool fullWidth = false,
  }) {
    final buttonWidth =
        fullWidth
            ? double.infinity
            : (isDesktop ? 180.0 : (isTablet ? 160.0 : null));

    return SizedBox(
      width: buttonWidth,
      height: 50,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor:
              isPrimary ? const Color(0xFF00BCD4) : Colors.red[700],
          foregroundColor: Colors.white,
          padding: EdgeInsets.symmetric(
            horizontal: isDesktop ? 32 : (isTablet ? 28 : 24),
            vertical: isDesktop ? 18 : (isTablet ? 16 : 14),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 2,
          shadowColor: (isPrimary ? const Color(0xFF00BCD4) : Colors.red[700])
              ?.withOpacity(0.3),
        ),
        child: Row(
          mainAxisSize: fullWidth ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: isDesktop ? 22 : 20),
            SizedBox(width: isDesktop ? 12 : 10),
            Text(
              label,
              style: TextStyle(
                fontSize: isDesktop ? 17 : (isTablet ? 16 : 15),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOutletList(bool isDesktop, bool isTablet, bool isMobile) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Padding(
          padding: EdgeInsets.all(isDesktop ? 40.0 : (isTablet ? 32.0 : 20.0)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: isDesktop ? 24 : 16),
              Text(
                'Outlet Tersedia (${_availableOutlets.length})',
                style: TextStyle(
                  fontSize: isDesktop ? 22 : (isTablet ? 20 : 18),
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF333333),
                ),
              ),
              SizedBox(height: isDesktop ? 24 : 16),

              // Grid layout for desktop/tablet, list for mobile
              if (isDesktop || isTablet)
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: isDesktop ? 3 : 2,
                    crossAxisSpacing: isDesktop ? 24 : 16,
                    mainAxisSpacing: isDesktop ? 24 : 16,
                    childAspectRatio: isDesktop ? 1.1 : 1.0,
                  ),
                  itemCount: _availableOutlets.length,
                  itemBuilder: (context, index) {
                    final userOutlet = _availableOutlets[index];
                    return _buildOutletCard(
                      userOutlet,
                      isDesktop,
                      isTablet,
                      isMobile,
                    );
                  },
                )
              else
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _availableOutlets.length,
                  separatorBuilder:
                      (context, index) => const SizedBox(height: 16),
                  itemBuilder: (context, index) {
                    final userOutlet = _availableOutlets[index];
                    return _buildOutletCard(
                      userOutlet,
                      isDesktop,
                      isTablet,
                      isMobile,
                    );
                  },
                ),
              SizedBox(height: isDesktop ? 48 : 32),
            ],
          ),
        );
      },
    );
  }

  Widget _buildOutletCard(
    UserOutletRole userOutlet,
    bool isDesktop,
    bool isTablet,
    bool isMobile,
  ) {
    return LayoutBuilder(
      builder: (context, cardConstraints) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 20,
                offset: const Offset(0, 4),
              ),
            ],
            border: Border.all(color: Colors.grey.withOpacity(0.1), width: 1),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () async {
                final result = await confirmDialog(
                  context,
                  "Konfirmasi",
                  "Apakah anda memilih ${userOutlet.outlet.outletName}",
                );

                print("result : ${result}");

                if (result) _selectOutlet(userOutlet.outlet, userOutlet);
              },
              child: Padding(
                padding: EdgeInsets.all(
                  isDesktop ? 20.0 : (isTablet ? 16.0 : 16.0),
                ),
                child:
                    isMobile
                        ? _buildMobileCardLayout(
                          userOutlet,
                          isDesktop,
                          isTablet,
                        )
                        : _buildDesktopCardLayout(
                          userOutlet,
                          isDesktop,
                          isTablet,
                        ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildMobileCardLayout(
    UserOutletRole userOutlet,
    bool isDesktop,
    bool isTablet,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Icon Container
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF00BCD4), Color(0xFF0097A7)],
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(
            Icons.storefront_rounded,
            color: Colors.white,
            size: 26,
          ),
        ),
        const SizedBox(width: 12),

        // Outlet Info
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                userOutlet.outlet.outletName,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF333333),
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.location_on_outlined,
                    size: 14,
                    color: Colors.grey[600],
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      userOutlet.outlet.streetAddress ?? "-",
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey[600],
                        height: 1.3,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),

        // Arrow Icon
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: const Color(0xFF00BCD4).withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(
            Icons.arrow_forward_ios_rounded,
            size: 14,
            color: Color(0xFF00BCD4),
          ),
        ),
      ],
    );
  }

  Widget _buildDesktopCardLayout(
    UserOutletRole userOutlet,
    bool isDesktop,
    bool isTablet,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      mainAxisSize: MainAxisSize.min,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Icon Container
            Container(
              width: isDesktop ? 64 : 56,
              height: isDesktop ? 64 : 56,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF00BCD4), Color(0xFF0097A7)],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.storefront_rounded,
                color: Colors.white,
                size: isDesktop ? 32 : 28,
              ),
            ),
            SizedBox(height: isDesktop ? 16 : 12),

            // Outlet Name
            Text(
              userOutlet.outlet.outletName,
              style: TextStyle(
                fontSize: isDesktop ? 18 : 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF333333),
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),

        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(height: isDesktop ? 12 : 8),
            // Address
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.location_on_outlined,
                  size: isDesktop ? 16 : 14,
                  color: Colors.grey[600],
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    userOutlet.outlet.streetAddress ?? "-",
                    style: TextStyle(
                      fontSize: isDesktop ? 14 : 13,
                      color: Colors.grey[600],
                      height: 1.4,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            SizedBox(height: isDesktop ? 12 : 8),

            // Arrow indicator
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Container(
                  padding: EdgeInsets.all(isDesktop ? 8 : 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF00BCD4).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.arrow_forward_rounded,
                    size: isDesktop ? 18 : 16,
                    color: Color(0xFF00BCD4),
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
