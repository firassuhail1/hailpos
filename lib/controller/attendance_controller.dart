// lib/features/attendance/domain/attendance_controller.dart (Updated to Controller)

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:pos/models/Schedule.dart';
import 'package:pos/services/attendance_services.dart';
import 'package:pos/utils/location.dart';

// Menggunakan 'extends ChangeNotifier'
class AttendanceController extends ChangeNotifier {
  final AttendanceService attendanceService = AttendanceService();
  final LocationHelper locationHelper = LocationHelper();

  AttendanceStatus? _status;
  bool _isLoading = false;
  String? _error;

  AttendanceStatus? get status => _status;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // 1. Ambil Status Absensi
  Future<void> fetchAttendanceStatus() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _status = await attendanceService.getStatus();
    } catch (e) {
      // Pastikan error dicatat sebagai string
      _error = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // 2. Proses Check-in / Check-out
  Future<String> processAttendance(String type) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    String successMessage = '';

    try {
      Position? position = await locationHelper.getCurrentLocation();
      if (position == null) {
        throw Exception(
          'Gagal mendapatkan lokasi GPS. Pastikan izin lokasi diberikan.',
        );
      }

      successMessage = await attendanceService.processAttendance(
        type: type,
        latitude: position.latitude,
        longitude: position.longitude,
      );

      // Refresh status setelah sukses
      await fetchAttendanceStatus();
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      successMessage = '';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
    return successMessage;
  }
}
