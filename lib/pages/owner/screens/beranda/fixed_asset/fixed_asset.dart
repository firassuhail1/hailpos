import 'package:flutter/material.dart';
import 'package:pos/controller/fixed_asset_controller.dart';
import 'package:pos/models/FixedAsset.dart';
import 'package:pos/pages/owner/screens/beranda/fixed_asset/detail_fixed_asset.dart';
import 'package:pos/pages/owner/screens/beranda/fixed_asset/fixed_asset_form.dart';
import 'package:pos/pages/owner/screens/drawer/owner_drawer.dart';
import 'package:pos/utils/capitalize.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

class FixedAssetListScreen extends StatefulWidget {
  const FixedAssetListScreen({Key? key}) : super(key: key);

  @override
  State<FixedAssetListScreen> createState() => _FixedAssetListScreenState();
}

class _FixedAssetListScreenState extends State<FixedAssetListScreen> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  String? _selectedAssetType;
  String? _selectedStatus;

  // Cyan Color Scheme
  static const Color primaryCyan = Colors.cyan;
  // static const Color darkCyan = Color(0xFF0097A7);
  // static const Color backgroundCyan = Color(0xFFE0F7FA);

  // Breakpoints
  static const double tabletBreakpoint = 900;
  static const double desktopBreakpoint = 1200;

  final List<String> _assetTypes = [
    'property',
    'equipment',
    'furniture',
    'vehicle',
    'computer',
    'intangible',
  ];

  final Map<String, String> _assetTypeLabels = {
    'property': 'Properti',
    'equipment': 'Peralatan',
    'furniture': 'Furniture',
    'vehicle': 'Kendaraan',
    'computer': 'Komputer',
    'intangible': 'Intangible',
  };

  final List<String> _statusOptions = [
    'active',
    'under_maintenance',
    'disposed',
  ];

  final Map<String, String> _statusLabels = {
    'active': 'Aktif',
    'under_maintenance': 'Maintenance',
    'disposed': 'Disposed',
  };

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadAssets();
    });
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  bool _isDesktop(BuildContext context) {
    return MediaQuery.of(context).size.width >= desktopBreakpoint;
  }

  bool _isTablet(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return width >= tabletBreakpoint && width < desktopBreakpoint;
  }

  int _getCrossAxisCount(BuildContext context) {
    if (_isDesktop(context)) return 3;
    if (_isTablet(context)) return 2;
    return 1;
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent * 0.9) {
      final controller = context.read<FixedAssetController>();
      if (!controller.isLoading && controller.hasMore) {
        controller.loadMoreAssets(
          assetType: _selectedAssetType,
          status: _selectedStatus,
          search:
              _searchController.text.isEmpty ? null : _searchController.text,
        );
      }
    }
  }

  Future<void> _loadAssets() async {
    final controller = context.read<FixedAssetController>();
    await controller.fetchAssets(
      assetType: _selectedAssetType,
      status: _selectedStatus,
      search: _searchController.text.isEmpty ? null : _searchController.text,
    );
  }

  void _showFilterDialog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: primaryCyan.withOpacity(0.1),
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(20),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: primaryCyan.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            Icons.filter_list,
                            color: primaryCyan,
                            size: 20,
                          ),
                        ),
                        SizedBox(width: 12),
                        Text(
                          'Filter Asset',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey[800],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        DropdownButtonFormField<String>(
                          value: _selectedAssetType,
                          decoration: InputDecoration(
                            labelText: 'Tipe Asset',
                            prefixIcon: Icon(
                              Icons.category,
                              color: primaryCyan,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: primaryCyan,
                                width: 2,
                              ),
                            ),
                          ),
                          items: [
                            const DropdownMenuItem(
                              value: null,
                              child: Text('Semua Tipe'),
                            ),
                            ..._assetTypes.map(
                              (type) => DropdownMenuItem(
                                value: type,
                                child: Text(_assetTypeLabels[type] ?? type),
                              ),
                            ),
                          ],
                          onChanged: (value) {
                            setModalState(() => _selectedAssetType = value);
                            setState(() => _selectedAssetType = value);
                          },
                        ),
                        const SizedBox(height: 16),
                        DropdownButtonFormField<String>(
                          value: _selectedStatus,
                          decoration: InputDecoration(
                            labelText: 'Status',
                            prefixIcon: Icon(
                              Icons.check_circle,
                              color: primaryCyan,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: primaryCyan,
                                width: 2,
                              ),
                            ),
                          ),
                          items: [
                            const DropdownMenuItem(
                              value: null,
                              child: Text('Semua Status'),
                            ),
                            ..._statusOptions.map(
                              (status) => DropdownMenuItem(
                                value: status,
                                child: Text(_statusLabels[status] ?? status),
                              ),
                            ),
                          ],
                          onChanged: (value) {
                            setModalState(() => _selectedStatus = value);
                            setState(() => _selectedStatus = value);
                          },
                        ),
                        const SizedBox(height: 20),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () {
                                  setModalState(() {
                                    _selectedAssetType = null;
                                    _selectedStatus = null;
                                  });
                                  setState(() {
                                    _selectedAssetType = null;
                                    _selectedStatus = null;
                                  });
                                  Navigator.pop(context);
                                  _loadAssets();
                                },
                                style: OutlinedButton.styleFrom(
                                  padding: EdgeInsets.symmetric(vertical: 14),
                                  side: BorderSide(color: Colors.grey[300]!),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                child: Text(
                                  'Reset',
                                  style: TextStyle(color: Colors.grey[700]),
                                ),
                              ),
                            ),
                            SizedBox(width: 12),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () {
                                  Navigator.pop(context);
                                  _loadAssets();
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: primaryCyan,
                                  padding: EdgeInsets.symmetric(vertical: 14),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                child: Text('Terapkan'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 16),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Map<String, dynamic> _calculateStats(List<FixedAsset> assets) {
    int totalAssets = assets.length;
    int activeCount = assets.where((a) => a.status == 'active').length;
    int maintenanceCount =
        assets.where((a) => a.status == 'under_maintenance').length;
    int disposedCount = assets.where((a) => a.status == 'disposed').length;
    double totalPurchaseValue = assets.fold(
      0.0,
      (sum, asset) => sum + asset.purchasePrice,
    );
    double totalBookValue = assets.fold(
      0.0,
      (sum, asset) => sum + asset.bookValue,
    );

    return {
      'totalAssets': totalAssets,
      'activeCount': activeCount,
      'maintenanceCount': maintenanceCount,
      'disposedCount': disposedCount,
      'totalPurchaseValue': totalPurchaseValue,
      'totalBookValue': totalBookValue,
    };
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = _isDesktop(context);

    return Scaffold(
      backgroundColor: Colors.white,
      drawer: isDesktop ? null : OwnerDrawer(currentRoute: 'fixed_asset'),
      appBar: _buildAppBar(),
      body: Row(
        children: [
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
              child: OwnerDrawer(currentRoute: 'fixed_asset'),
            ),
          Expanded(child: _buildBody()),
        ],
      ),
      floatingActionButton: _buildFAB(),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    final isDesktop = _isDesktop(context);

    return AppBar(
      title: const Text(
        'Fixed Asset',
        style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
      ),
      backgroundColor: primaryCyan,
      elevation: 4,
      iconTheme: const IconThemeData(color: Colors.white),
      automaticallyImplyLeading: !isDesktop,
      actions: [
        IconButton(
          icon: Icon(Icons.filter_list, color: Colors.white),
          onPressed: _showFilterDialog,
          tooltip: 'Filter Asset',
        ),
        SizedBox(width: 8),
      ],
    );
  }

  Widget _buildBody() {
    final isDesktop = _isDesktop(context);
    final padding = isDesktop ? 32.0 : 16.0;

    return Consumer<FixedAssetController>(
      builder: (context, controller, _) {
        final stats = _calculateStats(controller.assets);

        return RefreshIndicator(
          onRefresh: _loadAssets,
          color: primaryCyan,
          child: SingleChildScrollView(
            controller: _scrollController,
            physics: AlwaysScrollableScrollPhysics(),
            child: Padding(
              padding: EdgeInsets.all(padding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(stats),
                  const SizedBox(height: 20),
                  _buildSearchBar(),
                  const SizedBox(height: 16),
                  if (_selectedAssetType != null ||
                      _selectedStatus != null) ...[
                    _buildActiveFilters(),
                    const SizedBox(height: 16),
                  ],
                  if (controller.isLoading && controller.assets.isEmpty)
                    _buildLoadingState()
                  else if (controller.error != null &&
                      controller.assets.isEmpty)
                    _buildErrorState(controller.error!)
                  else if (controller.assets.isEmpty)
                    _buildEmptyState()
                  else
                    _buildAssetList(controller),
                  if (controller.isLoading && controller.assets.isNotEmpty)
                    Center(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: CircularProgressIndicator(color: primaryCyan),
                      ),
                    ),
                  const SizedBox(height: 80),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(Map<String, dynamic> stats) {
    final isDesktop = _isDesktop(context);
    final isTablet = _isTablet(context);
    final currencyFormat = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    if (isDesktop || isTablet) {
      return Column(
        children: [
          GridView.count(
            crossAxisCount: isDesktop ? 4 : 2,
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            childAspectRatio: 2.5,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            children: [
              _buildStatCard(
                title: 'Total Asset',
                value: stats['totalAssets'].toString(),
                icon: Icons.inventory_2_outlined,
                color: Color(0xFF10B981),
              ),
              _buildStatCard(
                title: 'Aktif',
                value: stats['activeCount'].toString(),
                icon: Icons.check_circle_rounded,
                color: Color(0xFF3B82F6),
              ),
              _buildStatCard(
                title: 'Maintenance',
                value: stats['maintenanceCount'].toString(),
                icon: Icons.build_circle_outlined,
                color: Color(0xFFF59E0B),
              ),
              _buildStatCard(
                title: 'Disposed',
                value: stats['disposedCount'].toString(),
                icon: Icons.cancel_rounded,
                color: Color(0xFFEF4444),
              ),
            ],
          ),
          // SizedBox(height: 12),
          // Row(
          //   children: [
          //     Expanded(
          //       child: _buildValueCard(
          //         'Total Harga Beli',
          //         currencyFormat.format(stats['totalPurchaseValue']),
          //         Colors.cyan,
          //         Icons.shopping_cart_outlined,
          //       ),
          //     ),
          //     SizedBox(width: 12),
          //     Expanded(
          //       child: _buildValueCard(
          //         'Total Nilai Buku',
          //         currencyFormat.format(stats['totalBookValue']),
          //         Colors.cyan,
          //         Icons.account_balance_wallet_outlined,
          //       ),
          //     ),
          //   ],
          // ),
        ],
      );
    }

    // Mobile
    return Column(
      children: [
        SizedBox(
          height: 130,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(vertical: 8),
            children: [
              _buildStatCard(
                title: 'Total Asset',
                value: stats['totalAssets'].toString(),
                icon: Icons.inventory_2_outlined,
                color: Color(0xFF10B981),
              ),
              SizedBox(width: 12),
              _buildStatCard(
                title: 'Aktif',
                value: stats['activeCount'].toString(),
                icon: Icons.check_circle_rounded,
                color: Color(0xFF3B82F6),
              ),
              SizedBox(width: 12),
              _buildStatCard(
                title: 'Maintenance',
                value: stats['maintenanceCount'].toString(),
                icon: Icons.build_circle_outlined,
                color: Color(0xFFF59E0B),
              ),
              SizedBox(width: 12),
              _buildStatCard(
                title: 'Disposed',
                value: stats['disposedCount'].toString(),
                icon: Icons.cancel_rounded,
                color: Color(0xFFEF4444),
              ),
            ],
          ),
        ),
        SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildValueCard(
                'Total Harga Beli',
                currencyFormat.format(stats['totalPurchaseValue']),
                Colors.cyan,
                Icons.shopping_cart_outlined,
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: _buildValueCard(
                'Total Nilai Buku',
                currencyFormat.format(stats['totalBookValue']),
                Color(0xFF10B981),
                Icons.account_balance_wallet_outlined,
              ),
            ),
          ],
        ),
      ],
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

  Widget _buildValueCard(
    String title,
    String value,
    Color color,
    IconData icon,
  ) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color, color.withOpacity(0.8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.3),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: Colors.white, size: 28),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.9),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(height: 4),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    value,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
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
        controller: _searchController,
        onSubmitted: (_) => _loadAssets(),
        decoration: InputDecoration(
          hintText: 'Cari asset...',
          hintStyle: TextStyle(color: Colors.grey[400], fontSize: 15),
          prefixIcon: Icon(Icons.search_rounded, color: primaryCyan, size: 24),
          suffixIcon:
              _searchController.text.isNotEmpty
                  ? IconButton(
                    icon: Icon(Icons.clear_rounded, color: Colors.grey[400]),
                    onPressed: () {
                      _searchController.clear();
                      _loadAssets();
                    },
                  )
                  : null,
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
    );
  }

  Widget _buildActiveFilters() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        if (_selectedAssetType != null)
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: primaryCyan.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: primaryCyan.withOpacity(0.3)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.category, size: 16, color: primaryCyan),
                SizedBox(width: 6),
                Text(
                  _assetTypeLabels[_selectedAssetType] ?? _selectedAssetType!,
                  style: TextStyle(
                    fontSize: 13,
                    color: primaryCyan,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(width: 6),
                GestureDetector(
                  onTap: () {
                    setState(() => _selectedAssetType = null);
                    _loadAssets();
                  },
                  child: Icon(Icons.close, size: 16, color: primaryCyan),
                ),
              ],
            ),
          ),
        if (_selectedStatus != null)
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: primaryCyan.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: primaryCyan.withOpacity(0.3)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.check_circle, size: 16, color: primaryCyan),
                SizedBox(width: 6),
                Text(
                  _statusLabels[_selectedStatus] ?? _selectedStatus!,
                  style: TextStyle(
                    fontSize: 13,
                    color: primaryCyan,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(width: 6),
                GestureDetector(
                  onTap: () {
                    setState(() => _selectedStatus = null);
                    _loadAssets();
                  },
                  child: Icon(Icons.close, size: 16, color: primaryCyan),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildAssetList(FixedAssetController controller) {
    final crossAxisCount = _getCrossAxisCount(context);

    if (crossAxisCount == 1) {
      return ListView.builder(
        shrinkWrap: true,
        physics: NeverScrollableScrollPhysics(),
        itemCount: controller.assets.length,
        itemBuilder: (context, index) {
          final asset = controller.assets[index];
          return AssetCard(
            asset: asset,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => FixedAssetDetailScreen(assetId: asset.id),
                ),
              ).then((_) => _loadAssets());
            },
          );
        },
      );
    } else {
      return GridView.builder(
        shrinkWrap: true,
        physics: NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossAxisCount,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 1.2,
        ),
        itemCount: controller.assets.length,
        itemBuilder: (context, index) {
          final asset = controller.assets[index];
          return AssetCard(
            asset: asset,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => FixedAssetDetailScreen(assetId: asset.id),
                ),
              ).then((_) => _loadAssets());
            },
          );
        },
      );
    }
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
              'Memuat data asset...',
              style: TextStyle(color: Colors.grey[600], fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(48.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: Colors.red[50],
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.error_outline, size: 80, color: Colors.red),
            ),
            const SizedBox(height: 24),
            Text(
              'Terjadi Kesalahan',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              error,
              style: TextStyle(fontSize: 14, color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _loadAssets,
              icon: const Icon(Icons.refresh),
              label: const Text('Coba Lagi'),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryCyan,
                padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ],
        ),
      ),
    );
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
                color: Colors.grey[100],
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.inventory_2_outlined,
                size: 80,
                color: Colors.grey[400],
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Belum Ada Fixed Asset',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.grey[700],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Tambahkan asset pertama Anda',
              style: TextStyle(fontSize: 14, color: Colors.grey[500]),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const FixedAssetFormScreen(),
                  ),
                ).then((_) => _loadAssets());
              },
              icon: const Icon(Icons.add, color: Colors.white),
              label: const Text(
                'Tambah Asset',
                style: TextStyle(color: Colors.white),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryCyan,
                padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFAB() {
    final isDesktop = _isDesktop(context);

    return FloatingActionButton.extended(
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const FixedAssetFormScreen()),
        ).then((_) => _loadAssets());
      },
      backgroundColor: primaryCyan,
      icon: const Icon(Icons.add, color: Colors.white),
      label: Text(
        isDesktop ? 'Tambah Asset' : 'Tambah',
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
      ),
      elevation: 4,
    );
  }
}

class AssetCard extends StatelessWidget {
  final FixedAsset asset;
  final VoidCallback onTap;

  const AssetCard({Key? key, required this.asset, required this.onTap})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    Color statusColor;
    String statusLabel;
    IconData statusIcon;

    switch (asset.status) {
      case 'active':
        statusColor = Color(0xFF10B981);
        statusLabel = 'Aktif';
        statusIcon = Icons.check_circle;
        break;
      case 'under_maintenance':
        statusColor = Color(0xFFF59E0B);
        statusLabel = 'Maintenance';
        statusIcon = Icons.build_circle;
        break;
      case 'disposed':
        statusColor = Color(0xFFEF4444);
        statusLabel = 'Disposed';
        statusIcon = Icons.cancel;
        break;
      default:
        statusColor = Colors.grey;
        statusLabel = asset.status;
        statusIcon = Icons.circle;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          asset.assetName.capitalize(),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1F2937),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          asset.assetCode,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: statusColor.withOpacity(0.3)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(statusIcon, size: 14, color: statusColor),
                        SizedBox(width: 4),
                        Text(
                          statusLabel,
                          style: TextStyle(
                            fontSize: 12,
                            color: statusColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const Divider(height: 24),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.shopping_cart_outlined,
                              size: 14,
                              color: Colors.grey[600],
                            ),
                            SizedBox(width: 4),
                            Text(
                              'Harga Beli',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          currencyFormat.format(asset.purchasePrice),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF1F2937),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.account_balance_wallet_outlined,
                              size: 14,
                              color: Color(0xFF00BCD4),
                            ),
                            SizedBox(width: 4),
                            Text(
                              'Nilai Buku',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          currencyFormat.format(asset.bookValue),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF00BCD4),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(Icons.calendar_today, size: 14, color: Colors.grey[600]),
                  const SizedBox(width: 4),
                  Text(
                    'Dibeli: ${DateFormat('dd MMM yyyy').format(asset.purchaseDate)}',
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                  const Spacer(),
                  if (asset.outlet != null) ...[
                    Icon(Icons.store, size: 14, color: Colors.grey[600]),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        asset.outlet!.outletName,
                        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
