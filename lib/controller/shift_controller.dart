import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:pos/models/ShiftTemplate.dart';
import 'package:pos/services/services.dart';

class ShiftController extends ChangeNotifier {
  final MainServices _services = MainServices();

  // State
  List<ShiftTemplate> _templates = [];
  bool _isLoading = true;
  String? _errorMessage;

  // Getters
  List<ShiftTemplate> get templates => _templates;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get hasTemplates => _templates.isNotEmpty;

  // Statistics
  int get totalShifts => _templates.length;

  int get morningShifts =>
      _templates.where((shift) {
        final hour = int.parse(shift.startTime.split(':')[0]);
        return hour >= 6 && hour < 12;
      }).length;

  int get afternoonShifts =>
      _templates.where((shift) {
        final hour = int.parse(shift.startTime.split(':')[0]);
        return hour >= 12 && hour < 18;
      }).length;

  int get nightShifts =>
      _templates.where((shift) {
        final hour = int.parse(shift.startTime.split(':')[0]);
        return hour >= 18 || hour < 6;
      }).length;

  // Get shift by ID
  ShiftTemplate? getShiftById(int id) {
    try {
      return _templates.firstWhere((shift) => shift.id == id);
    } catch (e) {
      return null;
    }
  }

  // Get shift color based on time
  Color getShiftColor(ShiftTemplate shift) {
    final hour = int.parse(shift.startTime.split(':')[0]);

    if (hour >= 6 && hour < 12) {
      return const Color(0xFFF59E0B); // Morning - Orange
    } else if (hour >= 12 && hour < 18) {
      return const Color(0xFF10B981); // Afternoon - Green
    } else {
      return const Color(0xFF6366F1); // Night - Indigo
    }
  }

  // Get shift icon based on time
  IconData getShiftIcon(ShiftTemplate shift) {
    final hour = int.parse(shift.startTime.split(':')[0]);

    if (hour >= 6 && hour < 12) {
      return Icons.wb_sunny; // Morning
    } else if (hour >= 12 && hour < 18) {
      return Icons.wb_cloudy; // Afternoon
    } else {
      return Icons.nights_stay; // Night
    }
  }

  // Get shift type name
  String getShiftType(ShiftTemplate shift) {
    final hour = int.parse(shift.startTime.split(':')[0]);

    if (hour >= 6 && hour < 12) {
      return 'Pagi';
    } else if (hour >= 12 && hour < 18) {
      return 'Siang';
    } else {
      return 'Malam';
    }
  }

  // Calculate duration in hours
  String getShiftDuration(ShiftTemplate shift) {
    try {
      final startParts = shift.startTime.split(':');
      final endParts = shift.endTime.split(':');

      final startHour = int.parse(startParts[0]);
      final startMinute = int.parse(startParts[1]);
      final endHour = int.parse(endParts[0]);
      final endMinute = int.parse(endParts[1]);

      int durationMinutes =
          (endHour * 60 + endMinute) - (startHour * 60 + startMinute);

      if (durationMinutes < 0) {
        durationMinutes += 24 * 60; // Handle overnight shifts
      }

      final hours = durationMinutes ~/ 60;
      final minutes = durationMinutes % 60;

      if (minutes == 0) {
        return '$hours jam';
      } else {
        return '$hours jam $minutes menit';
      }
    } catch (e) {
      return 'N/A';
    }
  }

  // Initialize
  Future<void> initialize() async {
    await fetchTemplates();
  }

  // Fetch Templates
  Future<void> fetchTemplates() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final headers = await _services.getAuthHeaders();

      final response = await http.get(
        Uri.parse('${_services.baseUrl}/schedules/shift-templates'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body)['data'] as List;
        _templates = data.map((item) => ShiftTemplate.fromJson(item)).toList();

        // Sort by start time
        _templates.sort((a, b) => a.startTime.compareTo(b.startTime));
      } else {
        throw Exception('Gagal memuat templates.');
      }
    } catch (e) {
      _errorMessage = 'Gagal memuat shift: $e';
      print('Error fetching templates: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Add or Update Template
  Future<bool> saveTemplate({
    ShiftTemplate? oldTemplate,
    required String name,
    required TimeOfDay startTime,
    required TimeOfDay endTime,
  }) async {
    try {
      final headers = await _services.getAuthHeaders();
      headers['Content-Type'] = 'application/json';

      final isUpdating = oldTemplate != null;
      final url =
          isUpdating
              ? '${_services.baseUrl}/schedules/shift-templates/${oldTemplate.id}'
              : '${_services.baseUrl}/schedules/shift-templates';

      // Convert TimeOfDay to string format H:i:s
      final String startTimeStr =
          '${startTime.hour.toString().padLeft(2, '0')}:${startTime.minute.toString().padLeft(2, '0')}:00';
      final String endTimeStr =
          '${endTime.hour.toString().padLeft(2, '0')}:${endTime.minute.toString().padLeft(2, '0')}:00';

      final Map<String, String> bodyData = {
        'name': name,
        'start_time': startTimeStr,
        'end_time': endTimeStr,
      };

      http.Response response;

      if (isUpdating) {
        response = await http.put(
          Uri.parse(url),
          headers: headers,
          body: json.encode(bodyData),
        );
      } else {
        response = await http.post(
          Uri.parse(url),
          headers: headers,
          body: json.encode(bodyData),
        );
      }

      final body = json.decode(response.body);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        await fetchTemplates();
        return true;
      } else {
        _errorMessage = body['message'] ?? 'Gagal menyimpan shift.';
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage =
          'Terjadi kesalahan koneksi, periksa koneksi internet anda.';
      print('Error saving template: $e');
      notifyListeners();
      return false;
    }
  }

  // Delete Template
  Future<bool> deleteTemplate(int id) async {
    try {
      final headers = await _services.getAuthHeaders();

      final response = await http.delete(
        Uri.parse('${_services.baseUrl}/schedules/shift-templates/$id'),
        headers: headers,
      );

      final body = json.decode(response.body);

      if (response.statusCode == 200) {
        await fetchTemplates();
        return true;
      } else {
        _errorMessage = body['message'] ?? 'Gagal menghapus shift.';
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage =
          'Terjadi kesalahan koneksi, periksa koneksi internet anda.';
      print('Error deleting template: $e');
      notifyListeners();
      return false;
    }
  }

  // Validate time range
  bool isValidTimeRange(TimeOfDay start, TimeOfDay end) {
    if (end.hour > start.hour) {
      return true;
    } else if (end.hour == start.hour) {
      return end.minute > start.minute;
    }
    return false;
  }

  // Clear error
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
