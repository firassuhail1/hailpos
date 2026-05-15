import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:pos/models/schedule.dart';
import 'package:pos/services/services.dart';

class DetailObserveJadwal extends StatefulWidget {
  final int outletId;
  final String outletName;

  const DetailObserveJadwal({
    super.key,
    required this.outletId,
    required this.outletName,
  });

  @override
  State<DetailObserveJadwal> createState() => _DetailObserveJadwalState();
}

class _DetailObserveJadwalState extends State<DetailObserveJadwal> {
  final MainServices services = MainServices();

  List<Schedule> _schedules = [];
  Map<String, List<Schedule>> _groupedSchedules = {};
  bool _isLoading = true;
  DateTime _selectedWeekStart = DateTime.now();

  // Cyan Color Scheme
  static const Color primaryCyan = Color(0xFF00BCD4);
  static const Color darkCyan = Color(0xFF0097A7);
  static const Color lightCyan = Color(0xFFB2EBF2);
  static const Color backgroundCyan = Color(0xFFE0F7FA);

  @override
  void initState() {
    super.initState();
    _fetchSchedules();
  }

  void _groupSchedules(List<Schedule> schedules) {
    _groupedSchedules.clear();
    for (var schedule in schedules) {
      final dateKey = schedule.shiftDate.substring(0, 10);

      if (!_groupedSchedules.containsKey(dateKey)) {
        _groupedSchedules[dateKey] = [];
      }
      _groupedSchedules[dateKey]!.add(schedule);
    }
    _groupedSchedules.values.forEach((list) {
      list.sort((a, b) => a.plannedStart.compareTo(b.plannedStart));
    });
  }

  Future<void> _fetchSchedules() async {
    setState(() {
      _isLoading = true;
    });

    final startDate = _selectedWeekStart.startOfWeek();
    final endDate = _selectedWeekStart.endOfWeek();
    final headers = await services.getAuthHeaders();

    try {
      final response = await http.get(
        Uri.parse(
          '${services.baseUrl}/schedules?start_date=${startDate.toIso8601String()}&end_date=${endDate.toIso8601String()}&outlet_id=${widget.outletId}',
        ),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body)['data'] as List;
        final fetchedSchedules =
            data.map((item) => Schedule.fromJson(item)).toList();

        setState(() {
          _schedules = fetchedSchedules;
          _groupSchedules(fetchedSchedules);
          _isLoading = false;
        });
      } else {
        throw Exception('Gagal memuat jadwal: ${response.statusCode}');
      }
    } catch (e) {
      print(e);
      setState(() {
        _isLoading = false;
      });
      _showSnackBar('Gagal memuat jadwal, periksa koneksi anda.');
    }
  }

  void _showSnackBar(String message) {
    if (mounted) {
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
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          margin: const EdgeInsets.all(16),
        ),
      );
    }
  }

  void _previousWeek() {
    setState(() {
      _selectedWeekStart = _selectedWeekStart.subtract(const Duration(days: 7));
    });
    _fetchSchedules();
  }

  void _nextWeek() {
    setState(() {
      _selectedWeekStart = _selectedWeekStart.add(const Duration(days: 7));
    });
    _fetchSchedules();
  }

  void _currentWeek() {
    setState(() {
      _selectedWeekStart = DateTime.now();
    });
    _fetchSchedules();
  }

  String _formatDate(String dateKey) {
    final date = DateTime.parse(dateKey);
    final dayName =
        [
          'Senin',
          'Selasa',
          'Rabu',
          'Kamis',
          'Jumat',
          'Sabtu',
          'Minggu',
        ][date.weekday - 1];
    return '$dayName, ${date.day} / ${date.month}';
  }

  String _getWeekRange() {
    final start = _selectedWeekStart.startOfWeek();
    final end = _selectedWeekStart.endOfWeek();
    return '${start.day}/${start.month}/${start.year} - ${end.day}/${end.month}/${end.year}';
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'completed':
        return Colors.green[600]!;
      case 'absent':
        return Colors.red[600]!;
      case 'canceled':
        return Colors.orange[700]!;
      default:
        return Colors.grey[600]!;
    }
  }

  Color _getStatusBgColor(String status) {
    switch (status) {
      case 'completed':
        return Colors.green[50]!;
      case 'absent':
        return Colors.red[50]!;
      case 'canceled':
        return Colors.orange[50]!;
      default:
        return Colors.grey[100]!;
    }
  }

  String _getStatusLabel(String status) {
    switch (status) {
      case 'completed':
        return 'SELESAI';
      case 'absent':
        return 'TIDAK HADIR';
      case 'canceled':
        return 'DIBATALKAN';
      default:
        return status.toUpperCase();
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'completed':
        return Icons.check_circle_rounded;
      case 'absent':
        return Icons.cancel_rounded;
      case 'canceled':
        return Icons.event_busy_rounded;
      default:
        return Icons.schedule_rounded;
    }
  }

  Widget _buildScheduleCard(Schedule schedule) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _getStatusColor(schedule.status).withOpacity(0.3),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            // Avatar & Status Icon
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: _getStatusBgColor(schedule.status),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Stack(
                children: [
                  Center(
                    child: Icon(
                      Icons.person_rounded,
                      color: _getStatusColor(schedule.status),
                      size: 32,
                    ),
                  ),
                  Positioned(
                    bottom: 2,
                    right: 2,
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        color: _getStatusColor(schedule.status),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: Icon(
                        _getStatusIcon(schedule.status),
                        color: Colors.white,
                        size: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),

            // Schedule Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    schedule.userName,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: Color(0xFF263238),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: lightCyan,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.work_outline_rounded,
                              size: 12,
                              color: darkCyan,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              schedule.roleAtShift,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: darkCyan,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(
                        Icons.access_time_rounded,
                        size: 14,
                        color: Colors.grey[600],
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${schedule.plannedStart.substring(0, 5)} - ${schedule.plannedEnd.substring(0, 5)}',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey[700],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Status Badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: _getStatusColor(schedule.status),
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    color: _getStatusColor(schedule.status).withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Text(
                _getStatusLabel(schedule.status),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeekNavigator() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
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
      child: Column(
        children: [
          Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: backgroundCyan,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: IconButton(
                  icon: const Icon(Icons.chevron_left_rounded),
                  onPressed: _previousWeek,
                  tooltip: 'Minggu Sebelumnya',
                  color: primaryCyan,
                ),
              ),
              Expanded(
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.calendar_month_rounded,
                          size: 18,
                          color: Colors.grey[600],
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _getWeekRange(),
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: darkCyan,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    TextButton.icon(
                      onPressed: _currentWeek,
                      icon: const Icon(Icons.today_rounded, size: 16),
                      label: const Text(
                        'Minggu Ini',
                        style: TextStyle(fontSize: 12),
                      ),
                      style: TextButton.styleFrom(
                        foregroundColor: primaryCyan,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  color: backgroundCyan,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: IconButton(
                  icon: const Icon(Icons.chevron_right_rounded),
                  onPressed: _nextWeek,
                  tooltip: 'Minggu Berikutnya',
                  color: primaryCyan,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildScheduleStats() {
    final totalSchedules = _schedules.length;
    final completedSchedules =
        _schedules.where((s) => s.status == 'completed').length;
    final absentSchedules =
        _schedules.where((s) => s.status == 'absent').length;
    final canceledSchedules =
        _schedules.where((s) => s.status == 'canceled').length;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: backgroundCyan,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.analytics_rounded,
                  color: primaryCyan,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'Statistik Jadwal',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: darkCyan,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildStatItem(
                  'Total',
                  totalSchedules.toString(),
                  primaryCyan,
                  Icons.calendar_today_rounded,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatItem(
                  'Selesai',
                  completedSchedules.toString(),
                  Colors.green[600]!,
                  Icons.check_circle_rounded,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildStatItem(
                  'Tidak Hadir',
                  absentSchedules.toString(),
                  Colors.red[600]!,
                  Icons.cancel_rounded,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatItem(
                  'Dibatalkan',
                  canceledSchedules.toString(),
                  Colors.orange[700]!,
                  Icons.event_busy_rounded,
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
    Color color,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildDateHeader(String dateKey, int scheduleCount) {
    final date = DateTime.parse(dateKey);
    final isToday =
        date.year == DateTime.now().year &&
        date.month == DateTime.now().month &&
        date.day == DateTime.now().day;

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 20, 16, 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isToday ? backgroundCyan : Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isToday ? primaryCyan : Colors.grey[200]!,
          width: isToday ? 2 : 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: isToday ? primaryCyan : Colors.grey[300],
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              Icons.calendar_today_rounded,
              color: isToday ? Colors.white : Colors.grey[700],
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _formatDate(dateKey),
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: isToday ? darkCyan : const Color(0xFF263238),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$scheduleCount shift dijadwalkan',
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
              ],
            ),
          ),
          if (isToday)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: primaryCyan,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                'HARI INI',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sortedDates = _groupedSchedules.keys.toList()..sort();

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
              'Jadwal Karyawan',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: darkCyan,
              ),
            ),
            Text(
              widget.outletName,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.normal,
                color: Colors.grey,
              ),
            ),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 12, top: 8, bottom: 8),
            child: IconButton(
              icon: const Icon(Icons.refresh_rounded),
              onPressed: _fetchSchedules,
              tooltip: 'Refresh',
              color: Colors.grey,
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
                      'Memuat jadwal...',
                      style: TextStyle(color: Colors.grey[600], fontSize: 14),
                    ),
                  ],
                ),
              )
              : _schedules.isEmpty
              ? RefreshIndicator(
                color: primaryCyan,
                onRefresh: _fetchSchedules,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: SizedBox(
                    height: MediaQuery.of(context).size.height,
                    child: Column(
                      children: [
                        _buildWeekNavigator(),
                        Expanded(
                          child: Center(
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
                                      Icons.calendar_today_outlined,
                                      size: 80,
                                      color: primaryCyan,
                                    ),
                                  ),
                                  const SizedBox(height: 24),
                                  const Text(
                                    'Belum Ada Jadwal',
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: darkCyan,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Tidak ada jadwal untuk minggu ini',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.grey[600],
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              )
              : RefreshIndicator(
                color: primaryCyan,
                onRefresh: _fetchSchedules,
                child: ListView(
                  padding: const EdgeInsets.only(bottom: 20),
                  children: [
                    _buildWeekNavigator(),
                    _buildScheduleStats(),
                    const SizedBox(height: 8),
                    ...sortedDates.map((dateKey) {
                      final schedulesForDay = _groupedSchedules[dateKey]!;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildDateHeader(dateKey, schedulesForDay.length),
                          ...schedulesForDay
                              .map((schedule) => _buildScheduleCard(schedule))
                              .toList(),
                        ],
                      );
                    }).toList(),
                  ],
                ),
              ),
    );
  }
}

// Extension untuk kemudahan tanggal
extension DateHelper on DateTime {
  DateTime startOfWeek() {
    return subtract(Duration(days: weekday - 1));
  }

  DateTime endOfWeek() {
    return add(Duration(days: DateTime.daysPerWeek - weekday));
  }
}
