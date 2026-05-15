import 'package:flutter/material.dart';
import 'package:pos/controller/attendance_controller.dart';
import 'package:pos/controller/leave_request_controller.dart';
import 'package:pos/models/Schedule.dart';
import 'package:pos/pages/common_widgets/attendance/leave_request_form.dart';
import 'package:pos/pages/common_widgets/attendance/leave_request_list.dart';
import 'package:pos/pages/common_widgets/drawer/karyawan_drawer.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:shimmer/shimmer.dart';

class KaryawanDashboard extends StatefulWidget {
  const KaryawanDashboard({super.key});

  @override
  State<KaryawanDashboard> createState() => _KaryawanDashboardState();
}

class _KaryawanDashboardState extends State<KaryawanDashboard> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<AttendanceController>(
        context,
        listen: false,
      ).fetchAttendanceStatus();
      Provider.of<LeaveRequestController>(
        context,
        listen: false,
      ).fetchStatistics();
    });
  }

  void _handleAttendanceAction(BuildContext context, String type) async {
    final notifier = Provider.of<AttendanceController>(context, listen: false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '${type == 'check_in' ? 'Check-in' : 'Check-out'} sedang diproses...',
        ),
      ),
    );

    String resultMessage = await notifier.processAttendance(type);

    ScaffoldMessenger.of(context).hideCurrentSnackBar();

    if (notifier.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Gagal: ${notifier.error!}',
            style: const TextStyle(color: Colors.white),
          ),
          backgroundColor: Colors.red,
        ),
      );
    } else if (resultMessage.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            resultMessage,
            style: const TextStyle(color: Colors.white),
          ),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      drawer: KaryawanDrawer(currentRoute: 'dashboard'),
      appBar: AppBar(
        title: const Text(
          'Dashboard Karyawan',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.cyan,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => LeaveRequestListPage()),
              );
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await Provider.of<AttendanceController>(
            context,
            listen: false,
          ).fetchAttendanceStatus();
          await Provider.of<LeaveRequestController>(
            context,
            listen: false,
          ).fetchStatistics();
        },
        color: Colors.cyan,
        backgroundColor: Colors.white,
        strokeWidth: 3.0,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final double width = constraints.maxWidth;

            // Hitung padding horizontal — di layar lebar konten di-center
            // dengan max content width ~1100px
            final double horizontalPadding =
                width > 1100
                    ? (width - 1100) / 2
                    : width > 600
                    ? 24.0
                    : 16.0;

            return SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.symmetric(
                horizontal: horizontalPadding,
                vertical: 16.0,
              ),
              child:
                  width >= 840 ? _buildWideLayout(width) : _buildNarrowLayout(),
            );
          },
        ),
      ),
    );
  }

  // ─── NARROW: kolom tunggal (< 840px) ─────────────────────────────────────

  Widget _buildNarrowLayout() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildWelcomeCard(),
        const SizedBox(height: 16),
        _buildLeaveStatisticsCard(),
        const SizedBox(height: 16),
        _buildScheduleSection(),
        const SizedBox(height: 20),
        _buildQuickActions(vertical: false),
      ],
    );
  }

  // ─── WIDE: dua kolom (>= 840px) ──────────────────────────────────────────

  Widget _buildWideLayout(double width) {
    // >= 1200: kolom kiri lebih dominan (flex 3:2)
    // 840–1199: proporsi seimbang (flex 5:3)
    final bool isExpanded = width >= 1200;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Kolom kiri: welcome card + jadwal & absensi
        Expanded(
          flex: isExpanded ? 3 : 5,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildWelcomeCard(),
              const SizedBox(height: 16),
              _buildScheduleSection(),
            ],
          ),
        ),
        const SizedBox(width: 20),
        // Kolom kanan: statistik izin + aksi cepat (vertikal)
        Expanded(
          flex: isExpanded ? 2 : 3,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildLeaveStatisticsCard(),
              const SizedBox(height: 16),
              _buildQuickActions(vertical: true),
            ],
          ),
        ),
      ],
    );
  }

  // ─── WELCOME CARD ─────────────────────────────────────────────────────────

  Widget _buildWelcomeCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.cyan.shade600, Colors.cyan.shade600],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.cyan.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 30,
            backgroundColor: Colors.white,
            child: Icon(Icons.person, size: 35, color: Colors.cyan),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Selamat Datang! 👋',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  DateFormat(
                    'EEEE, dd MMMM yyyy',
                    'id_ID',
                  ).format(DateTime.now()),
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─── LEAVE STATISTICS CARD ────────────────────────────────────────────────

  Widget _buildLeaveStatisticsCard() {
    return Consumer<LeaveRequestController>(
      builder: (context, controller, child) {
        final stats = controller.statistics;

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Statistik Izin Bulan Ini',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[800],
                    ),
                  ),
                  const Icon(
                    Icons.calendar_today,
                    color: Colors.cyan,
                    size: 20,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (controller.isLoading)
                _buildShimmerStatistics()
              else if (stats != null) ...[
                Row(
                  children: [
                    Expanded(
                      child: _buildStatItem(
                        icon: Icons.pending_actions,
                        label: 'Pending',
                        value: stats.pending.toString(),
                        color: Colors.orange,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildStatItem(
                        icon: Icons.check_circle,
                        label: 'Disetujui',
                        value: stats.approved.toString(),
                        color: Colors.green,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildStatItem(
                        icon: Icons.cancel,
                        label: 'Ditolak',
                        value: stats.rejected.toString(),
                        color: Colors.red,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildStatItem(
                        icon: Icons.event_available,
                        label: 'Total Hari',
                        value: '${stats.totalDaysTaken} hari',
                        color: Colors.blue,
                      ),
                    ),
                  ],
                ),
              ] else
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.orange.withOpacity(0.2)),
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: Colors.orange.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.wifi_off_rounded,
                          color: Colors.orange,
                          size: 24,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Tidak dapat memuat data',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey[800],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Gagal terhubung ke server. Periksa koneksi internet Anda dan coba lagi.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[500],
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () => controller.fetchStatistics(),
                          icon: const Icon(Icons.refresh_rounded, size: 16),
                          label: const Text('Coba Lagi'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.orange,
                            side: const BorderSide(color: Colors.orange),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(label, style: TextStyle(fontSize: 11, color: Colors.grey[600])),
        ],
      ),
    );
  }

  // ─── SCHEDULE SECTION ─────────────────────────────────────────────────────

  Widget _buildScheduleSection() {
    return Consumer<AttendanceController>(
      builder: (context, notifier, child) {
        if (notifier.isLoading && notifier.status == null) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Jadwal & Absensi',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              _buildShimmerScheduleCard(),
            ],
          );
        }

        if (notifier.error != null && notifier.status == null) {
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.red.shade50,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Text(
              'Gagal menghubungkan ke server',
              style: TextStyle(color: Colors.red),
              textAlign: TextAlign.center,
            ),
          );
        }

        final status = notifier.status;
        final schedule = status?.schedule;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Jadwal & Absensi',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            _buildScheduleCard(schedule, status?.message),
            const SizedBox(height: 16),
            if (status?.canCheckIn == true)
              _ActionButton(
                label: 'CHECK-IN SEKARANG',
                icon: Icons.login,
                color: Colors.blue.shade700,
                onPressed:
                    notifier.isLoading
                        ? null
                        : () => _handleAttendanceAction(context, 'check_in'),
              ),
            if (status?.canCheckOut == true)
              _ActionButton(
                label: 'CHECK-OUT SEKARANG',
                icon: Icons.logout,
                color: Colors.orange.shade700,
                onPressed:
                    notifier.isLoading
                        ? null
                        : () => _handleAttendanceAction(context, 'check_out'),
              ),
            if (status?.canCheckIn == false && status?.canCheckOut == false)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.grey[600]),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Shift selesai atau tidak ada shift hari ini',
                        style: TextStyle(color: Colors.grey[700]),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildScheduleCard(Schedule? schedule, String? message) {
    if (schedule == null) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.orange.shade50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.orange.shade200),
        ),
        child: Row(
          children: [
            Icon(Icons.event_busy, color: Colors.orange.shade700),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message ?? 'Tidak ada jadwal shift hari ini',
                style: TextStyle(
                  color: Colors.orange.shade900,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      );
    }

    final timeFormat = DateFormat('HH:mm');
    final checkInTime =
        schedule.checkInTime != null
            ? timeFormat.format(DateTime.parse(schedule.checkInTime!))
            : '-';
    final checkOutTime =
        schedule.checkOutTime != null
            ? timeFormat.format(DateTime.parse(schedule.checkOutTime!))
            : '-';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.cyan.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.schedule, color: Colors.cyan, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      schedule.outletName ?? 'N/A',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      '${schedule.plannedStart} - ${schedule.plannedEnd}',
                      style: TextStyle(color: Colors.grey[600], fontSize: 13),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: _getStatusColor(schedule.status).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  schedule.status.toUpperCase(),
                  style: TextStyle(
                    color: _getStatusColor(schedule.status),
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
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
                    Text(
                      'Check-In',
                      style: TextStyle(color: Colors.grey[600], fontSize: 12),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      checkInTime,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color:
                            schedule.checkInTime == null
                                ? Colors.grey
                                : Colors.green,
                      ),
                    ),
                  ],
                ),
              ),
              Container(height: 40, width: 1, color: Colors.grey[300]),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Check-Out',
                      style: TextStyle(color: Colors.grey[600], fontSize: 12),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      checkOutTime,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color:
                            schedule.checkOutTime == null
                                ? Colors.grey
                                : Colors.orange,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (message != null && message.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                message,
                style: TextStyle(color: Colors.blue.shade800, fontSize: 12),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ─── QUICK ACTIONS ────────────────────────────────────────────────────────

  /// [vertical] true → kartu ditumpuk vertikal (untuk kolom kanan di wide layout)
  /// [vertical] false → kartu berdampingan horizontal (untuk narrow layout)
  Widget _buildQuickActions({required bool vertical}) {
    final ajukanCard = _buildQuickActionCard(
      icon: Icons.event_note,
      label: 'Ajukan Izin',
      color: Colors.purple,
      onTap: () async {
        final result = await Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => LeaveRequestFormPage()),
        );
        if (result == true) {
          Provider.of<LeaveRequestController>(
            context,
            listen: false,
          ).fetchStatistics();
        }
      },
    );

    final riwayatCard = _buildQuickActionCard(
      icon: Icons.history,
      label: 'Riwayat Izin',
      color: Colors.teal,
      onTap:
          () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => LeaveRequestListPage()),
          ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Aksi Cepat',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        vertical
            ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [ajukanCard, const SizedBox(height: 12), riwayatCard],
            )
            : Row(
              children: [
                Expanded(child: ajukanCard),
                const SizedBox(width: 12),
                Expanded(child: riwayatCard),
              ],
            ),
      ],
    );
  }

  Widget _buildQuickActionCard({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  // ─── SHIMMER ─────────────────────────────────────────────────────────────

  Widget _buildShimmerStatistics() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: _buildShimmerStatItem()),
              const SizedBox(width: 12),
              Expanded(child: _buildShimmerStatItem()),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _buildShimmerStatItem()),
              const SizedBox(width: 12),
              Expanded(child: _buildShimmerStatItem()),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildShimmerScheduleCard() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: double.infinity,
                        height: 16,
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        width: 120,
                        height: 12,
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 60,
                  height: 24,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(height: 1, color: Colors.grey[300]),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 60,
                        height: 12,
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        width: 50,
                        height: 20,
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(height: 40, width: 1, color: Colors.grey[300]),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 60,
                        height: 12,
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        width: 50,
                        height: 20,
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShimmerStatItem() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            width: 40,
            height: 20,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(height: 4),
          Container(
            width: 60,
            height: 12,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return Colors.green;
      case 'planned':
        return Colors.blue;
      case 'canceled':
        return Colors.red;
      case 'absent':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }
}

// ─── ACTION BUTTON ────────────────────────────────────────────────────────────

class _ActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback? onPressed;

  const _ActionButton({
    required this.label,
    required this.icon,
    required this.color,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, color: Colors.white),
        label: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14.0),
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 16,
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          minimumSize: const Size(double.infinity, 0),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          elevation: 3,
        ),
      ),
    );
  }
}
