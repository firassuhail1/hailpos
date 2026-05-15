import 'package:flutter/material.dart';
import 'package:pos/controller/sales_target_controller.dart';
import 'package:pos/models/SalesTarget.dart';
import 'package:pos/pages/common_widgets/drawer/common_drawer.dart';
import 'package:pos/pages/common_widgets/sales_target/sales_target_form.dart';
import 'package:pos/pages/common_widgets/sales_target/target_achievement.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

class SalesTargetListPage extends StatefulWidget {
  const SalesTargetListPage({Key? key}) : super(key: key);

  @override
  State<SalesTargetListPage> createState() => _SalesTargetListPageState();
}

class _SalesTargetListPageState extends State<SalesTargetListPage> {
  late SalesTargetController _controller;
  final _currencyFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _controller = context.read<SalesTargetController>();
      _loadData();
    });
  }

  Future<void> _loadData() async {
    await _controller.loadTargets();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      drawer: CommonDrawer(currentRoute: 'sales_target'),
      appBar: AppBar(
        elevation: 0,
        title: const Text(
          'Target Penjualan',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
        backgroundColor: Colors.cyan[600],
        foregroundColor: Colors.white,
        centerTitle: true,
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
                  Icons.filter_list,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              onPressed: _showFilterDialog,
            ),
          ),
        ],
      ),
      body: Consumer<SalesTargetController>(
        builder: (context, controller, child) {
          return RefreshIndicator(
            onRefresh: _loadData,
            color: Colors.cyan,
            backgroundColor: Colors.white, // Background spinner
            strokeWidth: 3.0,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [SliverFillRemaining(child: _buildContent(controller))],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _navigateToForm(context),
        backgroundColor: Colors.cyan[600],
        elevation: 4,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text(
          'Tambah Target',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }

  Widget _buildContent(SalesTargetController controller) {
    if (controller.isLoading && controller.targets.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: Colors.cyan[600]),
            const SizedBox(height: 16),
            Text(
              'Memuat data target...',
              style: TextStyle(color: Colors.grey[600], fontSize: 14),
            ),
          ],
        ),
      );
    }

    if (controller.error != null && controller.targets.isEmpty) {
      return _buildErrorState(controller.error!);
    }

    if (controller.targets.isEmpty) {
      return _buildEmptyState();
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemCount: controller.targets.length,
      itemBuilder: (context, index) {
        final target = controller.targets[index];
        return _buildTargetCard(target);
      },
    );
  }

  Widget _buildTargetCard(SalesTarget target) {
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
          onTap: () => _navigateToAchievement(target),
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Colors.cyan[600]!, Colors.cyan[400]!],
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.flag_rounded,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            target.periodLabel,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1F2937),
                            ),
                          ),
                          const SizedBox(height: 4),
                          if (target.createdByUser != null)
                            Row(
                              children: [
                                Icon(
                                  Icons.person_outline,
                                  size: 14,
                                  color: Colors.grey[500],
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  target.createdByUser!.name,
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
                    PopupMenuButton<String>(
                      icon: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.grey[100],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          Icons.more_vert,
                          size: 20,
                          color: Colors.grey[700],
                        ),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      onSelected: (value) {
                        if (value == 'edit') {
                          _navigateToForm(context, target: target);
                        } else if (value == 'delete') {
                          _showDeleteConfirmation(target.id);
                        }
                      },
                      itemBuilder:
                          (context) => [
                            PopupMenuItem(
                              value: 'edit',
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.edit_rounded,
                                    size: 20,
                                    color: Colors.cyan[600],
                                  ),
                                  const SizedBox(width: 12),
                                  const Text('Edit Target'),
                                ],
                              ),
                            ),
                            const PopupMenuItem(
                              value: 'delete',
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.delete_rounded,
                                    size: 20,
                                    color: Colors.red,
                                  ),
                                  SizedBox(width: 12),
                                  Text(
                                    'Hapus Target',
                                    style: TextStyle(color: Colors.red),
                                  ),
                                ],
                              ),
                            ),
                          ],
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // Target Items
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey[200]!),
                  ),
                  child: Column(
                    children: [
                      _buildTargetItem(
                        'Target Penjualan',
                        _currencyFormat.format(target.targetAmount),
                        Icons.payments_rounded,
                        Colors.cyan[600]!,
                      ),
                      if (target.targetTransactions != null) ...[
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Divider(height: 1, color: Colors.grey[300]),
                        ),
                        _buildTargetItem(
                          'Target Transaksi',
                          '${target.targetTransactions} transaksi',
                          Icons.receipt_long_rounded,
                          const Color(0xFFF59E0B),
                        ),
                      ],
                      if (target.targetProfit != null) ...[
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Divider(height: 1, color: Colors.grey[300]),
                        ),
                        _buildTargetItem(
                          'Target Laba',
                          _currencyFormat.format(target.targetProfit!),
                          Icons.trending_up_rounded,
                          const Color(0xFF10B981),
                        ),
                      ],
                    ],
                  ),
                ),

                // Notes
                if (target.notes != null && target.notes!.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.cyan[50],
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.cyan[200]!),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.sticky_note_2_rounded,
                          size: 18,
                          color: Colors.cyan[700],
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            target.notes!,
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.cyan[900],
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 16),

                // Action Button
                Container(
                  width: double.infinity,
                  height: 48,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    gradient: LinearGradient(
                      colors: [Colors.cyan[600]!, Colors.cyan[500]!],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.cyan.withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ElevatedButton.icon(
                    onPressed: () => _navigateToAchievement(target),
                    icon: const Icon(
                      Icons.analytics_rounded,
                      size: 20,
                      color: Colors.white,
                    ),
                    label: const Text(
                      'Lihat Pencapaian',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        letterSpacing: 0.5,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTargetItem(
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
              const SizedBox(height: 2),
              Text(
                value,
                style: TextStyle(
                  fontSize: 15,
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

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) {
        int? selectedYear = _controller.filterYear ?? DateTime.now().year;
        int? selectedMonth = _controller.filterMonth;

        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.cyan[50],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.filter_list,
                      color: Colors.cyan[600],
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'Filter Target',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<int>(
                    value: selectedYear,
                    decoration: InputDecoration(
                      labelText: 'Tahun',
                      prefixIcon: Icon(
                        Icons.calendar_today,
                        color: Colors.cyan[600],
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: Colors.cyan[600]!,
                          width: 2,
                        ),
                      ),
                    ),
                    items: List.generate(5, (index) {
                      final year = DateTime.now().year - index;
                      return DropdownMenuItem(
                        value: year,
                        child: Text(year.toString()),
                      );
                    }),
                    onChanged: (value) {
                      setState(() => selectedYear = value);
                    },
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<int?>(
                    value: selectedMonth,
                    decoration: InputDecoration(
                      labelText: 'Bulan (Opsional)',
                      prefixIcon: Icon(
                        Icons.date_range,
                        color: Colors.cyan[600],
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: Colors.cyan[600]!,
                          width: 2,
                        ),
                      ),
                    ),
                    items: [
                      const DropdownMenuItem(
                        value: null,
                        child: Text('Semua Bulan'),
                      ),
                      ...List.generate(12, (index) {
                        return DropdownMenuItem(
                          value: index + 1,
                          child: Text(
                            DateFormat(
                              'MMMM',
                              'id_ID',
                            ).format(DateTime(2024, index + 1)),
                          ),
                        );
                      }),
                    ],
                    onChanged: (value) {
                      setState(() => selectedMonth = value);
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    'Batal',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    _controller.setFilters(
                      year: selectedYear,
                      month: selectedMonth,
                    );
                    _controller.loadTargets();
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.cyan[600],
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                  ),
                  child: const Text('Terapkan'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _navigateToForm(BuildContext context, {SalesTarget? target}) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SalesTargetFormPage(target: target),
      ),
    );

    if (result == true) {
      _loadData();
    }
  }

  void _navigateToAchievement(SalesTarget target) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TargetAchievementPage(target: target),
      ),
    );
  }

  void _showDeleteConfirmation(int id) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.red[50],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.warning_rounded,
                    color: Colors.red,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Hapus Target',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            content: const Text(
              'Apakah Anda yakin ingin menghapus target ini? Tindakan ini tidak dapat dibatalkan.',
              style: TextStyle(height: 1.5),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('Batal', style: TextStyle(color: Colors.grey[600])),
              ),
              ElevatedButton(
                onPressed: () async {
                  Navigator.pop(context);
                  final success = await _controller.deleteTarget(id);

                  if (!mounted) return;

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Row(
                        children: [
                          Icon(
                            success ? Icons.check_circle : Icons.error,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              success
                                  ? 'Target berhasil dihapus'
                                  : _getFriendlyError(_controller.error ?? ''),
                            ),
                          ),
                        ],
                      ),
                      backgroundColor: success ? Colors.green : Colors.red,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      margin: const EdgeInsets.all(16),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                ),
                child: const Text('Hapus'),
              ),
            ],
          ),
    );
  }

  Widget _buildErrorState(String error) {
    final bool isOffline =
        error.contains('SocketException') ||
        error.contains('Failed host lookup') ||
        error.contains('ClientException');

    final bool isTimeout =
        error.contains('timeout') || error.contains('TimeoutException');

    final String title;
    final String message;
    final IconData icon;
    final Color iconColor;
    final Color bgColor;

    if (isOffline) {
      title = 'Tidak Ada Koneksi Internet';
      message = 'Periksa koneksi Wi-Fi atau data seluler Anda, lalu coba lagi.';
      icon = Icons.wifi_off_rounded;
      iconColor = Colors.orange[700]!;
      bgColor = Colors.orange;
    } else if (isTimeout) {
      title = 'Koneksi Timeout';
      message = 'Server terlalu lama merespons. Coba lagi beberapa saat.';
      icon = Icons.timer_off_rounded;
      iconColor = Colors.orange[700]!;
      bgColor = Colors.orange;
    } else {
      title = 'Gagal Memuat Data';
      message = 'Terjadi kesalahan pada server. Silakan coba lagi.';
      icon = Icons.cloud_off_rounded;
      iconColor = Colors.red[400]!;
      bgColor = Colors.red;
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: bgColor.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 56, color: iconColor),
            ),
            const SizedBox(height: 24),
            Text(
              title,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[500],
                height: 1.5,
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _loadData,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Coba Lagi'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.cyan[600],
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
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
                Icons.flag_rounded,
                size: 80,
                color: Colors.cyan[600],
              ),
            ),
            const SizedBox(height: 32),
            Text(
              'Belum Ada Target',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Mulai tambahkan target penjualan\nuntuk memantau performa bisnis',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[600], height: 1.5),
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () => _navigateToForm(context),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Tambah Target Pertama'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.cyan[600],
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 16,
                ),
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

  String _getFriendlyError(String error) {
    if (error.contains('SocketException') ||
        error.contains('Failed host lookup') ||
        error.contains('ClientException')) {
      return 'Tidak ada koneksi internet.';
    }
    if (error.contains('timeout') || error.contains('TimeoutException')) {
      return 'Koneksi timeout. Coba lagi.';
    }
    return 'Terjadi kesalahan. Silakan coba lagi.';
  }
}
