import 'package:flutter/material.dart';
import 'package:pos/models/Outlet.dart';
import 'package:pos/pages/owner/screens/beranda/manajemen_outlet/detail_outlet.dart';
import 'package:pos/pages/owner/screens/beranda/manajemen_outlet/outlet_form.dart';
import 'package:pos/pages/owner/screens/drawer/owner_drawer.dart';
import 'package:pos/services/outlet_services.dart';
import 'package:pos/utils/flushbar.dart';

class ManajementOutlet extends StatefulWidget {
  const ManajementOutlet({super.key});

  @override
  State<ManajementOutlet> createState() => _ManajementOutletState();
}

class _ManajementOutletState extends State<ManajementOutlet> {
  final OutletService outlet_services = OutletService();

  List<Outlet> outlets = [];
  String searchQuery = '';
  bool isLoading = false;

  // Cyan Color Scheme
  static const Color primaryCyan = Color(0xFF00BCD4);
  static const Color darkCyan = Color(0xFF0097A7);
  static const Color backgroundCyan = Color(0xFFE0F7FA);

  // Breakpoints untuk responsiveness
  // static const double mobileBreakpoint = 600;
  static const double tabletBreakpoint = 900;
  static const double desktopBreakpoint = 1200;

  @override
  void initState() {
    super.initState();
    _loadOutlets();
  }

  bool _isDesktop(BuildContext context) {
    return MediaQuery.of(context).size.width >= desktopBreakpoint;
  }

  bool _isTablet(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return width >= tabletBreakpoint && width < desktopBreakpoint;
  }

  // bool _isMobile(BuildContext context) {
  //   return MediaQuery.of(context).size.width < mobileBreakpoint;
  // }

  int _getCrossAxisCount(BuildContext context) {
    if (_isDesktop(context)) return 3;
    if (_isTablet(context)) return 2;
    return 1;
  }

  void _loadOutlets() async {
    setState(() {
      isLoading = true;
    });

    final result = await outlet_services.getAllOutlets();

    setState(() {
      outlets = result.toList();
      isLoading = false;
    });
  }

  List<Outlet> get filteredOutlets {
    if (searchQuery.isEmpty) return outlets;
    return outlets
        .where(
          (outlet) =>
              outlet.outletName.toLowerCase().contains(
                searchQuery.toLowerCase(),
              ) ||
              (outlet.streetAddress ?? '').toLowerCase().contains(
                searchQuery.toLowerCase(),
              ),
        )
        .toList();
  }

  void _showOutletDialog({Outlet? outlet}) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder:
            (_) => OutletForm(
              outlet: outlet,
              onSave: (savedOutlet) async {
                if (outlet == null) {
                  final result = await outlet_services.addOutlet(savedOutlet);

                  if (result) {
                    await flushbar(
                      context,
                      "Berhasil Menambahkan Outlet",
                      Color(0xFF10B981),
                      Icons.check_circle,
                    );
                    if (mounted) Navigator.pop(context);
                  } else {
                    flushbar(
                      context,
                      "Gagal Menambahkan Outlet",
                      Colors.red.shade600,
                      Icons.warning,
                    );
                  }
                } else {
                  try {
                    final result = await OutletService().updateOutlet(
                      savedOutlet,
                    );

                    if (result && mounted) {
                      await flushbar(
                        context,
                        "Outlet berhasil diperbarui",
                        Color(0xFF10B981),
                        Icons.check_circle,
                      );

                      Navigator.pop(context, savedOutlet);
                      _loadOutlets();
                    } else if (mounted) {
                      await flushbar(
                        context,
                        "Gagal memperbarui outlet",
                        Colors.red.shade600,
                        Icons.warning,
                      );
                    }
                  } catch (e) {
                    if (mounted) {
                      await flushbar(
                        context,
                        "Gagal memperbarui outlet: ${e.toString()}",
                        Colors.red.shade600,
                        Icons.warning,
                      );
                    }
                  } finally {
                    if (mounted) {
                      setState(() => isLoading = false);
                    }
                  }
                }
              },
            ),
      ),
    );
  }

  void _deleteOutlet(Outlet outlet) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              Icon(Icons.warning_rounded, color: Colors.red, size: 28),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Konfirmasi Hapus',
                  style: TextStyle(
                    color: Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Apakah Anda yakin ingin menghapus outlet ini?',
                style: TextStyle(fontSize: 16),
              ),
              SizedBox(height: 12),
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Nama: ${outlet.outletName}',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    if (outlet.streetAddress != null) ...[
                      SizedBox(height: 4),
                      Text('Alamat: ${outlet.streetAddress}'),
                    ],
                  ],
                ),
              ),
              SizedBox(height: 12),
              Text(
                'Tindakan ini tidak dapat dibatalkan.',
                style: TextStyle(
                  color: Colors.red,
                  fontSize: 12,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Batal', style: TextStyle(color: Colors.grey[700])),
            ),
            ElevatedButton(
              onPressed: () {
                OutletService.deleteOutlet(outlet.id);
                setState(() {
                  _loadOutlets();
                });
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Row(
                      children: [
                        Icon(Icons.check_circle, color: Colors.white),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Outlet "${outlet.outletName}" berhasil dihapus',
                          ),
                        ),
                      ],
                    ),
                    backgroundColor: Colors.green[600],
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    margin: EdgeInsets.all(16),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text('Hapus'),
            ),
          ],
        );
      },
    );
  }

  // void _switchOutlet(Outlet outlet) {
  //   showDialog(
  //     context: context,
  //     builder:
  //         (context) => AlertDialog(
  //           shape: RoundedRectangleBorder(
  //             borderRadius: BorderRadius.circular(16),
  //           ),
  //           title: Row(
  //             children: [
  //               Icon(Icons.swap_horiz_rounded, color: primaryCyan, size: 28),
  //               SizedBox(width: 12),
  //               Expanded(
  //                 child: Text(
  //                   'Konfirmasi Kelola',
  //                   style: TextStyle(
  //                     color: darkCyan,
  //                     fontWeight: FontWeight.bold,
  //                   ),
  //                 ),
  //               ),
  //             ],
  //           ),
  //           content: Column(
  //             mainAxisSize: MainAxisSize.min,
  //             crossAxisAlignment: CrossAxisAlignment.start,
  //             children: [
  //               Text(
  //                 'Apakah Anda yakin ingin mengubah akses ke outlet ini?',
  //                 style: TextStyle(fontSize: 16),
  //               ),
  //               SizedBox(height: 12),
  //               Container(
  //                 padding: EdgeInsets.all(12),
  //                 decoration: BoxDecoration(
  //                   color: backgroundCyan,
  //                   borderRadius: BorderRadius.circular(8),
  //                 ),
  //                 child: Row(
  //                   children: [
  //                     Icon(Icons.store_rounded, color: primaryCyan, size: 24),
  //                     SizedBox(width: 12),
  //                     Expanded(
  //                       child: Text(
  //                         outlet.outletName,
  //                         style: TextStyle(
  //                           fontWeight: FontWeight.w600,
  //                           color: darkCyan,
  //                         ),
  //                       ),
  //                     ),
  //                   ],
  //                 ),
  //               ),
  //             ],
  //           ),
  //           actions: [
  //             TextButton(
  //               onPressed: () => Navigator.pop(context),
  //               child: Text('Batal', style: TextStyle(color: Colors.grey[700])),
  //             ),
  //             ElevatedButton(
  //               onPressed: () async {
  //                 await storage.write(
  //                   key: '_outlet',
  //                   value: jsonEncode(outlet.toJson()),
  //                 );

  //                 Navigator.pop(context);
  //                 Navigator.of(context).pushAndRemoveUntil(
  //                   MaterialPageRoute(builder: (_) => AuthWrapper()),
  //                   (route) => false,
  //                 );
  //               },
  //               style: ElevatedButton.styleFrom(
  //                 backgroundColor: primaryCyan,
  //                 foregroundColor: Colors.white,
  //                 shape: RoundedRectangleBorder(
  //                   borderRadius: BorderRadius.circular(8),
  //                 ),
  //               ),
  //               child: Text('Lanjutkan'),
  //             ),
  //           ],
  //         ),
  //   );
  // }

  void _navigateToDetail(Outlet outlet) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => DetailOutlet(outlet: outlet)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = _isDesktop(context);

    return Scaffold(
      backgroundColor: Colors.white,
      drawer: isDesktop ? null : OwnerDrawer(currentRoute: 'outlet'),
      appBar: _buildAppBar(),
      body: Row(
        children: [
          // Permanent drawer untuk desktop
          if (isDesktop)
            Container(
              width: 280,
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: Offset(2, 0),
                  ),
                ],
              ),
              child: OwnerDrawer(currentRoute: 'outlet'),
            ),
          // Main content
          Expanded(child: _buildBody()),
        ],
      ),
      floatingActionButton: _buildFloatingActionButton(),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    final isDesktop = _isDesktop(context);

    return AppBar(
      title: const Text(
        'Manajemen Outlet',
        style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
      ),
      backgroundColor: primaryCyan,
      elevation: 4,
      iconTheme: const IconThemeData(color: Colors.white),
      // Hide hamburger menu di desktop
      automaticallyImplyLeading: !isDesktop,
    );
  }

  Widget _buildBody() {
    final crossAxisCount = _getCrossAxisCount(context);
    final isDesktop = _isDesktop(context);
    final padding = isDesktop ? 32.0 : 16.0;

    return RefreshIndicator(
      onRefresh: () async {
        _loadOutlets();
      },
      color: primaryCyan,
      child: SingleChildScrollView(
        physics: AlwaysScrollableScrollPhysics(),
        child: Padding(
          padding: EdgeInsets.all(padding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 20),
              _buildSearchBar(),
              const SizedBox(height: 20),
              isLoading
                  ? _buildLoadingState()
                  : filteredOutlets.isNotEmpty
                  ? _buildOutletGrid(crossAxisCount)
                  : _buildEmptyState(),
              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final totalOutlets = outlets.length;
    final activeOutlets = outlets.where((o) => o.isActive == true).length;
    final inactiveOutlets = outlets.where((o) => o.isActive == false).length;
    final isDesktop = _isDesktop(context);
    final isTablet = _isTablet(context);

    // Desktop/Tablet: Grid layout
    if (isDesktop || isTablet) {
      return GridView.count(
        crossAxisCount: 3,
        shrinkWrap: true,
        physics: NeverScrollableScrollPhysics(),
        childAspectRatio: 2.5,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        children: [
          _buildStatCard(
            title: 'Total Outlet',
            value: totalOutlets.toString(),
            icon: Icons.store_rounded,
            color: Color(0xFF10B981),
          ),
          _buildStatCard(
            title: 'Outlet Aktif',
            value: activeOutlets.toString(),
            icon: Icons.check_circle_rounded,
            color: Color(0xFF3B82F6),
          ),
          _buildStatCard(
            title: 'Outlet Nonaktif',
            value: inactiveOutlets.toString(),
            icon: Icons.cancel_rounded,
            color: Color(0xFFEF4444),
          ),
        ],
      );
    }

    // Mobile: Horizontal scroll
    return SizedBox(
      height: 130,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(vertical: 8),
        children: [
          _buildStatCard(
            title: 'Total Outlet',
            value: totalOutlets.toString(),
            icon: Icons.store_rounded,
            color: Color(0xFF10B981),
          ),
          SizedBox(width: 12),
          _buildStatCard(
            title: 'Outlet Aktif',
            value: activeOutlets.toString(),
            icon: Icons.check_circle_rounded,
            color: Color(0xFF3B82F6),
          ),
          SizedBox(width: 12),
          _buildStatCard(
            title: 'Outlet Nonaktif',
            value: inactiveOutlets.toString(),
            icon: Icons.cancel_rounded,
            color: Color(0xFFEF4444),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    final isDesktop = _isDesktop(context);
    final isTablet = _isTablet(context);

    return Container(
      width: (isDesktop || isTablet) ? null : 140,
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 6,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          SizedBox(height: 10),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Colors.grey[800],
            ),
          ),
          SizedBox(height: 2),
          Text(
            title,
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      constraints: BoxConstraints(maxWidth: 600),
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
      child: TextField(
        onChanged: (value) => setState(() => searchQuery = value),
        decoration: InputDecoration(
          hintText: 'Cari outlet atau alamat...',
          hintStyle: TextStyle(color: Colors.grey[400], fontSize: 15),
          prefixIcon: Icon(Icons.search_rounded, color: primaryCyan, size: 24),
          suffixIcon:
              searchQuery.isNotEmpty
                  ? IconButton(
                    icon: Icon(Icons.clear_rounded, color: Colors.grey[400]),
                    onPressed: () {
                      setState(() => searchQuery = '');
                    },
                  )
                  : null,
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
    );
  }

  Widget _buildOutletGrid(int crossAxisCount) {
    if (crossAxisCount == 1) {
      // Mobile: List view
      return ListView.builder(
        shrinkWrap: true,
        physics: NeverScrollableScrollPhysics(),
        itemCount: filteredOutlets.length,
        itemBuilder: (context, index) {
          final outlet = filteredOutlets[index];
          return _buildOutletCard(outlet);
        },
      );
    } else {
      // Tablet/Desktop: Grid view
      return GridView.builder(
        shrinkWrap: true,
        physics: NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossAxisCount,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 1.1,
        ),
        itemCount: filteredOutlets.length,
        itemBuilder: (context, index) {
          final outlet = filteredOutlets[index];
          return _buildOutletCard(outlet);
        },
      );
    }
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(48.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: backgroundCyan,
                shape: BoxShape.circle,
              ),
              child: Icon(
                searchQuery.isEmpty
                    ? Icons.store_outlined
                    : Icons.search_off_rounded,
                size: 80,
                color: primaryCyan,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              searchQuery.isEmpty
                  ? 'Belum Ada Outlet'
                  : 'Outlet Tidak Ditemukan',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: darkCyan,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              searchQuery.isEmpty
                  ? 'Tambahkan outlet pertama Anda'
                  : 'Coba kata kunci lain',
              style: TextStyle(fontSize: 14, color: Colors.grey[600]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(48.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: primaryCyan, strokeWidth: 3),
            SizedBox(height: 16),
            Text(
              'Memuat data outlet...',
              style: TextStyle(color: Colors.grey[600], fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOutletCard(Outlet outlet) {
    return GestureDetector(
      onTap: () => _navigateToDetail(outlet),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildAvatar(outlet.outletName),
            const SizedBox(width: 16),
            Expanded(child: _buildOutletInfo(outlet)),
            _buildActionButton(outlet),
          ],
        ),
      ),
    );
  }

  Widget _buildAvatar(String nama) {
    const Color avatarColor = Color(0xFF4DB6AC);

    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: avatarColor,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Center(
        child: Text(
          nama.split(' ').map((e) => e[0]).take(2).join().toUpperCase(),
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  Widget _buildOutletInfo(Outlet outlet) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          outlet.outletName,
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 15,
            color: Colors.black87,
          ),
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 4),

        // Status Badge
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: outlet.isActive == true ? Colors.green[50] : Colors.red[50],
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            outlet.isActive == true ? 'Aktif' : 'Nonaktif',
            style: TextStyle(
              color:
                  outlet.isActive == true ? Colors.green[700] : Colors.red[700],
              fontWeight: FontWeight.w600,
              fontSize: 10,
            ),
          ),
        ),

        if (outlet.streetAddress != null &&
            outlet.streetAddress!.isNotEmpty) ...[
          const SizedBox(height: 6),
          Row(
            children: [
              Icon(
                Icons.location_on_outlined,
                size: 12,
                color: Colors.grey[500],
              ),
              SizedBox(width: 4),
              Expanded(
                child: Text(
                  outlet.streetAddress!,
                  style: TextStyle(color: Colors.grey[500], fontSize: 12),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ],

        if (outlet.noHp != null && outlet.noHp!.isNotEmpty) ...[
          const SizedBox(height: 4),
          Row(
            children: [
              Icon(Icons.phone_outlined, size: 12, color: Colors.grey[500]),
              SizedBox(width: 4),
              Text(
                outlet.noHp!,
                style: TextStyle(color: Colors.grey[500], fontSize: 12),
              ),
            ],
          ),
        ],

        const SizedBox(height: 16),
        Row(
          children: [
            Text(
              'Cash On Hand : ',
              style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey),
            ),
            SizedBox(width: 4),
            Text('Rp.1.000.000', style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),

        // Access Button
        // const SizedBox(height: 10),
        // GestureDetector(
        //   onTap: () => _switchOutlet(outlet),
        //   child: Container(
        //     padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        //     decoration: BoxDecoration(
        //       color: primaryCyan,
        //       borderRadius: BorderRadius.circular(6),
        //     ),
        //     child: Row(
        //       mainAxisSize: MainAxisSize.min,
        //       children: [
        //         Icon(Icons.login_rounded, size: 14, color: Colors.white),
        //         SizedBox(width: 6),
        //         Text(
        //           'Akses Outlet',
        //           style: TextStyle(
        //             color: Colors.white,
        //             fontSize: 11,
        //             fontWeight: FontWeight.w600,
        //           ),
        //         ),
        //       ],
        //     ),
        //   ),
        // ),
      ],
    );
  }

  Widget _buildActionButton(Outlet outlet) {
    return PopupMenuButton<String>(
      onSelected: (value) => _handleMenuAction(value, outlet),
      itemBuilder:
          (BuildContext context) => [
            const PopupMenuItem(
              value: 'detail',
              child: Row(
                children: [
                  Icon(Icons.visibility, color: primaryCyan, size: 20),
                  SizedBox(width: 8),
                  Text('Lihat Detail'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'edit',
              child: Row(
                children: [
                  Icon(Icons.edit, color: Colors.orange, size: 20),
                  SizedBox(width: 8),
                  Text('Edit'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'delete',
              child: Row(
                children: [
                  Icon(Icons.delete, color: Colors.red, size: 20),
                  SizedBox(width: 8),
                  Text('Hapus'),
                ],
              ),
            ),
          ],
      icon: const Icon(Icons.more_vert, color: Colors.grey, size: 24),
    );
  }

  void _handleMenuAction(String action, Outlet outlet) {
    switch (action) {
      case 'detail':
        _navigateToDetail(outlet);
        break;
      case 'edit':
        _showOutletDialog(outlet: outlet);
        break;
      case 'delete':
        _deleteOutlet(outlet);
        break;
    }
  }

  Widget _buildFloatingActionButton() {
    return FloatingActionButton.extended(
      onPressed: () => _showOutletDialog(),
      backgroundColor: primaryCyan,
      foregroundColor: Colors.white,
      icon: const Icon(Icons.add_business_rounded),
      label: const Text('Tambah Outlet'),
    );
  }
}
