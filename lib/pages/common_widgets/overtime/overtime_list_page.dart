import 'package:flutter/material.dart';
import 'package:pos/controller/overtime_controller.dart';
import 'package:pos/models/Overtime.dart';
import 'package:pos/pages/common_widgets/overtime/create_overtime_page.dart';
import 'package:pos/pages/common_widgets/overtime/overtime_detail_page.dart';
import 'package:pos/utils/secure_storage.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

class OvertimeListPage extends StatefulWidget {
  const OvertimeListPage({Key? key}) : super(key: key);

  @override
  State<OvertimeListPage> createState() => _OvertimeListPageState();
}

class _OvertimeListPageState extends State<OvertimeListPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int? _outletId;
  // bool _isGlobalUser = false;
  bool _isManager = false;
  String searchQuery = '';

  // Color scheme - konsisten dengan halaman lain
  static const Color primaryCyan = Color(0xFF00BCD4);
  static const Color darkCyan = Color(0xFF0097A7);
  static const Color backgroundCyan = Color(0xFFE0F7FA);

  // Breakpoints
  static const double drawerBreakpoint = 910;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _checkUserRole();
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

  Future<void> _checkUserRole() async {
    final storage = SecureStorage();
    final roleStr = await storage.read(key: 'user_role');
    final isGlobal = roleStr == 'owner' || roleStr == 'finance';
    final isManagerRole = roleStr == 'manager';

    setState(() {
      // _isGlobalUser = isGlobal;
      _isManager = isManagerRole;
    });

    // If global user, redirect to monitoring
    if (isGlobal && mounted) {
      Navigator.pushReplacementNamed(context, '/overtime/monitoring');
      return;
    }

    _loadData();
  }

  Future<void> _loadData() async {
    final controller = context.read<OvertimeController>();
    await controller.loadOvertimes(outletId: _outletId);
  }

  List<Overtime> _filterOvertimes(List<Overtime> overtimes) {
    if (searchQuery.isEmpty) return overtimes;

    return overtimes.where((overtime) {
      final date = DateFormat('dd MMM yyyy').format(overtime.overtimeDate);
      final outlet = overtime.outlet?.outletName.toLowerCase() ?? '';
      final notes = overtime.notes?.toLowerCase() ?? '';
      final query = searchQuery.toLowerCase();

      return date.toLowerCase().contains(query) ||
          outlet.contains(query) ||
          notes.contains(query);
    }).toList();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _buildAppBar(),
      body: _buildBody(),
      floatingActionButton: _buildFloatingActionButton(),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: const Text(
        'Lembur Saya',
        style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
      ),
      backgroundColor: primaryCyan,
      elevation: 4,
      iconTheme: const IconThemeData(color: Colors.white),
      actions: [
        // Approval button for Manager
        if (_isManager)
          IconButton(
            icon: const Icon(Icons.approval, color: Colors.white),
            tooltip: 'Approval Lembur',
            onPressed: () {
              Navigator.pushNamed(context, '/overtime/approvals');
            },
          ),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(48),
        child: Container(
          color: Colors.white,
          child: TabBar(
            controller: _tabController,
            labelColor: primaryCyan,
            unselectedLabelColor: Colors.grey,
            indicatorColor: primaryCyan,
            indicatorWeight: 3,
            labelStyle: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
            tabs: const [
              Tab(text: 'Semua'),
              Tab(text: 'Pending'),
              Tab(text: 'Disetujui'),
              Tab(text: 'Ditolak'),
            ],
          ),
        ),
      ),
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

    return Consumer<OvertimeController>(
      builder: (context, controller, _) {
        if (controller.isLoading) {
          return _buildLoadingState();
        }

        if (controller.error != null) {
          return _buildErrorState(controller.error!);
        }

        return TabBarView(
          controller: _tabController,
          children: [
            _buildOvertimeTab(controller.overtimes, padding),
            _buildOvertimeTab(controller.pendingOvertimes, padding),
            _buildOvertimeTab(controller.approvedOvertimes, padding),
            _buildOvertimeTab(controller.rejectedOvertimes, padding),
          ],
        );
      },
    );
  }

  Widget _buildOvertimeTab(List<Overtime> overtimes, double padding) {
    return RefreshIndicator(
      onRefresh: _loadData,
      color: primaryCyan,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Padding(
          padding: EdgeInsets.all(padding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildStatisticsSection(overtimes),
              const SizedBox(height: 20),
              _buildSearchBar(),
              const SizedBox(height: 20),
              _buildOvertimeContent(overtimes),
              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatisticsSection(List<Overtime> overtimes) {
    final totalCount = overtimes.length;
    final totalAmount = overtimes.fold<double>(
      0,
      (sum, overtime) => sum + (overtime.overtimeAmount),
    );
    final totalHours = overtimes.fold<double>(
      0,
      (sum, overtime) => sum + overtime.totalHours,
    );

    final crossAxisCount = _getCrossAxisCount(context);

    // Desktop: Grid 3 kolom
    if (crossAxisCount >= 3) {
      return GridView.count(
        crossAxisCount: 3,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        childAspectRatio: 2.8,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        children: [
          _buildStatCard(
            title: 'Total Lembur',
            value: totalCount.toString(),
            icon: Icons.work_history_rounded,
            color: const Color(0xFF3B82F6),
          ),
          _buildStatCard(
            title: 'Total Jam',
            value: '${totalHours.toStringAsFixed(1)} jam',
            icon: Icons.timer_rounded,
            color: const Color(0xFFF59E0B),
          ),
          _buildStatCard(
            title: 'Total Nilai',
            value: 'Rp ${NumberFormat('#,###').format(totalAmount)}',
            icon: Icons.payments_rounded,
            color: const Color(0xFF10B981),
          ),
        ],
      );
    }

    // Tablet/Mobile: Horizontal scroll
    return SizedBox(
      height: 110,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(vertical: 4),
        children: [
          SizedBox(
            width: 150,
            child: _buildStatCard(
              title: 'Total Lembur',
              value: totalCount.toString(),
              icon: Icons.work_history_rounded,
              color: const Color(0xFF3B82F6),
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 150,
            child: _buildStatCard(
              title: 'Total Jam',
              value: '${totalHours.toStringAsFixed(1)} jam',
              icon: Icons.timer_rounded,
              color: const Color(0xFFF59E0B),
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 150,
            child: _buildStatCard(
              title: 'Total Nilai',
              value: 'Rp ${NumberFormat('#,###').format(totalAmount)}',
              icon: Icons.payments_rounded,
              color: const Color(0xFF10B981),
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
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(icon, color: color, size: 16),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Colors.grey[800],
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            title,
            style: TextStyle(
              fontSize: 10,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      constraints: const BoxConstraints(maxWidth: 600),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        onChanged: (value) => setState(() => searchQuery = value),
        decoration: InputDecoration(
          hintText: 'Cari lembur...',
          hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14),
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: primaryCyan,
            size: 22,
          ),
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
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
        ),
      ),
    );
  }

  Widget _buildOvertimeContent(List<Overtime> overtimes) {
    final filtered = _filterOvertimes(overtimes);

    if (filtered.isEmpty) {
      return _buildEmptyStateContent();
    }

    final crossAxisCount = _getCrossAxisCount(context);

    if (crossAxisCount == 1) {
      return Column(
        children:
            filtered.map((overtime) => _buildOvertimeCard(overtime)).toList(),
      );
    } else {
      return GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossAxisCount,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 0.9,
        ),
        itemCount: filtered.length,
        itemBuilder: (context, index) {
          return _buildOvertimeCard(filtered[index]);
        },
      );
    }
  }

  Widget _buildEmptyStateContent() {
    return Container(
      constraints: BoxConstraints(
        minHeight: MediaQuery.of(context).size.height * 0.4,
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(32),
              decoration: const BoxDecoration(
                color: backgroundCyan,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.work_off_outlined,
                size: 80,
                color: primaryCyan,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Tidak Ada Data Lembur',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: darkCyan,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              searchQuery.isEmpty
                  ? 'Belum ada lembur yang tercatat'
                  : 'Lembur tidak ditemukan',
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
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(color: primaryCyan, strokeWidth: 3),
          const SizedBox(height: 16),
          Text(
            'Memuat data lembur...',
            style: TextStyle(color: Colors.grey[600], fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String error) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: Colors.red[50],
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.error_outline, size: 80, color: Colors.red[300]),
          ),
          const SizedBox(height: 24),
          Text(
            'Terjadi Kesalahan',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.red[700],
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
            onPressed: _loadData,
            icon: const Icon(Icons.refresh),
            label: const Text(
              'Coba Lagi',
              style: TextStyle(color: Colors.white),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryCyan,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOvertimeCard(Overtime overtime) {
    final statusColor = _getStatusColor(overtime.status);

    return GestureDetector(
      onTap: () {
        Navigator.of(context)
            .push(
              MaterialPageRoute(
                builder: (_) => OvertimeDetailPage(overtimeId: overtime.id),
              ),
            )
            .then((_) => _loadData());
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.1),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(10),
                  topRight: Radius.circular(10),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.calendar_today_outlined,
                        size: 16,
                        color: statusColor,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        DateFormat('dd MMM yyyy').format(overtime.overtimeDate),
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: statusColor,
                        ),
                      ),
                    ],
                  ),
                  _buildStatusBadge(overtime.status),
                ],
              ),
            ),

            // Content
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Time
                  Row(
                    children: [
                      Icon(
                        Icons.access_time_outlined,
                        size: 14,
                        color: Colors.grey[600],
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${overtime.startTime} - ${overtime.endTime}',
                        style: TextStyle(fontSize: 12, color: Colors.grey[800]),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Hours
                  Row(
                    children: [
                      Icon(
                        Icons.timer_outlined,
                        size: 14,
                        color: Colors.grey[600],
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${overtime.totalHours} jam (${overtime.multiplier}x)',
                        style: TextStyle(fontSize: 12, color: Colors.grey[800]),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),
                  Divider(height: 1, color: Colors.grey[200]),
                  const SizedBox(height: 12),

                  // Outlet & Amount
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Icon(
                              Icons.store_outlined,
                              size: 14,
                              color: Colors.grey[600],
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                overtime.outlet?.outletName ?? '-',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey[700],
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: primaryCyan.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          overtime.formattedAmount,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: primaryCyan,
                          ),
                        ),
                      ),
                    ],
                  ),

                  // Notes
                  if (overtime.notes != null && overtime.notes!.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.amber[50],
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: Colors.amber[200]!),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.notes_outlined,
                            size: 14,
                            color: Colors.amber[700],
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              overtime.notes!,
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.amber[900],
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  // Rejection Reason
                  if (overtime.rejectionReason != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.red[50],
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: Colors.red[200]!),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.info_outline,
                            size: 14,
                            color: Colors.red[700],
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              overtime.rejectionReason!,
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.red[900],
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    final color = _getStatusColor(status);
    final label = _getStatusLabel(status);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending':
        return const Color(0xFFF59E0B);
      case 'approved':
        return const Color(0xFF10B981);
      case 'rejected':
        return Colors.red;
      case 'paid':
        return const Color(0xFF3B82F6);
      default:
        return Colors.grey;
    }
  }

  String _getStatusLabel(String status) {
    switch (status) {
      case 'pending':
        return 'PENDING';
      case 'approved':
        return 'DISETUJUI';
      case 'rejected':
        return 'DITOLAK';
      case 'paid':
        return 'DIBAYAR';
      default:
        return status.toUpperCase();
    }
  }

  Widget _buildFloatingActionButton() {
    final width = MediaQuery.of(context).size.width;
    final showPermanentDrawer = _showPermanentDrawer(context);

    if (!showPermanentDrawer && width < 400) {
      return FloatingActionButton(
        onPressed: () {
          Navigator.of(context)
              .push(MaterialPageRoute(builder: (_) => CreateOvertimePage()))
              .then((_) => _loadData());
        },
        backgroundColor: primaryCyan,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add_rounded),
      );
    }

    return FloatingActionButton.extended(
      onPressed: () {
        Navigator.of(context)
            .push(MaterialPageRoute(builder: (_) => CreateOvertimePage()))
            .then((_) => _loadData());
      },
      backgroundColor: primaryCyan,
      foregroundColor: Colors.white,
      icon: const Icon(Icons.add_rounded, size: 20),
      label: const Text('Buat Lembur', style: TextStyle(fontSize: 14)),
    );
  }
}
