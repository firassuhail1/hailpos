import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:pos/models/ShiftTemplate.dart';
import 'package:pos/models/User.dart';
import 'package:pos/models/Role.dart';
import 'package:pos/models/UserScheduleTemplate.dart';
import 'package:pos/services/services.dart';

class TemplateJadwalController extends ChangeNotifier {
  final MainServices _services = MainServices();
  final int outletId;

  TemplateJadwalController({required this.outletId});

  // State
  Map<int, List<UserScheduleTemplate>> _templatesByUser = {};
  bool _isLoading = true;
  String? _errorMessage;

  // Meta data
  List<User> _users = [];
  List<ShiftTemplate> _shiftTemplates = [];
  List<Role> _roles = [];

  // Day names mapping
  final Map<int, String> _dayNames = {
    1: 'Senin',
    2: 'Selasa',
    3: 'Rabu',
    4: 'Kamis',
    5: 'Jumat',
    6: 'Sabtu',
    7: 'Minggu'
  };

  // Getters
  Map<int, List<UserScheduleTemplate>> get templatesByUser => _templatesByUser;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<User> get users => _users;
  List<ShiftTemplate> get shiftTemplates => _shiftTemplates;
  List<Role> get roles => _roles;
  Map<int, String> get dayNames => _dayNames;
  bool get hasTemplates => _templatesByUser.isNotEmpty;
  List<int> get userIds => _templatesByUser.keys.toList();

  // Statistics
  int get totalTemplates {
    int total = 0;
    _templatesByUser.values.forEach((list) => total += list.length);
    return total;
  }

  int get totalUsers => _templatesByUser.keys.length;

  Map<int, int> get templatesByDay {
    Map<int, int> dayCount = {};
    for (int day = 1; day <= 7; day++) {
      dayCount[day] = 0;
    }

    _templatesByUser.values.forEach((templates) {
      templates.forEach((template) {
        dayCount[template.dayOfWeek] = (dayCount[template.dayOfWeek] ?? 0) + 1;
      });
    });

    return dayCount;
  }

  int getMostBusyDay() {
    if (_templatesByUser.isEmpty) return 1;

    final dayCount = templatesByDay;
    int maxDay = 1;
    int maxCount = 0;

    dayCount.forEach((day, count) {
      if (count > maxCount) {
        maxCount = count;
        maxDay = day;
      }
    });

    return maxDay;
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
        Uri.parse(
            '${_services.baseUrl}/schedules/templates?outlet_id=$outletId'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final body = json.decode(response.body);
        final data = body['data'];

        // Mapping data ke model
        Map<int, List<UserScheduleTemplate>> groupedTemplates = {};

        if (data is Map && data.isNotEmpty) {
          (data as Map<String, dynamic>).forEach((userId, templatesList) {
            try {
              int uId = int.parse(userId);
              if (templatesList is List && templatesList.isNotEmpty) {
                List<UserScheduleTemplate> templates = [];
                for (var item in templatesList) {
                  try {
                    templates.add(UserScheduleTemplate.fromJson(item));
                  } catch (e) {
                    print('Error parsing template item: $e');
                  }
                }
                if (templates.isNotEmpty) {
                  groupedTemplates[uId] = templates;
                }
              }
            } catch (e) {
              print('Error processing user $userId templates: $e');
            }
          });
        }

        _templatesByUser = groupedTemplates;

        // Parse meta data
        if (body['meta'] != null) {
          try {
            if (body['meta']['users'] != null) {
              _users = (body['meta']['users'] as List)
                  .map((json) => User.fromJson(json))
                  .toList();
            }
          } catch (e) {
            print('Error parsing users meta: $e');
          }

          try {
            if (body['meta']['shifts'] != null) {
              _shiftTemplates = (body['meta']['shifts'] as List)
                  .map((json) => ShiftTemplate.fromJson(json))
                  .toList();
            }
          } catch (e) {
            print('Error parsing shifts meta: $e');
          }

          try {
            if (body['meta']['roles'] != null) {
              _roles = (body['meta']['roles'] as List)
                  .map((json) => Role.fromJson(json))
                  .toList();
            }
          } catch (e) {
            print('Error parsing roles meta: $e');
          }
        }
      } else {
        throw Exception(
            'Gagal memuat template. Status: ${response.statusCode}');
      }
    } catch (e) {
      _errorMessage = 'Gagal memuat pola jadwal: $e';
      print('Error fetching templates: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Add Template
  Future<bool> addTemplate({
    required int userId,
    required int dayOfWeek,
    required int shiftTemplateId,
    required String roleAtShift,
  }) async {
    try {
      final headers = await _services.getAuthHeaders();
      headers['Content-Type'] = 'application/json';

      final response = await http.post(
        Uri.parse('${_services.baseUrl}/schedules/templates'),
        headers: headers,
        body: json.encode({
          'user_id': userId,
          'outlet_id': outletId,
          'day_of_week': dayOfWeek,
          'shift_template_id': shiftTemplateId,
          'role_at_shift': roleAtShift,
        }),
      );

      if (response.statusCode == 201) {
        await fetchTemplates();
        return true;
      } else {
        final error = json.decode(response.body)['message'] ??
            'Gagal menyimpan pola jadwal.';
        _errorMessage = error;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Terjadi kesalahan koneksi: $e';
      print('Error submitting template: $e');
      notifyListeners();
      return false;
    }
  }

  // Delete Template
  Future<bool> deleteTemplate(int templateId) async {
    try {
      final headers = await _services.getAuthHeaders();

      final response = await http.delete(
        Uri.parse('${_services.baseUrl}/schedules/templates/$templateId'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        await fetchTemplates();
        return true;
      } else {
        final errorMsg = json.decode(response.body)['message'] ??
            'Gagal menghapus pola jadwal.';
        _errorMessage = errorMsg;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Terjadi kesalahan koneksi: $e';
      print('Error deleting template: $e');
      notifyListeners();
      return false;
    }
  }

  // Get templates by user ID
  List<UserScheduleTemplate> getTemplatesByUserId(int userId) {
    return _templatesByUser[userId] ?? [];
  }

  // Get user name by ID
  String getUserName(int userId) {
    final templates = _templatesByUser[userId];
    if (templates != null && templates.isNotEmpty) {
      return templates.first.userName;
    }
    return 'Unknown User';
  }

  // Get day color
  Color getDayColor(int dayOfWeek) {
    const colors = [
      Color(0xFF3B82F6), // Senin - Blue
      Color(0xFF10B981), // Selasa - Green
      Color(0xFFF59E0B), // Rabu - Orange
      Color(0xFFEF4444), // Kamis - Red
      Color(0xFF8B5CF6), // Jumat - Purple
      Color(0xFF06B6D4), // Sabtu - Cyan
      Color(0xFFEC4899), // Minggu - Pink
    ];
    return colors[(dayOfWeek - 1) % colors.length];
  }

  // Clear error
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
