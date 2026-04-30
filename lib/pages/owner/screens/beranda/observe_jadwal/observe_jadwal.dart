import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:pos/models/OwnerScheduleSummary.dart';
import 'package:pos/pages/owner/screens/beranda/observe_jadwal/detail_observe_jadwal.dart';
import 'package:pos/pages/owner/screens/drawer/owner_drawer.dart';
import 'dart:convert';
import 'package:pos/services/services.dart';

class ObserveJadwal extends StatefulWidget {
  const ObserveJadwal({super.key});

  @override
  State<ObserveJadwal> createState() => _ObserveJadwalState();
}

class _ObserveJadwalState extends State<ObserveJadwal> {
  final MainServices services = MainServices();

  OwnerScheduleSummary? _summary;
  bool _isLoading = true;
  String _selectedPeriod = 'week';
  final List<Map<String, dynamic>> _periods = [
    {'value': 'week', 'label': 'Mingguan', 'icon': Icons.view_week_rounded},
    {
      'value': 'month',
      'label': 'Bulanan',
      'icon': Icons.calendar_month_rounded,
    },
  ];

  // Cyan Color Scheme
  static const Color primaryCyan = Color(0xFF00BCD4);
  static const Color darkCyan = Color(0xFF0097A7);
  static const Color lightCyan = Color(0xFFB2EBF2);
  static const Color backgroundCyan = Color(0xFFE0F7FA);

  @override
  void initState() {
    super.initState();
    _fetchSummary();
  }

  Future<void> _fetchSummary() async {
    setState(() {
      _isLoading = true;
    });
    final headers = await services.getAuthHeaders();

    try {
      final response = await http.get(
        Uri.parse(
          '${services.baseUrl}/schedules/schedule-summary?period=$_selectedPeriod',
        ),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _summary = OwnerScheduleSummary.fromJson(data);
          _isLoading = false;
        });
      } else {
        throw Exception('Gagal memuat ringkasan: ${response.statusCode}');
      }
    } catch (e) {
      print(e);
      setState(() {
        _isLoading = false;
      });
      _showErrorSnackBar('Gagal memuat data. Silakan coba lagi.');
    }
  }

  void _navigateToOutletSchedule(int outletId, String outletName) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder:
            (_) =>
                DetailObserveJadwal(outletId: outletId, outletName: outletName),
      ),
    );
  }

  void _navigateToEmployeeHistory(int userId, String userName) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => EmployeeHistoryPage(userId: userId, userName: userName),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      drawer: OwnerDrawer(currentRoute: 'jadwal'),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: darkCyan,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Laporan Jam Kerja',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: darkCyan,
              ),
            ),
            Text(
              'Monitoring KPI Global',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.normal,
                color: Colors.grey,
              ),
            ),
          ],
        ),
        actions: [
          // Period Selector
          Container(
            margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
            decoration: BoxDecoration(
              color: backgroundCyan,
              borderRadius: BorderRadius.circular(12),
            ),
            child: PopupMenuButton<String>(
              offset: const Offset(0, 50),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    Icon(
                      _periods.firstWhere(
                        (p) => p['value'] == _selectedPeriod,
                      )['icon'],
                      color: primaryCyan,
                      size: 20,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      _periods.firstWhere(
                        (p) => p['value'] == _selectedPeriod,
                      )['label'],
                      style: const TextStyle(
                        color: darkCyan,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.arrow_drop_down_rounded,
                      color: primaryCyan,
                    ),
                  ],
                ),
              ),
              itemBuilder:
                  (context) =>
                      _periods.map((period) {
                        return PopupMenuItem<String>(
                          value: period['value'],
                          child: Row(
                            children: [
                              Icon(
                                period['icon'],
                                color:
                                    _selectedPeriod == period['value']
                                        ? primaryCyan
                                        : Colors.grey[600],
                                size: 20,
                              ),
                              const SizedBox(width: 12),
                              Text(
                                period['label'],
                                style: TextStyle(
                                  color:
                                      _selectedPeriod == period['value']
                                          ? primaryCyan
                                          : Colors.grey[800],
                                  fontWeight:
                                      _selectedPeriod == period['value']
                                          ? FontWeight.w600
                                          : FontWeight.normal,
                                ),
                              ),
                              if (_selectedPeriod == period['value']) ...[
                                const Spacer(),
                                const Icon(
                                  Icons.check_circle_rounded,
                                  color: primaryCyan,
                                  size: 18,
                                ),
                              ],
                            ],
                          ),
                        );
                      }).toList(),
              onSelected: (String value) {
                setState(() {
                  _selectedPeriod = value;
                  _fetchSummary();
                });
              },
            ),
          ),
          // Refresh Button
          Container(
            margin: const EdgeInsets.only(right: 12, top: 8, bottom: 8),
            child: IconButton(
              icon: const Icon(Icons.refresh_rounded),
              color: Colors.grey,
              onPressed: _fetchSummary,
              tooltip: 'Refresh Data',
            ),
          ),
        ],
      ),
      body:
          _isLoading
              ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const CircularProgressIndicator(
                      color: primaryCyan,
                      strokeWidth: 3,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Memuat data laporan...',
                      style: TextStyle(color: Colors.grey[600], fontSize: 14),
                    ),
                  ],
                ),
              )
              : _summary == null
              ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: backgroundCyan,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.error_outline_rounded,
                        size: 64,
                        color: primaryCyan,
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Gagal Memuat Data',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: darkCyan,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Silakan coba lagi',
                      style: TextStyle(color: Colors.grey[600], fontSize: 14),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: _fetchSummary,
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('Muat Ulang'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryCyan,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ],
                ),
              )
              : RefreshIndicator(
                color: primaryCyan,
                onRefresh: _fetchSummary,
                child: ListView(
                  padding: const EdgeInsets.all(16.0),
                  children: [
                    // KPI Summary Section
                    _buildSectionHeader(
                      'Ringkasan KPI Global',
                      Icons.analytics_rounded,
                      primaryCyan,
                    ),
                    const SizedBox(height: 12),
                    _buildKpiCard(_summary!.kpiSummary),
                    const SizedBox(height: 24),

                    // Anomaly Section
                    _buildSectionHeader(
                      'Anomali & Peringatan',
                      Icons.warning_amber_rounded,
                      Colors.orange[700]!,
                    ),
                    const SizedBox(height: 12),
                    _buildAnomalySection(_summary!.overtimeAlerts),
                    const SizedBox(height: 24),

                    // Outlet Summary Section
                    _buildSectionHeader(
                      'Ringkasan Per Outlet',
                      Icons.store_rounded,
                      darkCyan,
                    ),
                    const SizedBox(height: 12),
                    ..._summary!.outletsSummary
                        .map((outlet) => _buildOutletSummaryTile(outlet))
                        .toList(),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon, Color color) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        const SizedBox(width: 12),
        Text(
          title,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildKpiCard(KpiSummary kpi) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: primaryCyan.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: _kpiItem(
                    'Total Jam Kerja',
                    kpi.totalWorkHours,
                    Icons.schedule_rounded,
                    primaryCyan,
                    backgroundCyan,
                  ),
                ),
                Container(width: 1, height: 60, color: Colors.grey[200]),
                Expanded(
                  child: _kpiItem(
                    'Total Overtime',
                    kpi.totalOvertimeHours,
                    Icons.access_time_filled_rounded,
                    Colors.orange[700]!,
                    Colors.orange[50]!,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Divider(color: Colors.grey[200], height: 1),
            const SizedBox(height: 16),
            _kpiItem(
              'Labor Cost Ratio',
              kpi.laborCostRatio,
              Icons.account_balance_wallet_rounded,
              Colors.green[700]!,
              Colors.green[50]!,
              isFullWidth: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _kpiItem(
    String title,
    String value,
    IconData icon,
    Color color,
    Color bgColor, {
    bool isFullWidth = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 32),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildAnomalySection(List<OvertimeAlert> alerts) {
    if (alerts.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.green[200]!, width: 2),
          boxShadow: [
            BoxShadow(
              color: Colors.green.withOpacity(0.08),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.green[50],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.check_circle_rounded,
                color: Colors.green[600],
                size: 32,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Semua Baik!',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.green[700],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Tidak ada anomali overtime tercatat',
                    style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children:
          alerts.asMap().entries.map((entry) {
            final index = entry.key;
            final alert = entry.value;
            return Container(
              margin: EdgeInsets.only(
                bottom: index < alerts.length - 1 ? 12 : 0,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.orange[200]!, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.orange.withOpacity(0.08),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap:
                      () => _navigateToEmployeeHistory(
                        alert.userId,
                        alert.userName,
                      ),
                  borderRadius: BorderRadius.circular(16),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.orange[50],
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            Icons.warning_amber_rounded,
                            color: Colors.orange[700],
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                alert.userName,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF263238),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Icon(
                                    Icons.store_rounded,
                                    size: 14,
                                    color: Colors.grey[600],
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    alert.outletName,
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.orange[100],
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.access_time_filled_rounded,
                                      size: 14,
                                      color: Colors.orange[900],
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      'Overtime: ${alert.overtimeHours}',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.orange[900],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: backgroundCyan,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.arrow_forward_ios_rounded,
                            color: primaryCyan,
                            size: 18,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
    );
  }

  Widget _buildOutletSummaryTile(OutletSummary outlet) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: lightCyan, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _navigateToOutletSchedule(outlet.outletId, outlet.name),
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        outlet.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF263238),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _outletStatItem(
                              Icons.schedule_rounded,
                              'Jam Kerja',
                              outlet.workHours,
                              primaryCyan,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _outletStatItem(
                              Icons.access_time_filled_rounded,
                              'Overtime',
                              outlet.overtimeHours,
                              Colors.orange[700]!,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: primaryCyan,
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [
                      BoxShadow(
                        color: primaryCyan.withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.arrow_forward_ios_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _outletStatItem(
    IconData icon,
    String label,
    String value,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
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
      ),
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(
              child: Text(message, style: const TextStyle(fontSize: 14)),
            ),
          ],
        ),
        backgroundColor: Colors.red[400],
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }
}

class EmployeeHistoryPage extends StatelessWidget {
  final int userId;
  final String userName;

  const EmployeeHistoryPage({
    super.key,
    required this.userId,
    required this.userName,
  });

  static const Color primaryCyan = Color(0xFF00BCD4);
  static const Color darkCyan = Color(0xFF0097A7);
  static const Color backgroundCyan = Color(0xFFE0F7FA);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: darkCyan,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Riwayat Absensi',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: darkCyan,
              ),
            ),
            Text(
              userName,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.normal,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: backgroundCyan,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.history_rounded,
                  size: 80,
                  color: primaryCyan,
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Riwayat Absensi Detail',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: darkCyan,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Menampilkan riwayat absensi lengkap',
                style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: backgroundCyan,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'User ID: $userId',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: darkCyan,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
