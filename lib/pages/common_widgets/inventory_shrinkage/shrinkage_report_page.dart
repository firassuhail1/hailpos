import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pos/models/Outlet.dart';
import 'package:pos/pages/common_widgets/drawer/common_drawer.dart';
import 'package:pos/pages/common_widgets/inventory_shrinkage/shrinkage_detail_page.dart';
import 'package:pos/services/product_services.dart';
import 'package:pos/services/services.dart';
import 'package:pos/utils/formatter.dart';

class ShrinkageReportPage extends StatefulWidget {
  const ShrinkageReportPage({super.key});

  @override
  State<ShrinkageReportPage> createState() => _ShrinkageReportPageState();
}

class _ShrinkageReportPageState extends State<ShrinkageReportPage> {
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

  // Color scheme - matching manajemen karyawan
  static const Color primaryColor = Colors.cyan;
  static const Color darkColor = Color.fromARGB(255, 2, 149, 168);
  static const Color backgroundLight = Color(0xFFFFF4F0);

  // Breakpoints
  static const double drawerBreakpoint = 910;

  @override
  void initState() {
    super.initState();
    selectedReasonFilter = 'All';
    _initializeAndFetchData();
  }

  bool _showPermanentDrawer(BuildContext context) {
    return MediaQuery.of(context).size.width >= drawerBreakpoint;
  }

  int _getCrossAxisCount(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final effectiveWidth = _showPermanentDrawer(context) ? width - 280 : width;

    if (effectiveWidth >= 1000) return 3;
    if (effectiveWidth >= 700) return 2;
    return 1;
  }

  Future<void> _initializeAndFetchData() async {
    final _outlet = await services.getOutlet();
    setState(() {
      outlet = _outlet!;
    });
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
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: startDate,
      firstDate: DateTime(2020),
      lastDate: endDate,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: primaryColor,
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        startDate = picked;
      });
      await _fetchShrinkageReport();
    }
  }

  Future<void> _selectEndDate() async {
    final now = DateTime.now();

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: endDate.isAfter(now) ? now : endDate, // ✅ clamp ke now
      firstDate: startDate,
      lastDate: now,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: primaryColor,
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        endDate = picked;
      });
      await _fetchShrinkageReport();
    }
  }

  @override
  Widget build(BuildContext context) {
    final showPermanentDrawer = _showPermanentDrawer(context);

    return Scaffold(
      backgroundColor: Colors.white,
      drawer:
          showPermanentDrawer
              ? null
              : CommonDrawer(currentRoute: 'shrinkage-report'),
      appBar: _buildAppBar(),
      body: Row(
        children: [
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
              child: CommonDrawer(currentRoute: 'shrinkage-report'),
            ),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    final showPermanentDrawer = _showPermanentDrawer(context);

    return AppBar(
      title: const Text(
        'Laporan Penyusutan Inventori',
        style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
      ),
      backgroundColor: primaryColor,
      elevation: 4,
      iconTheme: const IconThemeData(color: Colors.white),
      automaticallyImplyLeading: !showPermanentDrawer,
    );
  }

  Widget _buildBody() {
    final width = MediaQuery.of(context).size.width;
    final showPermanentDrawer = _showPermanentDrawer(context);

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
      onRefresh: _fetchShrinkageReport,
      color: Colors.cyan,
      backgroundColor: Colors.white, // Background spinner
      strokeWidth: 3.0,
      child: SingleChildScrollView(
        physics: AlwaysScrollableScrollPhysics(),
        child: Padding(
          padding: EdgeInsets.all(padding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (isLoading)
                _buildLoadingState()
              else ...[
                _buildSummaryCards(),
                const SizedBox(height: 20),
                _buildFilterSection(),
                const SizedBox(height: 20),
                _buildBreakdownSection(),
                const SizedBox(height: 20),
                _buildDetailsList(),
              ],
              const SizedBox(height: 80),
            ],
          ),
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

  Widget _buildSummaryCards() {
    final summary = reportData['summary'] ?? {};
    final totalCount = summary['total_shrinkage_count'] ?? 0;
    final totalCost = summary['total_shrinkage_cost'] ?? 0;

    final crossAxisCount = _getCrossAxisCount(context);

    if (crossAxisCount == 1) {
      // Mobile: Horizontal scroll
      return SizedBox(
        height: 125,
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.symmetric(vertical: 4),
          children: [
            SizedBox(
              width: 160,
              child: _buildStatCard(
                title: 'Total Penyusutan',
                value: '$totalCount',
                subtitle: 'unit',
                icon: Icons.trending_down_rounded,
                color: Color(0xFFF59E0B),
              ),
            ),
            SizedBox(width: 12),
            SizedBox(
              width: 160,
              child: _buildStatCard(
                title: 'Total Kerugian',
                value: formatter(totalCost.toDouble()),
                subtitle: 'Rp',
                icon: Icons.money_off_rounded,
                color: Color(0xFFEF4444),
              ),
            ),
          ],
        ),
      );
    }

    // Tablet/Desktop: Grid
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _buildStatCard(
              title: 'Total Penyusutan',
              value: '$totalCount',
              subtitle: 'unit',
              icon: Icons.trending_down_rounded,
              color: Color(0xFFF59E0B),
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            child: _buildStatCard(
              title: 'Total Kerugian',
              value: formatter(totalCost.toDouble()),
              subtitle: 'Rp',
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
    required String subtitle,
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
                      (reason) => DropdownMenuItem(
                        value: reason,
                        child: Text(reason, style: TextStyle(fontSize: 14)),
                      ),
                    )
                    .toList(),
            onChanged: (value) {
              setState(() {
                selectedReasonFilter = value;
                _filterShrinkages();
              });
            },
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

  Widget _buildBreakdownSection() {
    final byReason = reportData['summary']?['by_reason'] ?? {};
    final byType = reportData['summary']?['by_type'] ?? {};

    return Column(
      children: [
        if (byReason.isNotEmpty) _buildReasonBreakdown(byReason),
        if (byReason.isNotEmpty && byType.isNotEmpty) SizedBox(height: 16),
        if (byType.isNotEmpty) _buildTypeBreakdown(byType),
      ],
    );
  }

  Widget _buildReasonBreakdown(Map<dynamic, dynamic> byReason) {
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
              Icon(Icons.pie_chart_rounded, size: 18, color: primaryColor),
              SizedBox(width: 8),
              Text(
                'Breakdown Berdasarkan Alasan',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[800],
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          ...byReason.entries.map((entry) {
            final reason = entry.key;
            final data = entry.value;
            return Padding(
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
                            reason.toString().toUpperCase(),
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                              color: Colors.grey[800],
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            '${data['count']} kejadian',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      formatter(double.parse(data['total_cost'].toString())),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: primaryColor,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildTypeBreakdown(Map<dynamic, dynamic> byType) {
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
              Icon(Icons.category_rounded, size: 18, color: primaryColor),
              SizedBox(width: 8),
              Text(
                'Breakdown Berdasarkan Tipe',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[800],
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          ...byType.entries.map((entry) {
            final type =
                entry.key == 'product' ? 'Produk (MTS)' : 'Bahan Baku (MTO)';
            final data = entry.value;
            return Padding(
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
                            type,
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                              color: Colors.grey[800],
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            '${data['count']} kejadian',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      formatter(double.parse(data['total_cost'].toString())),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: primaryColor,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildDetailsList() {
    if (shrinkageDetails.isEmpty) {
      return _buildEmptyState();
    }

    final crossAxisCount = _getCrossAxisCount(context);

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
        if (crossAxisCount == 1)
          ListView.builder(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            itemCount: shrinkageDetails.length,
            itemBuilder: (context, index) {
              final shrinkage = shrinkageDetails[index];
              return _buildShrinkageCard(shrinkage);
            },
          )
        else
          GridView.builder(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 1.2,
            ),
            itemCount: shrinkageDetails.length,
            itemBuilder: (context, index) {
              final shrinkage = shrinkageDetails[index];
              return _buildShrinkageCard(shrinkage);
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
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ShrinkageDetailPage(shrinkageId: shrinkage['id']),
          ),
        );
      },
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
