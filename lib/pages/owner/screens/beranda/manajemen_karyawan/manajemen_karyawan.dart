import 'package:flutter/material.dart';
import 'package:pos/pages/owner/screens/beranda/manajemen_karyawan/detail_karyawan.dart';
import 'package:pos/pages/owner/screens/beranda/manajemen_karyawan/tambah_karyawan.dart';
import 'package:pos/pages/owner/screens/beranda/manajemen_karyawan/edit_karyawan.dart';
import 'package:pos/pages/owner/screens/drawer/owner_drawer.dart';
import 'package:pos/services/pengguna_services.dart';
import 'package:pos/services/role_services.dart';
import 'package:pos/utils/capitalize.dart';
import 'package:pos/models/Role.dart';
import 'package:pos/models/User.dart';

class ManajemenKaryawan extends StatefulWidget {
  const ManajemenKaryawan({Key? key}) : super(key: key);

  @override
  State<ManajemenKaryawan> createState() => _ManajemenKaryawanState();
}

class _ManajemenKaryawanState extends State<ManajemenKaryawan> {
  final PenggunaServices penggunaServices = PenggunaServices();
  final RoleService roleServices = RoleService();

  List<User>? karyawans;
  List<Role> roles = [];
  bool isLoading = true;
  String searchQuery = '';
  String? _selectedStatsFilter; // 'all', 'active', 'kasir'

  // Color scheme
  static const Color primaryCyan = Color(0xFF00BCD4);
  static const Color darkCyan = Color(0xFF0097A7);
  static const Color backgroundCyan = Color(0xFFE0F7FA);

  // Breakpoints - UPDATED
  static const double drawerBreakpoint = 910; // Drawer muncul di >= 910

  @override
  void initState() {
    super.initState();
    _loadKaryawan();
    _loadRoles();
  }

  // Helper untuk cek ukuran layar
  bool _showPermanentDrawer(BuildContext context) {
    return MediaQuery.of(context).size.width >= drawerBreakpoint;
  }

  int _getCrossAxisCount(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    // Sesuaikan dengan lebar drawer jika ada
    final effectiveWidth = _showPermanentDrawer(context) ? width - 280 : width;

    if (effectiveWidth >= 1000) return 3;
    if (effectiveWidth >= 700) return 2;
    return 1;
  }

  void _loadKaryawan() async {
    setState(() => isLoading = true);
    final result = await penggunaServices.getAllKaryawan();
    setState(() {
      karyawans = result;
      isLoading = false;
    });
  }

  void _loadRoles() async {
    final result = await roleServices.getAllRoles();
    setState(() {
      roles = result;
    });
  }

  List<User> get filteredKaryawans {
    if (karyawans == null) return [];

    List<User> filtered = karyawans!;

    // Apply stats filter
    if (_selectedStatsFilter != null) {
      switch (_selectedStatsFilter) {
        case 'active':
          filtered = filtered.where((k) => k.status == "active").toList();
          break;
        case 'manager':
          filtered =
              filtered.where((k) => k.role.toLowerCase() == 'manager').toList();
        case 'kasir':
          filtered =
              filtered.where((k) => k.role.toLowerCase() == 'kasir').toList();
          break;
        case 'all':
          // Show all, no filtering needed
          break;
      }
    }

    // Apply search query
    if (searchQuery.isNotEmpty) {
      filtered =
          filtered
              .where(
                (karyawan) =>
                    karyawan.name.toLowerCase().contains(
                      searchQuery.toLowerCase(),
                    ) ||
                    karyawan.role.toLowerCase().contains(
                      searchQuery.toLowerCase(),
                    ) ||
                    (karyawan.email ?? '').toLowerCase().contains(
                      searchQuery.toLowerCase(),
                    ),
              )
              .toList();
    }

    return filtered;
  }

  void _onStatsFilterTapped(String? filterType) {
    setState(() {
      // Toggle filter: if same filter is tapped, remove it
      _selectedStatsFilter =
          _selectedStatsFilter == filterType ? null : filterType;
    });
  }

  String _getFilterDisplayName() {
    switch (_selectedStatsFilter) {
      case 'all':
        return 'Semua Karyawan';
      case 'active':
        return 'Karyawan Aktif';
      case 'manager':
        return 'Manager';
      case 'kasir':
        return 'Kasir';
      default:
        return '';
    }
  }

  void _navigateToTambahKaryawan() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => TambahKaryawan()),
    );

    if (result == true) {
      _loadKaryawan();
    }
  }

  void _navigateToEditKaryawan(User karyawan) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => EditKaryawan(karyawan: karyawan)),
    );

    if (result == true) {
      _loadKaryawan();
    }
  }

  void _deleteKaryawan(User karyawan) {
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
                    fontSize: 18,
                  ),
                ),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Apakah Anda yakin ingin menghapus karyawan ini?',
                  style: TextStyle(fontSize: 15),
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
                        'Nama: ${karyawan.name}',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Peran: ${karyawan.role.capitalize()}',
                        style: TextStyle(fontSize: 14),
                      ),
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
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Batal', style: TextStyle(color: Colors.grey[700])),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Row(
                      children: [
                        Icon(Icons.check_circle, color: Colors.white),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Karyawan "${karyawan.name}" berhasil dihapus',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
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
                _loadKaryawan();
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

  void _navigateToDetail(User karyawan) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DetailKaryawan(karyawan: karyawan),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final showPermanentDrawer = _showPermanentDrawer(context);

    return Scaffold(
      backgroundColor: Colors.white,
      drawer:
          showPermanentDrawer ? null : OwnerDrawer(currentRoute: 'karyawan'),
      appBar: _buildAppBar(),
      body: Row(
        children: [
          // Permanent drawer untuk layar >= 910px
          if (showPermanentDrawer)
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
              child: OwnerDrawer(currentRoute: 'karyawan'),
            ),
          // Main content
          Expanded(child: _buildBody()),
        ],
      ),
      floatingActionButton: _buildFloatingActionButton(),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    final showPermanentDrawer = _showPermanentDrawer(context);

    return AppBar(
      title: const Text(
        'Manajemen Karyawan',
        style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
      ),
      backgroundColor: primaryCyan,
      elevation: 4,
      iconTheme: const IconThemeData(color: Colors.white),
      automaticallyImplyLeading: !showPermanentDrawer,
    );
  }

  Widget _buildBody() {
    final crossAxisCount = _getCrossAxisCount(context);
    final width = MediaQuery.of(context).size.width;
    final showPermanentDrawer = _showPermanentDrawer(context);

    // Padding dinamis berdasarkan ukuran layar
    double padding = 16.0;
    if (showPermanentDrawer) {
      if (width >= 1200) {
        padding = 32.0;
      } else {
        padding = 20.0;
      }
    } else {
      if (width >= 600) {
        padding = 24.0;
      }
    }

    return RefreshIndicator(
      onRefresh: () async {
        _loadKaryawan();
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
              const SizedBox(height: 16),
              if (_selectedStatsFilter != null) ...[
                _buildActiveFilter(),
                const SizedBox(height: 16),
              ],
              isLoading
                  ? _buildLoadingState()
                  : filteredKaryawans.isNotEmpty
                  ? _buildKaryawanGrid(crossAxisCount)
                  : _buildEmptyState(),
              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final totalKaryawan = karyawans?.length ?? 0;
    final activeKaryawan =
        karyawans?.where((k) => k.status == "active").length ?? 0;

    final Map<String, int> roleCount = {};
    karyawans?.forEach((k) {
      roleCount[k.role] = (roleCount[k.role] ?? 0) + 1;
    });

    final managerCount = roleCount['manager'] ?? 0;
    final kasirCount = roleCount['kasir'] ?? 0;

    final crossAxisCount = _getCrossAxisCount(context);

    // Jika grid 3 kolom atau lebih, gunakan GridView
    if (crossAxisCount >= 3) {
      return LayoutBuilder(
        builder: (context, constraints) {
          return GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            childAspectRatio: 2.8,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            children: [
              _buildStatCard(
                title: 'Total Karyawan',
                value: totalKaryawan.toString(),
                icon: Icons.people_rounded,
                color: Color(0xFF10B981),
                filterType: 'all',
                onTap: () => _onStatsFilterTapped('all'),
              ),
              _buildStatCard(
                title: 'Karyawan Aktif',
                value: activeKaryawan.toString(),
                icon: Icons.check_circle_rounded,
                color: Color(0xFF3B82F6),
                filterType: 'active',
                onTap: () => _onStatsFilterTapped('active'),
              ),
              _buildStatCard(
                title: 'Manager',
                value: managerCount.toString(),
                icon: Icons.check_circle_rounded,
                color: Color(0xFF3B82F6),
                filterType: 'manager',
                onTap: () => _onStatsFilterTapped('manager'),
              ),
              _buildStatCard(
                title: 'Kasir',
                value: kasirCount.toString(),
                icon: Icons.point_of_sale_rounded,
                color: Color(0xFFF59E0B),
                filterType: 'kasir',
                onTap: () => _onStatsFilterTapped('kasir'),
              ),
            ],
          );
        },
      );
    }

    // Jika tablet (2 kolom)
    if (crossAxisCount == 2) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _buildStatCard(
                    title: 'Total Karyawan',
                    value: totalKaryawan.toString(),
                    icon: Icons.people_rounded,
                    color: Color(0xFF10B981),
                    filterType: 'all',
                    onTap: () => _onStatsFilterTapped('all'),
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    title: 'Karyawan Aktif',
                    value: activeKaryawan.toString(),
                    icon: Icons.check_circle_rounded,
                    color: Color(0xFF3B82F6),
                    filterType: 'active',
                    onTap: () => _onStatsFilterTapped('active'),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 12),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _buildStatCard(
                    title: 'Manager',
                    value: managerCount.toString(),
                    icon: Icons.point_of_sale_rounded,
                    color: Color(0xFFF59E0B),
                    filterType: 'manager',
                    onTap: () => _onStatsFilterTapped('manager'),
                  ),
                ),
                Expanded(
                  child: _buildStatCard(
                    title: 'Kasir',
                    value: kasirCount.toString(),
                    icon: Icons.point_of_sale_rounded,
                    color: Color(0xFFF59E0B),
                    filterType: 'kasir',
                    onTap: () => _onStatsFilterTapped('kasir'),
                  ),
                ),
                // Expanded(child: SizedBox()), // Placeholder untuk simetri
              ],
            ),
          ),
        ],
      );
    }

    // Mobile: Horizontal scroll
    return SizedBox(
      height: 110,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(vertical: 4),
        children: [
          SizedBox(
            width: 130,
            child: _buildStatCard(
              title: 'Total Karyawan',
              value: totalKaryawan.toString(),
              icon: Icons.people_rounded,
              color: Color(0xFF10B981),
              filterType: 'all',
              onTap: () => _onStatsFilterTapped('all'),
            ),
          ),
          SizedBox(width: 12),
          SizedBox(
            width: 130,
            child: _buildStatCard(
              title: 'Karyawan Aktif',
              value: activeKaryawan.toString(),
              icon: Icons.check_circle_rounded,
              color: Color(0xFF3B82F6),
              filterType: 'active',
              onTap: () => _onStatsFilterTapped('active'),
            ),
          ),
          SizedBox(width: 12),
          _buildStatCard(
            title: 'Manager',
            value: managerCount.toString(),
            icon: Icons.check_circle_rounded,
            color: Color(0xFF3B82F6),
            filterType: 'manager',
            onTap: () => _onStatsFilterTapped('manager'),
          ),
          SizedBox(width: 12),
          SizedBox(
            width: 130,
            child: _buildStatCard(
              title: 'Kasir',
              value: kasirCount.toString(),
              icon: Icons.point_of_sale_rounded,
              color: Color(0xFFF59E0B),
              filterType: 'kasir',
              onTap: () => _onStatsFilterTapped('kasir'),
            ),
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
    String? filterType,
    VoidCallback? onTap,
  }) {
    final crossAxisCount = _getCrossAxisCount(context);
    final isHorizontalScroll = crossAxisCount == 1;

    // Total Karyawan ('all') active ketika tidak ada filter atau filter = 'all'
    // Card lain active ketika filterType-nya sama dengan _selectedStatsFilter
    final isActive =
        (filterType == 'all' &&
            (_selectedStatsFilter == null || _selectedStatsFilter == 'all')) ||
        (_selectedStatsFilter == filterType && filterType != 'all');

    final cardContent = Container(
      width: isHorizontalScroll ? 130 : null,
      padding: EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: isActive ? color.withOpacity(0.15) : Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: isActive ? Border.all(color: color, width: 2) : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isActive ? 0.12 : 0.08),
            blurRadius: 6,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Icon(icon, color: color, size: 16),
              ),
              if (onTap != null)
                Icon(
                  isActive ? Icons.check_circle : Icons.touch_app,
                  size: 14,
                  color: isActive ? color : Colors.grey[400],
                ),
            ],
          ),
          SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: isActive ? color : Colors.grey[800],
            ),
          ),
          SizedBox(height: 2),
          Text(
            title,
            style: TextStyle(
              fontSize: 10,
              color: isActive ? color : Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );

    if (onTap != null) {
      return InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: cardContent,
      );
    }

    return cardContent;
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
          hintText: 'Cari karyawan...',
          hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14),
          prefixIcon: Icon(Icons.search_rounded, color: primaryCyan, size: 22),
          suffixIcon:
              searchQuery.isNotEmpty
                  ? IconButton(
                    icon: Icon(
                      Icons.clear_rounded,
                      color: Colors.grey[400],
                      size: 20,
                    ),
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

  Widget _buildActiveFilter() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: primaryCyan.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: primaryCyan.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: primaryCyan,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Icon(Icons.filter_alt, size: 14, color: Colors.white),
          ),
          SizedBox(width: 8),
          Text(
            'Filter: ${_getFilterDisplayName()}',
            style: TextStyle(
              fontSize: 13,
              color: primaryCyan,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(width: 6),
          InkWell(
            onTap: () {
              setState(() {
                _selectedStatsFilter = null;
              });
            },
            child: Icon(Icons.close, size: 16, color: primaryCyan),
          ),
        ],
      ),
    );
  }

  Widget _buildKaryawanGrid(int crossAxisCount) {
    if (crossAxisCount == 1) {
      // Mobile: List view
      return ListView.builder(
        shrinkWrap: true,
        physics: NeverScrollableScrollPhysics(),
        itemCount: filteredKaryawans.length,
        itemBuilder: (context, index) {
          final karyawan = filteredKaryawans[index];
          return _buildKaryawanCard(karyawan);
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
          childAspectRatio: 1.0,
        ),
        itemCount: filteredKaryawans.length,
        itemBuilder: (context, index) {
          final karyawan = filteredKaryawans[index];
          return _buildKaryawanCard(karyawan);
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
                searchQuery.isEmpty && _selectedStatsFilter == null
                    ? Icons.people_outline
                    : Icons.search_off_rounded,
                size: 80,
                color: primaryCyan,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              searchQuery.isEmpty && _selectedStatsFilter == null
                  ? 'Belum Ada Karyawan'
                  : 'Karyawan Tidak Ditemukan',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: darkCyan,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              searchQuery.isEmpty && _selectedStatsFilter == null
                  ? 'Tambahkan karyawan pertama Anda'
                  : 'Tidak ada karyawan yang sesuai dengan filter',
              style: TextStyle(fontSize: 14, color: Colors.grey[600]),
              textAlign: TextAlign.center,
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
              'Memuat data karyawan...',
              style: TextStyle(color: Colors.grey[600], fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildKaryawanCard(User karyawan) {
    return GestureDetector(
      onTap: () => _navigateToDetail(karyawan),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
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
            _buildAvatar(karyawan.name),
            const SizedBox(width: 12),
            Expanded(child: _buildKaryawanInfo(karyawan)),
            _buildActionButton(karyawan),
          ],
        ),
      ),
    );
  }

  Widget _buildAvatar(String nama) {
    const Color avatarColor = Color(0xFF4DB6AC);

    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: avatarColor,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Center(
        child: Text(
          nama.split(' ').map((e) => e[0]).take(2).join().toUpperCase(),
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  Widget _buildKaryawanInfo(User karyawan) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          karyawan.name.capitalize(),
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 14,
            color: Colors.black87,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 4),

        // Role Badge
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: primaryCyan.withOpacity(0.15),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            karyawan.role.capitalize(),
            style: TextStyle(
              color: primaryCyan,
              fontWeight: FontWeight.w600,
              fontSize: 10,
            ),
          ),
        ),

        if (karyawan.email != null && karyawan.email!.isNotEmpty) ...[
          const SizedBox(height: 6),
          Row(
            children: [
              Icon(Icons.email_outlined, size: 11, color: Colors.grey[500]),
              SizedBox(width: 4),
              Expanded(
                child: Text(
                  karyawan.email!,
                  style: TextStyle(color: Colors.grey[500], fontSize: 11),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ],

        // Status Badge
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color:
                karyawan.status == "active" ? Colors.green[50] : Colors.red[50],
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            karyawan.status == "active" ? 'Aktif' : 'Nonaktif',
            style: TextStyle(
              color:
                  karyawan.status == "active"
                      ? Colors.green[700]
                      : Colors.red[700],
              fontWeight: FontWeight.w600,
              fontSize: 10,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton(User karyawan) {
    return PopupMenuButton<String>(
      onSelected: (value) => _handleMenuAction(value, karyawan),
      itemBuilder:
          (BuildContext context) => [
            const PopupMenuItem(
              value: 'detail',
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.visibility, color: primaryCyan, size: 18),
                  SizedBox(width: 8),
                  Text('Lihat Detail', style: TextStyle(fontSize: 14)),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'edit',
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.edit, color: Colors.orange, size: 18),
                  SizedBox(width: 8),
                  Text('Edit', style: TextStyle(fontSize: 14)),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'delete',
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.delete, color: Colors.red, size: 18),
                  SizedBox(width: 8),
                  Text('Hapus', style: TextStyle(fontSize: 14)),
                ],
              ),
            ),
          ],
      icon: const Icon(Icons.more_vert, color: Colors.grey, size: 22),
      padding: EdgeInsets.zero,
    );
  }

  void _handleMenuAction(String action, User karyawan) {
    switch (action) {
      case 'detail':
        _navigateToDetail(karyawan);
        break;
      case 'edit':
        _navigateToEditKaryawan(karyawan);
        break;
      case 'delete':
        _deleteKaryawan(karyawan);
        break;
    }
  }

  Widget _buildFloatingActionButton() {
    final width = MediaQuery.of(context).size.width;
    final showPermanentDrawer = _showPermanentDrawer(context);

    // Untuk layar sangat kecil atau ketika drawer permanen dan ruang terbatas
    if (!showPermanentDrawer && width < 400) {
      return FloatingActionButton(
        onPressed: roles.isEmpty ? null : _navigateToTambahKaryawan,
        backgroundColor: primaryCyan,
        foregroundColor: Colors.white,
        child: const Icon(Icons.person_add_rounded),
      );
    }

    return FloatingActionButton.extended(
      onPressed: roles.isEmpty ? null : _navigateToTambahKaryawan,
      backgroundColor: primaryCyan,
      foregroundColor: Colors.white,
      icon: const Icon(Icons.person_add_rounded, size: 20),
      label: const Text('Tambah Karyawan', style: TextStyle(fontSize: 14)),
    );
  }
}
