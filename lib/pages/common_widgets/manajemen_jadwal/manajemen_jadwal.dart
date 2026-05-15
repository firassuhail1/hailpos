import 'package:flutter/material.dart';
import 'package:pos/controller/jadwal_controller.dart';
import 'package:pos/pages/common_widgets/drawer/common_drawer.dart';
import 'package:provider/provider.dart';
import 'package:pos/models/schedule.dart';
import 'package:pos/pages/common_widgets/manajemen_jadwal/edit_shift.dart';
import 'package:pos/pages/common_widgets/manajemen_jadwal/manajemen_template_jadwal.dart';
import 'package:pos/pages/common_widgets/manajemen_jadwal/manajemen_shift.dart';

class ManajemenJadwal extends StatefulWidget {
  const ManajemenJadwal({super.key});

  @override
  State<ManajemenJadwal> createState() => _ManajemenJadwalState();
}

class _ManajemenJadwalState extends State<ManajemenJadwal> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<JadwalController>().initialize();
    });
  }

  void _showSnackBar(String message, {bool isError = false}) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(
                isError
                    ? Icons.error_outline_rounded
                    : Icons.check_circle_outline,
                color: Colors.white,
                size: 20,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(isError ? _getFriendlyError(message) : message),
              ),
            ],
          ),
          backgroundColor: isError ? Colors.red[700] : Colors.green[600],
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          margin: const EdgeInsets.all(16),
        ),
      );
    }
  }

  Future<void> _handleGenerate() async {
    final controller = context.read<JadwalController>();

    // Tampilkan dialog konfirmasi
    final confirm = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: Row(
              children: [
                Icon(Icons.auto_awesome, color: Color(0xFF00BCD4)),
                SizedBox(width: 12),
                Text('Generate Jadwal'),
              ],
            ),
            content: Text(
              'Generate jadwal untuk minggu ini berdasarkan template yang tersedia?',
              style: TextStyle(fontSize: 15),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text('Batal', style: TextStyle(color: Colors.grey[700])),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFF00BCD4),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text('Generate', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
    );

    if (confirm == true) {
      final success = await controller.generateSchedules();

      if (success) {
        _showSnackBar('✓ Jadwal berhasil di-generate!');
      } else if (controller.errorMessage != null) {
        _showSnackBar(controller.errorMessage!, isError: true);
      }
    }
  }

  void _navigateToTemplateJadwal() {
    final controller = context.read<JadwalController>();
    if (controller.outlet != null) {
      Navigator.of(context)
          .push(
            MaterialPageRoute(
              builder:
                  (_) =>
                      ManajemenTemplateJadwal(outletId: controller.outlet!.id),
            ),
          )
          .then((_) => controller.fetchSchedules());
    }
  }

  void _navigateToManajemenShift() {
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const ManajemenShift()))
        .then((_) => context.read<JadwalController>().fetchSchedules());
  }

  void _showMoreOptions() {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder:
          (context) => Container(
            padding: EdgeInsets.symmetric(vertical: 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                SizedBox(height: 20),
                ListTile(
                  leading: Container(
                    padding: EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Color(0xFF00BCD4).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(Icons.schedule, color: Color(0xFF00BCD4)),
                  ),
                  title: Text('Manajemen Template'),
                  subtitle: Text('Atur template jadwal mingguan'),
                  onTap: () {
                    Navigator.pop(context);
                    _navigateToTemplateJadwal();
                  },
                ),
                ListTile(
                  leading: Container(
                    padding: EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Color(0xFFF59E0B).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(Icons.access_time, color: Color(0xFFF59E0B)),
                  ),
                  title: Text('Manajemen Shift'),
                  subtitle: Text('Atur waktu dan tipe shift'),
                  onTap: () {
                    Navigator.pop(context);
                    _navigateToManajemenShift();
                  },
                ),
                ListTile(
                  leading: Container(
                    padding: EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Color(0xFF10B981).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(Icons.auto_awesome, color: Color(0xFF10B981)),
                  ),
                  title: Text('Generate Jadwal'),
                  subtitle: Text('Buat jadwal otomatis dari template'),
                  onTap: () {
                    Navigator.pop(context);
                    _handleGenerate();
                  },
                ),
              ],
            ),
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      drawer: CommonDrawer(currentRoute: 'jadwal'),
      appBar: _buildAppBar(),
      body: _buildBody(),
      floatingActionButton: _buildFAB(),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: const Text(
        'Manajemen Jadwal',
        style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
      ),
      backgroundColor: const Color(0xFF00BCD4),
      elevation: 0,
      iconTheme: const IconThemeData(color: Colors.white),
      actions: [
        IconButton(
          icon: const Icon(Icons.refresh, color: Colors.white),
          onPressed: () => context.read<JadwalController>().fetchSchedules(),
          tooltip: 'Refresh',
        ),
        IconButton(
          icon: const Icon(Icons.more_vert, color: Colors.white),
          onPressed: _showMoreOptions,
          tooltip: 'Opsi Lainnya',
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildFAB() {
    return FloatingActionButton.extended(
      onPressed: _handleGenerate,
      backgroundColor: const Color(0xFF00BCD4),
      icon: const Icon(Icons.auto_awesome, color: Colors.white),
      label: const Text(
        'Generate Jadwal',
        style: TextStyle(color: Colors.white),
      ),
    );
  }

  Widget _buildBody() {
    return Consumer<JadwalController>(
      builder: (context, controller, child) {
        if (controller.isLoading || controller.outlet == null) {
          return _buildLoadingState();
        }

        return RefreshIndicator(
          onRefresh: () => controller.fetchSchedules(),
          color: Colors.cyan,
          backgroundColor: Colors.white, // Background spinner
          strokeWidth: 3.0,
          child: CustomScrollView(
            slivers: [
              // Header dengan info dan quick actions
              SliverToBoxAdapter(
                child: Column(
                  children: [
                    _buildQuickActionBar(),
                    if (controller.hasSchedules)
                      _buildStatisticsHeader(controller),
                  ],
                ),
              ),

              // Schedule list atau empty state
              if (!controller.hasSchedules)
                SliverFillRemaining(child: _buildEmptyState())
              else
                _buildScheduleList(controller),

              // Bottom padding
              SliverPadding(padding: EdgeInsets.only(bottom: 80)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildQuickActionBar() {
    return Container(
      margin: EdgeInsets.all(16),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.settings, color: Color(0xFF00BCD4), size: 20),
              SizedBox(width: 8),
              Text(
                'Pengaturan Jadwal',
                style: TextStyle(
                  fontSize: 16,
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
                child: _buildQuickActionButton(
                  icon: Icons.schedule,
                  label: 'Template',
                  color: Color(0xFF00BCD4),
                  onTap: _navigateToTemplateJadwal,
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: _buildQuickActionButton(
                  icon: Icons.access_time,
                  label: 'Shift',
                  color: Color(0xFFF59E0B),
                  onTap: _navigateToManajemenShift,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: color.withOpacity(0.1),
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 12),
          child: Column(
            children: [
              Icon(icon, color: color, size: 24),
              SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(color: Color(0xFF00BCD4)),
          const SizedBox(height: 16),
          Text('Memuat jadwal...', style: TextStyle(color: Colors.grey[600])),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.calendar_today_outlined,
                size: 64,
                color: Colors.grey[400],
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Belum Ada Jadwal',
              style: TextStyle(
                fontSize: 20,
                color: Colors.grey[800],
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Mulai dengan membuat template dan shift,\nkemudian generate jadwal mingguan',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            _buildEmptyStateCard(
              icon: Icons.info_outline,
              title: 'Langkah-langkah:',
              steps: [
                '1. Buat Shift (waktu kerja)',
                '2. Buat Template (pola jadwal mingguan)',
                '3. Generate Jadwal otomatis',
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyStateCard({
    required IconData icon,
    required String title,
    required List<String> steps,
  }) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Color(0xFF00BCD4).withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Color(0xFF00BCD4).withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: Color(0xFF00BCD4), size: 20),
              SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF00BCD4),
                  fontSize: 14,
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          ...steps.map(
            (step) => Padding(
              padding: EdgeInsets.only(left: 8, bottom: 4),
              child: Text(
                step,
                style: TextStyle(fontSize: 13, color: Colors.grey[700]),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatisticsHeader(JadwalController controller) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF00BCD4), Color(0xFF00ACC1)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Color(0xFF00BCD4).withOpacity(0.3),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildStatItem(
              label: 'Total',
              value: controller.totalSchedules.toString(),
              icon: Icons.calendar_month,
            ),
          ),
          Container(width: 1, height: 40, color: Colors.white24),
          Expanded(
            child: _buildStatItem(
              label: 'Aktif',
              value: controller.activeSchedules.toString(),
              icon: Icons.check_circle_outline,
            ),
          ),
          Container(width: 1, height: 40, color: Colors.white24),
          Expanded(
            child: _buildStatItem(
              label: 'Selesai',
              value: controller.completedSchedules.toString(),
              icon: Icons.task_alt,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem({
    required String label,
    required String value,
    required IconData icon,
  }) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 24),
        SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        Text(label, style: TextStyle(fontSize: 12, color: Colors.white70)),
      ],
    );
  }

  Widget _buildScheduleList(JadwalController controller) {
    final sortedDates = controller.sortedDates;

    return SliverList(
      delegate: SliverChildBuilderDelegate((context, index) {
        final dateKey = sortedDates[index];
        final schedulesForDay = controller.groupedSchedules[dateKey]!;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDateHeader(controller, dateKey, schedulesForDay.length),
            ...schedulesForDay.map(
              (schedule) => _buildScheduleCard(schedule, controller),
            ),
            SizedBox(height: 8),
          ],
        );
      }, childCount: sortedDates.length),
    );
  }

  Widget _buildDateHeader(
    JadwalController controller,
    String dateKey,
    int count,
  ) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border(left: BorderSide(color: Color(0xFF00BCD4), width: 4)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            controller.formatDate(dateKey),
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Colors.grey[800],
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: Color(0xFF00BCD4).withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '$count shift',
              style: TextStyle(
                fontSize: 12,
                color: Color(0xFF00BCD4),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScheduleCard(Schedule schedule, JadwalController controller) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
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
      child: InkWell(
        onTap: () async {
          final result = await Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => EditShiftPage(schedule: schedule),
            ),
          );

          if (result == true && mounted) {
            context.read<JadwalController>().fetchSchedules();
          }
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              _buildAvatar(
                schedule.userName,
                controller.getStatusColor(schedule.status),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      schedule.userName,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                        color: Colors.black87,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF00BCD4).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        schedule.roleAtShift,
                        style: const TextStyle(
                          color: Color(0xFF00BCD4),
                          fontWeight: FontWeight.w600,
                          fontSize: 11,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          Icons.access_time,
                          size: 14,
                          color: Colors.grey[600],
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${schedule.plannedStart.substring(0, 5)} - ${schedule.plannedEnd.substring(0, 5)}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: controller
                          .getStatusColor(schedule.status)
                          .withOpacity(0.15),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      schedule.status.toUpperCase(),
                      style: TextStyle(
                        color: controller.getStatusColor(schedule.status),
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                  SizedBox(height: 8),
                  Icon(Icons.chevron_right, color: Colors.grey[400], size: 20),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAvatar(String nama, Color statusColor) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: statusColor.withOpacity(0.15),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: statusColor.withOpacity(0.4), width: 2),
      ),
      child: Center(
        child: Text(
          nama.split(' ').map((e) => e[0]).take(2).join().toUpperCase(),
          style: TextStyle(
            color: statusColor,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ),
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
