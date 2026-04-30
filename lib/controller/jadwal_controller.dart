import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:pos/models/Outlet.dart';
import 'package:pos/models/schedule.dart';
import 'package:pos/services/services.dart';

class JadwalController extends ChangeNotifier {
  final MainServices _services = MainServices();

  // State
  List<Schedule> _schedules = [];
  Map<String, List<Schedule>> _groupedSchedules = {};
  bool _isLoading = true;
  Outlet? _outlet;
  String? _errorMessage;

  // Getters
  List<Schedule> get schedules => _schedules;
  Map<String, List<Schedule>> get groupedSchedules => _groupedSchedules;
  bool get isLoading => _isLoading;
  Outlet? get outlet => _outlet;
  String? get errorMessage => _errorMessage;
  bool get hasSchedules => _schedules.isNotEmpty;
  List<String> get sortedDates => _groupedSchedules.keys.toList()..sort();

  // Statistics
  int get totalSchedules => _schedules.length;
  int get activeSchedules =>
      _schedules.where((s) => s.status != 'canceled').length;
  int get completedSchedules =>
      _schedules.where((s) => s.status == 'completed').length;
  int get absentSchedules =>
      _schedules.where((s) => s.status == 'absent').length;

  // Initialize
  Future<void> initialize() async {
    await _getOutlet();
  }

  // Get Outlet
  Future<void> _getOutlet() async {
    try {
      final fetchedOutlet = await _services.getOutlet();
      _outlet = fetchedOutlet;

      if (_outlet != null) {
        await fetchSchedules();
      }
    } catch (e) {
      _errorMessage = 'Gagal memuat outlet: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  // Group Schedules by Date
  void _groupSchedules(List<Schedule> schedules) {
    _groupedSchedules.clear();

    for (var schedule in schedules) {
      final dateKey = schedule.shiftDate.substring(0, 10);

      if (!_groupedSchedules.containsKey(dateKey)) {
        _groupedSchedules[dateKey] = [];
      }
      _groupedSchedules[dateKey]!.add(schedule);
    }

    // Sort shifts within each day by planned start time
    _groupedSchedules.values.forEach((list) {
      list.sort((a, b) => a.plannedStart.compareTo(b.plannedStart));
    });
  }

  // Fetch Schedules
  Future<void> fetchSchedules() async {
    if (_outlet == null) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final startDate = DateTime.now().startOfWeek();
      final endDate = DateTime.now().endOfWeek();
      final headers = await _services.getAuthHeaders();

      final response = await http.get(
        Uri.parse(
          '${_services.baseUrl}/schedules?start_date=${startDate.toIso8601String()}&end_date=${endDate.toIso8601String()}&outlet_id=${_outlet!.id}',
        ),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body)['data'] as List;
        _schedules = data.map((item) => Schedule.fromJson(item)).toList();
        _groupSchedules(_schedules);
      } else {
        throw Exception('Gagal memuat jadwal: ${response.statusCode}');
      }
    } catch (e) {
      _errorMessage = 'Gagal memuat jadwal: $e';
      print(e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Generate Schedules
  Future<bool> generateSchedules() async {
    if (_outlet == null) {
      _errorMessage = 'Outlet tidak ditemukan';
      notifyListeners();
      return false;
    }

    try {
      final headers = await _services.getAuthHeaders();

      final response = await http.post(
        Uri.parse('${_services.baseUrl}/schedules/generate'),
        headers: headers,
        body: json.encode({
          'start_date': DateTime.now().startOfWeek().toIso8601String(),
          'end_date': DateTime.now().endOfWeek().toIso8601String(),
          'outlet_id': _outlet!.id,
        }),
      );

      if (response.statusCode == 200) {
        await fetchSchedules();
        return true;
      } else {
        final error =
            json.decode(response.body)['message'] ?? 'Gagal generate jadwal.';
        _errorMessage = error;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Terjadi kesalahan koneksi: $e';
      notifyListeners();
      return false;
    }
  }

  // Format Date
  String formatDate(String dateKey) {
    final date = DateTime.parse(dateKey);
    final dayName = [
      'Senin',
      'Selasa',
      'Rabu',
      'Kamis',
      'Jumat',
      'Sabtu',
      'Minggu'
    ][date.weekday - 1];
    return '$dayName, ${date.day}/${date.month}';
  }

  // Get Status Color
  Color getStatusColor(String status) {
    switch (status) {
      case 'completed':
        return Colors.green[700]!;
      case 'absent':
        return Colors.red;
      case 'canceled':
        return Colors.orange;
      default:
        return Colors.blueGrey;
    }
  }

  // Clear Error
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}

// Extension helper for DateTime
extension DateHelper on DateTime {
  DateTime startOfWeek() {
    return subtract(Duration(days: weekday - 1));
  }

  DateTime endOfWeek() {
    return add(Duration(days: DateTime.daysPerWeek - weekday));
  }
}
