import 'package:flutter/material.dart';
import 'package:pos/controller/owner_cashier_session_report_controller.dart';
import 'package:pos/models/CashierSessionReport.dart';
import 'package:pos/pages/common_widgets/cashier_session_report/detail_cashier_session_report.dart';
import 'package:pos/pages/owner/screens/drawer/owner_drawer.dart';
import 'package:pos/utils/formatter.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

class OwnerCashierSessionReportPage extends StatefulWidget {
  const OwnerCashierSessionReportPage({Key? key}) : super(key: key);

  @override
  State<OwnerCashierSessionReportPage> createState() =>
      _OwnerCashierSessionReportPageState();
}

class _OwnerCashierSessionReportPageState
    extends State<OwnerCashierSessionReportPage> {
  final ScrollController _scrollController = ScrollController();
  final currencyFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  // Cyan Theme Colors
  static const Color primaryCyan = Color(0xFF00BCD4);
  static const Color lightCyan = Color(0xFFE0F7FA);
  static const Color darkCyan = Color(0xFF0097A7);

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent * 0.9) {
      final controller = context.read<OwnerCashierSessionReportController>();
      if (!controller.isLoadingMore && controller.hasMorePages) {
        controller.loadMoreSessions();
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _initializeData();
  }

  Future<void> _initializeData() async {
    final controller = context.read<OwnerCashierSessionReportController>();

    await controller.setFilterToday();
    await controller.loadOutlets();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<OwnerCashierSessionReportController>(
        context,
        listen: false,
      ).loadSessions();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        title: Text(
          'Shift Report',
          style: TextStyle(
            color: Colors.grey[800],
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          Container(
            margin: EdgeInsets.only(right: 8),
            child: IconButton(
              icon: Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: lightCyan,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.filter_list, color: primaryCyan, size: 20),
              ),
              onPressed: _showFilterDialog,
            ),
          ),
          Container(
            margin: EdgeInsets.only(right: 12),
            child: IconButton(
              icon: Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: lightCyan,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.refresh, color: primaryCyan, size: 20),
              ),
              onPressed: () {
                context.read<OwnerCashierSessionReportController>().refresh();
              },
            ),
          ),
        ],
      ),
      drawer: OwnerDrawer(currentRoute: 'shift_report'),
      body: Consumer<OwnerCashierSessionReportController>(
        builder: (context, controller, child) {
          if (controller.isLoading && controller.sessions.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: primaryCyan),
                  SizedBox(height: 16),
                  Text(
                    'Memuat data...',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ],
              ),
            );
          }

          if (controller.errorMessage != null && controller.sessions.isEmpty) {
            return _buildErrorView(controller);
          }

          return RefreshIndicator(
            color: Colors.cyan,
            backgroundColor: Colors.white,
            strokeWidth: 3.0,
            onRefresh: controller.refresh,
            child: CustomScrollView(
              controller: _scrollController,
              slivers: [
                SliverToBoxAdapter(
                  child: Column(
                    children: [
                      _buildOutletSelector(controller),
                      _buildFilterChips(controller),
                      if (controller.sessions.isEmpty) _buildEmptyView(),
                      if (controller.sessions.isNotEmpty)
                        _buildSummaryCard(controller),
                    ],
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.all(16),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        if (index == controller.groupedSessions.length) {
                          return Center(
                            child: Padding(
                              padding: EdgeInsets.all(16),
                              child: CircularProgressIndicator(
                                color: primaryCyan,
                              ),
                            ),
                          );
                        }

                        final dateKey = controller.groupedSessions.keys
                            .elementAt(index);
                        final sessionsForDate =
                            controller.groupedSessions[dateKey]!;

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildDateHeader(controller, dateKey),
                            ...sessionsForDate.map(
                              (session) => _buildSessionCard(session),
                            ),
                            const SizedBox(height: 16),
                          ],
                        );
                      },
                      childCount:
                          controller.groupedSessions.length +
                          (controller.isLoadingMore ? 1 : 0),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildOutletSelector(OwnerCashierSessionReportController controller) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.store, size: 18, color: darkCyan),
              SizedBox(width: 8),
              Text(
                'Pilih Outlet',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[800],
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildOutletChip(
                  'Semua Outlet',
                  controller.selectedOutletId == null,
                  () => controller.selectOutlet(null),
                ),
                SizedBox(width: 8),
                ...controller.outlets.map((outlet) {
                  return Padding(
                    padding: EdgeInsets.only(right: 8),
                    child: _buildOutletChip(
                      outlet.outletName,
                      controller.selectedOutletId == outlet.id,
                      () => controller.selectOutlet(outlet.id),
                    ),
                  );
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOutletChip(String label, bool isSelected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? primaryCyan : Colors.grey[100],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? primaryCyan : Colors.grey[300]!,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.grey[700],
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  Widget _buildFilterChips(OwnerCashierSessionReportController controller) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.calendar_today, size: 18, color: darkCyan),
              SizedBox(width: 8),
              Text(
                'Periode',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[800],
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildChip(
                  'Hari Ini',
                  controller.filterType == 'today',
                  Icons.today,
                  () => controller.setFilterToday(),
                ),
                const SizedBox(width: 8),
                _buildChip(
                  'Minggu Ini',
                  controller.filterType == 'week',
                  Icons.view_week,
                  () => controller.setFilterThisWeek(),
                ),
                const SizedBox(width: 8),
                _buildChip(
                  'Bulan Ini',
                  controller.filterType == 'month',
                  Icons.calendar_month,
                  () => controller.setFilterThisMonth(),
                ),
                const SizedBox(width: 8),
                _buildChip(
                  'Kustom',
                  controller.filterType == 'custom',
                  Icons.date_range,
                  () => _showCustomDatePicker(controller),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChip(
    String label,
    bool isSelected,
    IconData icon,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? primaryCyan : Colors.grey[100],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? primaryCyan : Colors.grey[300]!,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16,
              color: isSelected ? Colors.white : Colors.grey[600],
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.grey[700],
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard(OwnerCashierSessionReportController controller) {
    final stats = controller.getSummaryStats();

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: lightCyan,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.analytics, color: primaryCyan, size: 20),
              ),
              SizedBox(width: 12),
              Text(
                'Ringkasan',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[800],
                ),
              ),
            ],
          ),
          SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _buildStatItem(
                  'Total Sesi',
                  '${stats['total_sessions']}',
                  Icons.receipt_long,
                  primaryCyan,
                ),
              ),
              Container(
                width: 1,
                height: 60,
                margin: EdgeInsets.symmetric(horizontal: 8),
                color: Colors.grey[200],
              ),
              Expanded(
                child: _buildStatItem(
                  'Total Penjualan',
                  shortFormatter(stats['total_sales']),
                  Icons.payments,
                  Color(0xFF4CAF50),
                ),
              ),
              Container(
                width: 1,
                height: 60,
                margin: EdgeInsets.symmetric(horizontal: 8),
                color: Colors.grey[200],
              ),
              Expanded(
                child: _buildStatItem(
                  'Ada Selisih',
                  '${stats['sessions_with_difference']}',
                  Icons.warning_amber_rounded,
                  Color(0xFFFF9800),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Column(
      children: [
        Container(
          padding: EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, size: 24, color: color),
        ),
        const SizedBox(height: 10),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(fontSize: 12, color: Colors.grey[600]),
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  Widget _buildDateHeader(
    OwnerCashierSessionReportController controller,
    String dateKey,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: lightCyan,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: primaryCyan.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(Icons.calendar_today, size: 18, color: darkCyan),
          const SizedBox(width: 10),
          Text(
            controller.getFormattedDateHeader(dateKey),
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: darkCyan,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSessionCard(CashierSessionItem session) {
    final startTime = DateFormat(
      'HH:mm',
    ).format(DateTime.parse(session.shiftStartTime));
    final endTime =
        session.shiftEndTime != null
            ? DateFormat(
              'HH:mm',
            ).format(DateTime.parse(session.shiftEndTime ?? ""))
            : '-';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder:
                    (context) => CashierSessionReportDetailPage(
                      sessionId: session.id,
                      outletId: session.outletId ?? 1,
                    ),
              ),
            );
          },
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: lightCyan,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: primaryCyan.withOpacity(0.3),
                          width: 2,
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child:
                            session.cashierImage != null
                                ? Image.network(
                                  session.cashierImage!,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Icon(
                                      Icons.person,
                                      color: primaryCyan,
                                      size: 28,
                                    );
                                  },
                                )
                                : Icon(
                                  Icons.person,
                                  color: primaryCyan,
                                  size: 28,
                                ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            session.cashierName,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Colors.grey[800],
                            ),
                          ),
                          SizedBox(height: 4),
                          Row(
                            children: [
                              Icon(
                                Icons.store,
                                size: 14,
                                color: Colors.grey[500],
                              ),
                              SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  session.outletName ?? '-',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[600],
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 4),
                          Row(
                            children: [
                              Icon(
                                Icons.access_time,
                                size: 14,
                                color: Colors.grey[500],
                              ),
                              SizedBox(width: 4),
                              Text(
                                '$startTime - $endTime',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.grey[600],
                                ),
                              ),
                              SizedBox(width: 8),
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.grey[100],
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  '${session.durationHours.toStringAsFixed(1)}h',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.grey[700],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    if (session.status == "closed") _buildStatusBadge(session),
                    if (session.status == "open")
                      _buildStatusBadgeOpen(session),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Divider(height: 1, color: Colors.grey[200]),
                ),
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Color(0xFF4CAF50).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.payments,
                                  size: 16,
                                  color: Color(0xFF4CAF50),
                                ),
                                SizedBox(width: 6),
                                Text(
                                  'Total Penjualan',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[700],
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 6),
                            Text(
                              currencyFormat.format(session.totalSales),
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF4CAF50),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (session.hasDifference) ...[
                      SizedBox(width: 12),
                      Expanded(
                        child: Container(
                          padding: EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: (session.cashDifference > 0
                                    ? Color(0xFF4CAF50)
                                    : Color(0xFFF44336))
                                .withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    session.cashDifference > 0
                                        ? Icons.arrow_upward
                                        : Icons.arrow_downward,
                                    size: 16,
                                    color:
                                        session.cashDifference > 0
                                            ? Color(0xFF4CAF50)
                                            : Color(0xFFF44336),
                                  ),
                                  SizedBox(width: 6),
                                  Text(
                                    'Selisih',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey[700],
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 6),
                              Text(
                                currencyFormat.format(
                                  session.cashDifference.abs(),
                                ),
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color:
                                      session.cashDifference > 0
                                          ? Color(0xFF4CAF50)
                                          : Color(0xFFF44336),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBadge(session) {
    final isAman = !session.hasDifference;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color:
            isAman
                ? Color(0xFF4CAF50).withOpacity(0.1)
                : Color.fromARGB(255, 255, 47, 0).withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isAman ? Icons.check_circle : Icons.warning_amber_rounded,
            size: 16,
            color: isAman ? Color(0xFF4CAF50) : Color.fromARGB(255, 255, 47, 0),
          ),
          const SizedBox(width: 6),
          Text(
            isAman ? 'Aman' : 'Selisih',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color:
                  isAman ? Color(0xFF4CAF50) : Color.fromARGB(255, 255, 47, 0),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadgeOpen(session) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Color(0xFFFF9800).withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.warning_amber_rounded, size: 16, color: Color(0xFFFF9800)),
          const SizedBox(width: 6),
          Text(
            'Open',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Color(0xFFFF9800),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyView() {
    return Center(
      child: Container(
        margin: EdgeInsets.all(32),
        padding: EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: lightCyan,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.receipt_long, size: 48, color: primaryCyan),
            ),
            SizedBox(height: 16),
            Text(
              'Belum Ada Data',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Belum ada sesi kasir pada periode ini',
              style: TextStyle(color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorView(OwnerCashierSessionReportController controller) {
    return Center(
      child: Container(
        margin: EdgeInsets.all(32),
        padding: EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.red[50],
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.error_outline,
                size: 48,
                color: Colors.red[400],
              ),
            ),
            SizedBox(height: 16),
            Text(
              'Gagal Memuat Data',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
            ),
            SizedBox(height: 8),
            Text(
              controller.errorMessage ?? 'Terjadi kesalahan',
              style: TextStyle(color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: controller.refresh,
              icon: Icon(Icons.refresh),
              label: Text('Coba Lagi'),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryCyan,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showFilterDialog() {
    final controller = context.read<OwnerCashierSessionReportController>();

    showDialog(
      context: context,
      builder:
          (context) => Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            child: Container(
              padding: EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: lightCyan,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          Icons.filter_list,
                          color: primaryCyan,
                          size: 24,
                        ),
                      ),
                      SizedBox(width: 12),
                      Text(
                        'Filter Periode',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey[800],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 24),
                  _buildFilterDialogOption(
                    'Hari Ini',
                    Icons.today,
                    controller.filterType == 'today',
                    () {
                      Navigator.pop(context);
                      controller.setFilterToday();
                    },
                  ),
                  _buildFilterDialogOption(
                    'Minggu Ini',
                    Icons.view_week,
                    controller.filterType == 'week',
                    () {
                      Navigator.pop(context);
                      controller.setFilterThisWeek();
                    },
                  ),
                  _buildFilterDialogOption(
                    'Bulan Ini',
                    Icons.calendar_month,
                    controller.filterType == 'month',
                    () {
                      Navigator.pop(context);
                      controller.setFilterThisMonth();
                    },
                  ),
                  _buildFilterDialogOption(
                    'Pilih Tanggal',
                    Icons.date_range,
                    controller.filterType == 'custom',
                    () {
                      Navigator.pop(context);
                      _showCustomDatePicker(controller);
                    },
                  ),
                  SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text(
                          'TUTUP',
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
    );
  }

  Widget _buildFilterDialogOption(
    String label,
    IconData icon,
    bool isSelected,
    VoidCallback onTap,
  ) {
    return Container(
      margin: EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: isSelected ? lightCyan : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isSelected ? primaryCyan : Colors.grey[300]!,
          width: isSelected ? 2 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Icon(
                icon,
                color: isSelected ? primaryCyan : Colors.grey[600],
                size: 20,
              ),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight:
                        isSelected ? FontWeight.w600 : FontWeight.normal,
                    color: isSelected ? darkCyan : Colors.grey[700],
                  ),
                ),
              ),
              if (isSelected)
                Icon(Icons.check_circle, color: primaryCyan, size: 20),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showCustomDatePicker(
    OwnerCashierSessionReportController controller,
  ) async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange:
          controller.startDate != null && controller.endDate != null
              ? DateTimeRange(
                start: controller.startDate!,
                end: controller.endDate!,
              )
              : null,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: primaryCyan,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Colors.grey[800]!,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      await controller.setCustomFilter(picked.start, picked.end);
    }
  }
}
