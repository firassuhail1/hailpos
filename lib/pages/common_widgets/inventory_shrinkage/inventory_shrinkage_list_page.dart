import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pos/models/Outlet.dart';
import 'package:pos/pages/common_widgets/drawer/karyawan_drawer.dart';
import 'package:pos/pages/common_widgets/inventory_shrinkage/inventory_shrinkage_search_page.dart';
import 'package:pos/pages/common_widgets/inventory_shrinkage/shrinkage_detail_page.dart';
import 'package:pos/services/product_services.dart';
import 'package:pos/services/services.dart';
import 'package:pos/utils/formatter.dart';

class InventoryShrinkageListPage extends StatefulWidget {
  const InventoryShrinkageListPage({super.key});

  @override
  State<InventoryShrinkageListPage> createState() =>
      _InventoryShrinkageListPageState();
}

class _InventoryShrinkageListPageState
    extends State<InventoryShrinkageListPage> {
  final ProductServices productServices = ProductServices();
  final MainServices services = MainServices();

  late Outlet outlet;
  bool isLoading = true;

  DateTime startDate = DateTime.now().subtract(Duration(days: 30));
  DateTime endDate = DateTime.now();
  String? selectedReasonFilter;

  Map<String, dynamic> reportData = {};
  List<Map<String, dynamic>> shrinkageDetails = [];

  final List<String> shrinkageReasons = [
    'All',
    'Damage',
    'Expired',
    'Missing',
    'Miscalculation',
    'Expense',
    'Other',
  ];

  static const Color primaryColor = Colors.cyan;
  static const Color darkColor = Color.fromARGB(255, 2, 149, 168);
  static const Color backgroundLight = Color(0xFFFFF4F0);

  @override
  void initState() {
    super.initState();
    selectedReasonFilter = 'All';
    _initializeAndFetchData();
  }

  Future<void> _initializeAndFetchData() async {
    final _outlet = await services.getOutlet();
    setState(() => outlet = _outlet!);
    await _fetchShrinkageReport();
  }

  Future<void> _fetchShrinkageReport() async {
    setState(() => isLoading = true);
    try {
      final data = await productServices.getShrinkageReport(
        outletId: outlet.id,
        startDate: startDate,
        endDate: endDate,
      );
      setState(() {
        reportData = data;
        _filterShrinkages();
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(
                  Icons.wifi_off_rounded,
                  color: Colors.white,
                  size: 20,
                ),
                const SizedBox(width: 12),
                Expanded(child: Text(_getFriendlyError(e.toString()))),
              ],
            ),
            backgroundColor: Colors.orange[700],
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            margin: const EdgeInsets.all(16),
            action: SnackBarAction(
              label: 'Coba Lagi',
              textColor: Colors.white,
              onPressed: _fetchShrinkageReport,
            ),
          ),
        );
      }
    }
  }

  void _filterShrinkages() {
    List<dynamic> details = reportData['details'] ?? [];
    shrinkageDetails = details.cast<Map<String, dynamic>>();
    if (selectedReasonFilter != 'All') {
      shrinkageDetails =
          shrinkageDetails
              .where(
                (item) =>
                    item['reason'].toString().toLowerCase() ==
                    selectedReasonFilter!.toLowerCase(),
              )
              .toList();
    }
    shrinkageDetails.sort(
      (a, b) => DateTime.parse(
        b['shrinkage_date'],
      ).compareTo(DateTime.parse(a['shrinkage_date'])),
    );
  }

  Future<void> _selectStartDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: startDate,
      firstDate: DateTime(2020),
      lastDate: endDate,
      builder:
          (context, child) => Theme(
            data: Theme.of(context).copyWith(
              colorScheme: ColorScheme.light(
                primary: primaryColor,
                onPrimary: Colors.white,
                onSurface: Colors.black,
              ),
            ),
            child: child!,
          ),
    );
    if (picked != null) {
      setState(() => startDate = picked);
      await _fetchShrinkageReport();
    }
  }

  Future<void> _selectEndDate() async {
    final now = DateTime.now();

    final picked = await showDatePicker(
      context: context,
      initialDate: endDate.isAfter(now) ? now : endDate, // ✅ clamp ke now
      firstDate: startDate,
      lastDate: now,
      builder:
          (context, child) => Theme(
            data: Theme.of(context).copyWith(
              colorScheme: ColorScheme.light(
                primary: primaryColor,
                onPrimary: Colors.white,
                onSurface: Colors.black,
              ),
            ),
            child: child!,
          ),
    );
    if (picked != null) {
      setState(() => endDate = picked);
      await _fetchShrinkageReport();
    }
  }

  // ─── BUILD ────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      // Drawer selalu pakai hamburger — tidak ada permanent drawer
      drawer: KaryawanDrawer(currentRoute: 'penyusutan'),
      appBar: AppBar(
        title: const Text(
          'Laporan Penyusutan Inventori',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: primaryColor,
        elevation: 4,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 8),
            child: IconButton(
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.refresh_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              onPressed: _fetchShrinkageReport,
              tooltip: 'Refresh Data',
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _fetchShrinkageReport,
        color: Colors.cyan,
        backgroundColor: Colors.white,
        strokeWidth: 3.0,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final double width = constraints.maxWidth;

            // Hitung horizontal padding — center content di layar sangat lebar
            final double hPad =
                width > 1100
                    ? (width - 1060) / 2
                    : width > 600
                    ? 24.0
                    : 16.0;

            return SingleChildScrollView(
              physics: AlwaysScrollableScrollPhysics(),
              child: Padding(
                padding: EdgeInsets.fromLTRB(hPad, 20, hPad, 100),
                child:
                    isLoading
                        ? _buildLoadingState()
                        : width >= 768
                        ? _buildWideLayout()
                        : _buildNarrowLayout(),
              ),
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed:
            () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => InventoryShrinkageSearchPage()),
            ),
        icon: Icon(Icons.add, color: Colors.white),
        label: Text('Buat Pengeluaran', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.cyan,
      ),
    );
  }

  // ─── NARROW: kolom tunggal (< 768px) ─────────────────────────────────────

  Widget _buildNarrowLayout() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSummaryCards(),
        const SizedBox(height: 20),
        _buildFilterSection(),
        const SizedBox(height: 20),
        _buildBreakdownSection(),
        const SizedBox(height: 20),
        _buildDetailsList(),
      ],
    );
  }

  // ─── WIDE: dua kolom (>= 768px) ──────────────────────────────────────────
  // Kiri: filter + breakdown  |  Kanan: summary cards + detail list

  Widget _buildWideLayout() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isExpanded = constraints.maxWidth >= 1060;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Panel kiri: Filter & Breakdown
            SizedBox(
              width: isExpanded ? 320 : 280,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildFilterSection(),
                  const SizedBox(height: 16),
                  _buildBreakdownSection(),
                ],
              ),
            ),
            const SizedBox(width: 20),
            // Panel kanan: Summary + Detail list
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildSummaryCards(),
                  const SizedBox(height: 20),
                  _buildDetailsList(),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  // ─── LOADING ──────────────────────────────────────────────────────────────

  Widget _buildLoadingState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(48.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: primaryColor, strokeWidth: 3),
            SizedBox(height: 16),
            Text(
              'Memuat laporan penyusutan...',
              style: TextStyle(color: Colors.grey[600], fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  // ─── SUMMARY CARDS ────────────────────────────────────────────────────────

  Widget _buildSummaryCards() {
    final summary = reportData['summary'] ?? {};
    final totalCount = summary['total_shrinkage_count'] ?? 0;
    final totalCost = summary['total_shrinkage_cost'] ?? 0;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _buildStatCard(
              title: 'Total Penyusutan',
              value: '$totalCount',
              icon: Icons.trending_down_rounded,
              color: Color(0xFFF59E0B),
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            child: _buildStatCard(
              title: 'Total Kerugian',
              value: formatter(totalCost.toDouble()),
              icon: Icons.money_off_rounded,
              color: Color(0xFFEF4444),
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
  }) {
    return Container(
      padding: EdgeInsets.all(16),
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
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 16),
          ),
          SizedBox(height: 12),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Colors.grey[800],
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              fontSize: 10,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  // ─── FILTER SECTION ───────────────────────────────────────────────────────

  Widget _buildFilterSection() {
    return Container(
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
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.filter_list_rounded, size: 18, color: primaryColor),
              SizedBox(width: 8),
              Text(
                'Filter Laporan',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[800],
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildDateField(
                  label: 'Dari Tanggal',
                  date: startDate,
                  onTap: _selectStartDate,
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: _buildDateField(
                  label: 'Hingga Tanggal',
                  date: endDate,
                  onTap: _selectEndDate,
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          Text(
            'Alasan Penyusutan',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.grey[700],
            ),
          ),
          SizedBox(height: 8),
          DropdownButtonFormField<String>(
            value: selectedReasonFilter,
            items:
                shrinkageReasons
                    .map(
                      (r) => DropdownMenuItem(
                        value: r,
                        child: Text(r, style: TextStyle(fontSize: 14)),
                      ),
                    )
                    .toList(),
            onChanged:
                (value) => setState(() {
                  selectedReasonFilter = value;
                  _filterShrinkages();
                }),
            decoration: InputDecoration(
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: Colors.grey[300]!),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: Colors.grey[300]!),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: primaryColor, width: 2),
              ),
              contentPadding: EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateField({
    required String label,
    required DateTime date,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey[300]!),
          borderRadius: BorderRadius.circular(10),
          color: Colors.grey[50],
        ),
        child: Row(
          children: [
            Icon(Icons.calendar_today_rounded, size: 16, color: primaryColor),
            SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(fontSize: 10, color: Colors.grey[600]),
                  ),
                  SizedBox(height: 2),
                  Text(
                    DateFormat('dd MMM yyyy').format(date),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey[800],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── BREAKDOWN ────────────────────────────────────────────────────────────

  Widget _buildBreakdownSection() {
    final byReason = reportData['summary']?['by_reason'] ?? {};
    final byType = reportData['summary']?['by_type'] ?? {};

    return Column(
      children: [
        if (byReason.isNotEmpty)
          _buildBreakdownCard(
            title: 'Breakdown Berdasarkan Alasan',
            icon: Icons.pie_chart_rounded,
            entries:
                byReason.entries
                    .map<Map<String, dynamic>>(
                      (e) => {
                        'label': e.key.toString().toUpperCase(),
                        'count': e.value['count'],
                        'total_cost': e.value['total_cost'],
                      },
                    )
                    .toList(),
          ),
        if (byReason.isNotEmpty && byType.isNotEmpty) SizedBox(height: 16),
        if (byType.isNotEmpty)
          _buildBreakdownCard(
            title: 'Breakdown Berdasarkan Tipe',
            icon: Icons.category_rounded,
            entries:
                byType.entries
                    .map<Map<String, dynamic>>(
                      (e) => {
                        'label':
                            e.key == 'product'
                                ? 'Produk (MTS)'
                                : 'Bahan Baku (MTO)',
                        'count': e.value['count'],
                        'total_cost': e.value['total_cost'],
                      },
                    )
                    .toList(),
          ),
      ],
    );
  }

  Widget _buildBreakdownCard({
    required String title,
    required IconData icon,
    required List<Map<String, dynamic>> entries,
  }) {
    return Container(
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
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: primaryColor),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[800],
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          ...entries.map(
            (entry) => Padding(
              padding: EdgeInsets.only(bottom: 12),
              child: Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey[200]!),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            entry['label'],
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                              color: Colors.grey[800],
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            '${entry['count']} kejadian',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      formatter(double.parse(entry['total_cost'].toString())),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: primaryColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── DETAILS LIST ─────────────────────────────────────────────────────────

  Widget _buildDetailsList() {
    if (shrinkageDetails.isEmpty) return _buildEmptyState();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(bottom: 12),
          child: Row(
            children: [
              Icon(Icons.list_alt_rounded, size: 18, color: primaryColor),
              SizedBox(width: 8),
              Text(
                'Detail Penyusutan (${shrinkageDetails.length})',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[800],
                ),
              ),
            ],
          ),
        ),
        // Grid responsif berdasarkan lebar area ini
        LayoutBuilder(
          builder: (ctx, cons) {
            final int cols =
                cons.maxWidth >= 800
                    ? 3
                    : cons.maxWidth >= 500
                    ? 2
                    : 1;

            if (cols == 1) {
              return ListView.builder(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                itemCount: shrinkageDetails.length,
                itemBuilder: (_, i) => _buildShrinkageCard(shrinkageDetails[i]),
              );
            }
            return GridView.builder(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: cols,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 1.2,
              ),
              itemCount: shrinkageDetails.length,
              itemBuilder: (_, i) => _buildShrinkageCard(shrinkageDetails[i]),
            );
          },
        ),
      ],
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
                color: backgroundLight,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.inbox_outlined, size: 80, color: primaryColor),
            ),
            const SizedBox(height: 24),
            Text(
              'Tidak Ada Data Penyusutan',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: darkColor,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Belum ada data penyusutan dalam periode ini',
              style: TextStyle(fontSize: 14, color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShrinkageCard(Map<String, dynamic> shrinkage) {
    final productName = shrinkage['product']['nama_product'] ?? 'Unknown';
    final variant = shrinkage['product_variant'];
    final variantName = variant != null ? ' (${variant['variant_name']})' : '';
    final reason = shrinkage['reason'];
    final quantity = shrinkage['quantity_lost'];
    final cost = shrinkage['total_cost'];
    final date = shrinkage['shrinkage_date'];
    final creatorName = shrinkage['creator']['name'] ?? 'Unknown';

    return GestureDetector(
      onTap:
          () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ShrinkageDetailPage(shrinkageId: shrinkage['id']),
            ),
          ),
      child: Container(
        margin: EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$productName$variantName',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                            color: Colors.black87,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(height: 6),
                        Row(
                          children: [
                            Icon(
                              Icons.calendar_today_rounded,
                              size: 12,
                              color: Colors.grey[500],
                            ),
                            SizedBox(width: 4),
                            Text(
                              DateFormat(
                                'dd MMM yyyy',
                              ).format(DateTime.parse(date)),
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 8),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: Color(0xFFF59E0B).withOpacity(0.15),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      reason.toString().toUpperCase(),
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFF59E0B),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12),
              Divider(height: 1, color: Colors.grey[200]),
              SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildInfoColumn(
                      icon: Icons.inventory_2_outlined,
                      label: 'Jumlah',
                      value: '$quantity unit',
                    ),
                  ),
                  Container(width: 1, height: 40, color: Colors.grey[200]),
                  Expanded(
                    child: _buildInfoColumn(
                      icon: Icons.payments_outlined,
                      label: 'Kerugian',
                      value: formatter(double.parse(cost.toString())),
                      valueColor: Color(0xFFEF4444),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12),
              Container(
                padding: EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.person_outline_rounded,
                      size: 14,
                      color: Colors.grey[600],
                    ),
                    SizedBox(width: 6),
                    Text(
                      'Pencatat: ',
                      style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                    ),
                    Expanded(
                      child: Text(
                        creatorName,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey[800],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoColumn({
    required IconData icon,
    required String label,
    required String value,
    Color? valueColor,
  }) {
    return Column(
      children: [
        Icon(icon, size: 18, color: Colors.grey[500]),
        SizedBox(height: 6),
        Text(label, style: TextStyle(fontSize: 10, color: Colors.grey[600])),
        SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 12,
            color: valueColor ?? Colors.grey[800],
          ),
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  String _getFriendlyError(String error) {
    if (error.contains('SocketException') ||
        error.contains('Failed host lookup') ||
        error.contains('ClientException')) {
      return 'Tidak ada koneksi internet. Periksa jaringan Anda.';
    }
    if (error.contains('timeout') || error.contains('TimeoutException')) {
      return 'Koneksi timeout. Coba lagi beberapa saat.';
    }
    return 'Terjadi kesalahan. Silakan coba lagi.';
  }
}
