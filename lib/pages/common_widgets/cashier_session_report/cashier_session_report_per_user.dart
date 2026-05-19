import 'dart:io';

import 'package:flutter/material.dart';
import 'package:pos/controller/cashier_session_report_controller.dart';
import 'package:pos/models/CashierSession.dart';
import 'package:pos/models/User.dart';
import 'package:pos/pages/common_widgets/cashier_session_report/detail_cashier_session_report.dart';
import 'package:pos/pages/common_widgets/cashier_session_report/widgets/cash_movement_sheet.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

class CashierSessionReportPerUser extends StatefulWidget {
  final Future<void> Function(String?, String?, [File?]) attemptCashIn;
  final Future<void> Function(String?, String?, [File?, String?])
  attemptCashOut;

  const CashierSessionReportPerUser({
    super.key,
    required this.attemptCashIn,
    required this.attemptCashOut,
  });

  @override
  State<CashierSessionReportPerUser> createState() =>
      _CashierSessionReportPerUserState();
}

class _CashierSessionReportPerUserState
    extends State<CashierSessionReportPerUser>
    with SingleTickerProviderStateMixin {
  final ScrollController _scrollController = ScrollController();
  late TabController _tabController;
  int _selectedTab = 0; // For desktop navigation

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final controller = Provider.of<CashierSessionReportController>(
        context,
        listen: false,
      );

      // ✅ Load Drift dulu — tidak ada await yang lama, langsung dapat data
      await controller.initFromLocal();

      await controller.fetchCurrentSession();
      await controller.fetchInitialHistory();
    });

    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    final controller = Provider.of<CashierSessionReportController>(
      context,
      listen: false,
    );

    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent * 0.9) {
      if (controller.hasMorePages &&
          !controller.isPaginating &&
          !controller.isLoading) {
        controller.loadMoreHistory();
      }
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  // Widget untuk Shift Saat Ini
  Widget _buildCurrentShiftTab(CashierSessionReportController controller) {
    if (controller.isLoading && controller.history.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: Colors.cyan[600]),
            const SizedBox(height: 16),
            Text(
              'Memuat data shift...',
              style: TextStyle(color: Colors.grey[600], fontSize: 14),
            ),
          ],
        ),
      );
    }

    // Gunakan current session lightweight endpoint
    final activeShift =
        controller.currentSession ??
        CashierSession(
          id: 0,
          shiftStartTime: DateTime.now(),
          startingCashAmount: 0,
          status: 'open',
          user: User(
            id: 1,
            role: 'cashier',
            name: "kasir",
            status: 'kasir',
            paymentDay: 2,
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          ),
          updatedAt: DateTime.now(),
          createdAt: DateTime.now(),
        );

    // Jika tidak ada shift aktif
    if (activeShift.id == 0) {
      return RefreshIndicator(
        onRefresh: () async {
          await controller.fetchCurrentSession();
          await controller.fetchInitialHistory();
        },
        color: Colors.cyan,
        backgroundColor: Colors.white,
        strokeWidth: 3.0,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            SizedBox(height: MediaQuery.of(context).size.height * 0.15),
            Center(
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(40),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.orange[100]!, Colors.orange[50]!],
                      ),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.event_busy_rounded,
                      size: 80,
                      color: Colors.orange[600],
                    ),
                  ),
                  const SizedBox(height: 32),
                  const Text(
                    'Tidak Ada Shift Aktif',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1F2937),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Anda belum memulai shift kasir.\nSilakan buka shift terlebih dahulu.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 15,
                      height: 1.6,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    // Tampilkan detail shift aktif
    return RefreshIndicator(
      onRefresh: () async {
        await controller.fetchCurrentSession();
        await controller.fetchInitialHistory();
      },
      color: Colors.cyan,
      backgroundColor: Colors.white,
      strokeWidth: 3.0,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Status Card
          Row(
            children: [
              // Cash In Button
              Expanded(
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => _showCashMovementDialog(context, 'in'),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.blue[50],
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.arrow_downward_rounded,
                              color: Colors.blue[600],
                              size: 28,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Cash In',
                            style: TextStyle(
                              color: Colors.blue[700],
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Uang Masuk',
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 12),

              // Cash Out Button
              Expanded(
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => _showCashMovementDialog(context, 'out'),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.orange[50],
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.arrow_upward_rounded,
                              color: Colors.orange[600],
                              size: 28,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Cash Out',
                            style: TextStyle(
                              color: Colors.orange[700],
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Uang Keluar',
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Informasi Waktu
          _buildSectionCard(
            title: 'Informasi Waktu',
            icon: Icons.schedule_rounded,
            iconColor: Colors.blue[600]!,
            children: [
              _buildDetailRow(
                'Tanggal Mulai',
                DateFormat(
                  'EEEE, dd MMMM yyyy',
                  'id_ID',
                ).format(activeShift.shiftStartTime),
                Icons.calendar_today_rounded,
                Colors.blue[600]!,
              ),
              const Divider(height: 32),
              _buildDetailRow(
                'Waktu Mulai',
                DateFormat(
                  'HH:mm:ss',
                  'id_ID',
                ).format(activeShift.shiftStartTime),
                Icons.login_rounded,
                Colors.green[600]!,
              ),
              const Divider(height: 32),
              _buildDetailRow(
                'Durasi Shift',
                _calculateDuration(activeShift.shiftStartTime),
                Icons.timer_rounded,
                Colors.orange[600]!,
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Statistik Transaksi
          _buildSectionCard(
            title: 'Statistik Transaksi',
            icon: Icons.bar_chart_rounded,
            iconColor: Colors.purple[600]!,
            children: [
              _buildStatisticRow(
                'Total Transaksi',
                '${activeShift.transaksi?.length ?? 0}',
                Icons.shopping_cart_rounded,
                Colors.cyan[600]!,
              ),
              const Divider(height: 32),
              _buildStatisticRow(
                'Status Shift',
                'Aktif',
                Icons.radio_button_checked_rounded,
                Colors.green[600]!,
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Tombol Lihat Detail
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder:
                        (_) => CashierSessionReportDetailPage(
                          sessionId: activeShift.id,
                          localSessionId: activeShift.localId,
                        ),
                  ),
                );
              },
              icon: const Icon(Icons.visibility_rounded),
              label: const Text(
                'Lihat Detail Lengkap',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.cyan[600],
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 2,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _calculateDuration(DateTime startTime) {
    final duration = DateTime.now().difference(startTime);
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    return '${hours}h ${minutes}m';
  }

  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required Color iconColor,
    required List<Widget> children,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: iconColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: iconColor, size: 24),
                ),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1F2937),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Column(children: children),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 20, color: color),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F2937),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatisticRow(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 20, color: color),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[700],
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildHistoryItem(CashierSession session) {
    final startDate = session.shiftStartTime;
    final endDate = session.shiftEndTime;
    final status = session.status;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            print('active shift id : ${session.id}');
            Navigator.of(context).push(
              MaterialPageRoute(
                builder:
                    (_) => CashierSessionReportDetailPage(
                      sessionId: session.id,
                      localSessionId: session.localId,
                    ),
              ),
            );
          },
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Colors.cyan[600]!, Colors.cyan[400]!],
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.receipt_long_rounded,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Sesi Kasir',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1F2937),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Icon(
                                Icons.calendar_today_rounded,
                                size: 14,
                                color: Colors.grey[500],
                              ),
                              const SizedBox(width: 4),
                              Text(
                                DateFormat(
                                  'dd MMM yyyy',
                                  'id_ID',
                                ).format(startDate),
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color:
                            status == 'closed'
                                ? Colors.green[50]
                                : Colors.orange[50],
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color:
                              status == 'closed'
                                  ? Colors.green[200]!
                                  : Colors.orange[200]!,
                        ),
                      ),
                      child: Text(
                        status == 'closed' ? 'Selesai' : 'Aktif',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color:
                              status == 'closed'
                                  ? Colors.green[700]
                                  : Colors.orange[700],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey[200]!),
                  ),
                  child: Column(
                    children: [
                      _buildInfoRow(
                        'Waktu Mulai',
                        DateFormat('HH:mm', 'id_ID').format(startDate),
                        Icons.login_rounded,
                        Colors.blue[600]!,
                      ),
                      if (status == 'closed') ...[
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Divider(height: 1, color: Colors.grey[300]),
                        ),
                        _buildInfoRow(
                          'Waktu Selesai',
                          DateFormat(
                            'HH:mm',
                            'id_ID',
                          ).format(endDate ?? DateTime.now()),
                          Icons.logout_rounded,
                          Colors.red[600]!,
                        ),
                      ],
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Divider(height: 1, color: Colors.grey[300]),
                      ),
                      _buildInfoRow(
                        'Total Transaksi',
                        '${session.transaksi?.length ?? 0} transaksi',
                        Icons.shopping_cart_rounded,
                        Colors.cyan[600]!,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, IconData icon, Color color) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 18, color: color),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHistoryStatusBanner(CashierSessionReportController controller) {
    final syncText =
        controller.lastHistorySyncAt != null
            ? DateFormat(
              'dd MMM yyyy HH:mm',
              'id_ID',
            ).format(controller.lastHistorySyncAt!)
            : '-';

    final isOffline = controller.isOfflineHistoryData;
    final color = isOffline ? Colors.orange : Colors.green;

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(
            isOffline ? Icons.wifi_off_rounded : Icons.cloud_done_rounded,
            size: 18,
            color: color,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              isOffline
                  ? 'Menampilkan data lokal • Sinkron terakhir: $syncText'
                  : 'Data tersinkron • Update terakhir: $syncText',
              style: TextStyle(
                fontSize: 12,
                color: color.withOpacity(0.95),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaginationErrorFooter(
    CashierSessionReportController controller,
  ) {
    final msg =
        controller.paginationErrorMessage ??
        'Koneksi tidak stabil. Data lanjutan belum termuat.';
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.orange[50],
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.orange[200]!),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline_rounded, color: Colors.orange[700], size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              msg,
              style: TextStyle(
                fontSize: 12,
                color: Colors.orange[800],
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(width: 8),
          TextButton(
            onPressed: controller.retryLoadMoreHistory,
            child: const Text('Coba Lagi'),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryTab(CashierSessionReportController controller) {
    if (controller.isLoading && controller.history.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: Colors.cyan[600]),
            const SizedBox(height: 16),
            Text(
              'Memuat riwayat sesi...',
              style: TextStyle(color: Colors.grey[600], fontSize: 14),
            ),
          ],
        ),
      );
    }

    if (controller.errorMessage != null && controller.history.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.red[50],
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.error_outline_rounded,
                  size: 64,
                  color: Colors.red[400],
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Gagal Memuat Data',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F2937),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                controller.errorMessage ?? 'Terjadi kesalahan',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey[600], height: 1.5),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed:
                    () => controller.fetchInitialHistory(isRefresh: true),
                icon: const Icon(Icons.refresh_rounded),
                label: const Text(
                  'Coba Lagi',
                  style: TextStyle(color: Colors.white),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.cyan[600],
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 14,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (controller.history.isEmpty) {
      return RefreshIndicator(
        onRefresh: () => controller.fetchInitialHistory(isRefresh: true),
        color: Colors.cyan,
        backgroundColor: Colors.white,
        strokeWidth: 3.0,
        child: ListView(
          children: [
            SizedBox(height: MediaQuery.of(context).size.height * 0.2),
            Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(32),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Colors.cyan[100]!, Colors.cyan[50]!],
                        ),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.receipt_long_rounded,
                        size: 80,
                        color: Colors.cyan[600],
                      ),
                    ),
                    const SizedBox(height: 32),
                    const Text(
                      'Belum Ada Riwayat',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1F2937),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Belum ada data riwayat pada perangkat ini.\nJika perangkat baru atau koneksi buruk, coba sinkronkan kembali.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey[600], height: 1.5),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed:
                          () => controller.fetchInitialHistory(isRefresh: true),
                      icon: const Icon(Icons.sync_rounded),
                      label: const Text('Coba Sinkronkan'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.cyan[600],
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    // Hitung jumlah item untuk sliver list
    final baseLength = controller.history.length;
    final hasLoadMore = controller.hasMorePages;
    final isPaginating = controller.isPaginating;
    final hasPaginationError = controller.paginationErrorMessage != null;

    // Extra slots: loading | error | load-more button | end-spacer
    int extraCount = 1; // selalu ada end-spacer
    if (isPaginating) extraCount++;
    if (hasPaginationError) extraCount++;
    if (hasLoadMore && !isPaginating && !hasPaginationError) extraCount++;

    final totalCount = baseLength + extraCount;

    return RefreshIndicator(
      onRefresh: () => controller.fetchInitialHistory(isRefresh: true),
      color: Colors.cyan,
      backgroundColor: Colors.white,
      strokeWidth: 3.0,
      child: CustomScrollView(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          // Banner status online/offline
          SliverToBoxAdapter(child: _buildHistoryStatusBanner(controller)),

          // List history items + footer
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate((context, index) {
                // Render session items
                if (index < baseLength) {
                  return _buildHistoryItem(controller.history[index]);
                }

                final extraIndex = index - baseLength;

                // Slot pertama extra: loading indicator saat paginating
                if (isPaginating && extraIndex == 0) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16.0),
                    child: Center(
                      child: Column(
                        children: [
                          SizedBox(
                            height: 24,
                            width: 24,
                            child: CircularProgressIndicator(
                              color: Colors.cyan[600],
                              strokeWidth: 3,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Memuat lebih banyak...',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                // Slot error pagination
                if (hasPaginationError) {
                  final errorSlotIndex = isPaginating ? 1 : 0;
                  if (extraIndex == errorSlotIndex) {
                    return _buildPaginationErrorFooter(controller);
                  }
                }

                // Slot load more button
                if (hasLoadMore &&
                    !isPaginating &&
                    !hasPaginationError &&
                    extraIndex == 0) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: OutlinedButton.icon(
                      onPressed: controller.loadMoreHistory,
                      icon: const Icon(Icons.expand_more_rounded),
                      label: const Text('Muat Data Lebih Lama'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.cyan[700],
                        side: BorderSide(color: Colors.cyan[200]!),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        minimumSize: const Size(double.infinity, 48),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  );
                }

                // End spacer
                return const SizedBox(height: 24);
              }, childCount: totalCount),
            ),
          ),
        ],
      ),
    );
  }

  // Desktop Sidebar Navigation
  Widget _buildDesktopSidebar() {
    return Container(
      width: 280,
      margin: EdgeInsets.only(top: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(2, 0),
          ),
        ],
      ),
      child: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.cyan[600]!, Colors.cyan[500]!],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.point_of_sale_rounded,
                      size: 40,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Sesi Kasir',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Kelola shift & riwayat',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.white.withOpacity(0.9),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            _buildSidebarItem(
              icon: Icons.access_time_rounded,
              label: 'Shift Saat Ini',
              isSelected: _selectedTab == 0,
              onTap: () => setState(() => _selectedTab = 0),
            ),
            _buildSidebarItem(
              icon: Icons.history_rounded,
              label: 'Riwayat Shift',
              isSelected: _selectedTab == 1,
              onTap: () => setState(() => _selectedTab = 1),
            ),
            // const Spacer(),
            // Padding(
            //   padding: const EdgeInsets.all(16),
            //   child: Text(
            //     'v1.0.0',
            //     style: TextStyle(fontSize: 12, color: Colors.grey[500]),
            //   ),
            // ),
          ],
        ),
      ),
    );
  }

  Widget _buildSidebarItem({
    required IconData icon,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: isSelected ? Colors.cyan[50] : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected ? Colors.cyan[200]! : Colors.transparent,
                width: 1.5,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  icon,
                  color: isSelected ? Colors.cyan[700] : Colors.grey[600],
                  size: 22,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight:
                          isSelected ? FontWeight.bold : FontWeight.w500,
                      color: isSelected ? Colors.cyan[700] : Colors.grey[700],
                    ),
                  ),
                ),
                if (isSelected)
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: Colors.cyan[600],
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width >= 600;
    final isTablet =
        MediaQuery.of(context).size.width >= 600 &&
        MediaQuery.of(context).size.width < 900;

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar:
          isDesktop
              ? AppBar(
                elevation: 0,
                title: const Text(
                  'Sesi Shift',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
                ),
                backgroundColor: Colors.cyan[600],
                foregroundColor: Colors.white,
                centerTitle: true,
                iconTheme: const IconThemeData(color: Colors.white),
              )
              : AppBar(
                elevation: 0,
                title: const Text(
                  'Sesi Shift',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
                ),
                backgroundColor: Colors.cyan[600],
                foregroundColor: Colors.white,
                centerTitle: true,
                iconTheme: const IconThemeData(color: Colors.white),
                bottom: TabBar(
                  controller: _tabController,
                  indicatorColor: Colors.white,
                  indicatorWeight: 3,
                  labelColor: Colors.white,
                  unselectedLabelColor: Colors.white70,
                  labelStyle: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: isTablet ? 14 : 15,
                  ),
                  unselectedLabelStyle: TextStyle(
                    fontWeight: FontWeight.normal,
                    fontSize: isTablet ? 14 : 15,
                  ),
                  tabs: const [
                    Tab(
                      icon: Icon(Icons.access_time_rounded),
                      text: 'Shift Saat Ini',
                    ),
                    Tab(
                      icon: Icon(Icons.history_rounded),
                      text: 'Riwayat Shift',
                    ),
                  ],
                ),
              ),
      body: Consumer<CashierSessionReportController>(
        builder: (context, controller, child) {
          if (isDesktop) {
            // Desktop Layout: Sidebar + Content
            return Row(
              children: [
                _buildDesktopSidebar(),
                Expanded(
                  child:
                      _selectedTab == 0
                          ? _buildCurrentShiftTab(controller)
                          : _buildHistoryTab(controller),
                ),
              ],
            );
          } else {
            // Mobile/Tablet Layout: TabBarView
            return TabBarView(
              controller: _tabController,
              children: [
                _buildCurrentShiftTab(controller),
                _buildHistoryTab(controller),
              ],
            );
          }
        },
      ),
    );
  }

  void _showCashMovementDialog(BuildContext context, String tipe) {
    showCashMovementSheet(
      context: context,
      tipe: tipe,
      attemptCashIn: widget.attemptCashIn,
      attemptCashOut: widget.attemptCashOut,
    );
  }
}
