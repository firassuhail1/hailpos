import 'dart:developer'; // Untuk menggunakan log atau print dengan detail

class Schedule {
  final int id;
  final int userId;
  final int outletId;
  final String shiftDate;
  final String plannedStart;
  final String plannedEnd;
  final String roleAtShift;
  final String status;
  final String? checkInTime;
  final String? checkOutTime;

  // Field penting lainnya
  final String userName;
  final String? outletName;

  Schedule({
    required this.id,
    required this.userId,
    required this.outletId,
    required this.shiftDate,
    required this.plannedStart,
    required this.plannedEnd,
    required this.roleAtShift,
    required this.status,
    this.checkInTime,
    this.checkOutTime,
    required this.userName,
    this.outletName,
  });

  factory Schedule.fromJson(Map<String, dynamic> json) {
    try {
      // Pastikan semua field wajib (non-nullable) ada dan benar tipenya
      return Schedule(
        id: json['id'] as int,
        userId: json['user_id'] as int,
        outletId: json['outlet_id'] as int,
        shiftDate:
            DateTime.parse(json['shift_date']).toLocal().toIso8601String(),
        plannedStart: json['planned_start'] as String,
        plannedEnd: json['planned_end'] as String,
        roleAtShift: json['role_at_shift'] as String,
        status: json['status'] as String,

        // Field nullable/opsional
        checkInTime: json['check_in_time'] as String?,
        checkOutTime: json['check_out_time'] as String?,

        // Field Relasi (Cek null sebelum mengakses properti)
        userName:
            (json['user'] != null && json['user']['name'] != null)
                ? json['user']['name'] as String
                : 'User Not Loaded',
        outletName:
            (json['outlet'] != null)
                ? json['outlet']['outlet_name'] as String
                : 'Outlet Not Loaded',
      );
    } catch (e, stackTrace) {
      // Mencatat error dan stack trace ke console/log
      log('--- Parsing Schedule FAILED ---', name: 'Schedule.fromJson Error');
      log('Error: $e', name: 'Schedule.fromJson Error');
      log('Data Input: $json', name: 'Schedule.fromJson Error');
      log('Stack Trace: $stackTrace', name: 'Schedule.fromJson Error');

      // Mengeluarkan error baru atau mengembalikan data default/dummy (disarankan)
      throw FormatException('Failed to parse Schedule model: $e');
    }
  }
}

class AttendanceStatus {
  final bool canCheckIn;
  final bool canCheckOut;
  final Schedule? schedule;
  final String message;

  AttendanceStatus({
    required this.canCheckIn,
    required this.canCheckOut,
    this.schedule,
    required this.message,
  });

  factory AttendanceStatus.fromJson(Map<String, dynamic> json) {
    Schedule? parsedSchedule;

    // Blok try-catch utama untuk parsing AttendanceStatus
    try {
      // Jika 'schedule' ada, coba parse menggunakan Schedule.fromJson
      if (json['schedule'] != null) {
        // Panggilan ini akan meneruskan error parsing Schedule ke blok catch di bawah
        parsedSchedule = Schedule.fromJson(json['schedule']);
      }

      return AttendanceStatus(
        canCheckIn: json['can_check_in'] ?? false,
        canCheckOut: json['can_check_out'] ?? false,
        schedule: parsedSchedule,
        message: json['message'] ?? 'Status dimuat.',
      );
    } catch (e, stackTrace) {
      // Mencatat error parsing AttendanceStatus atau error dari Schedule.fromJson
      log(
        '--- Parsing AttendanceStatus FAILED ---',
        name: 'AttendanceStatus.fromJson Error',
      );
      log('Error: $e', name: 'AttendanceStatus.fromJson Error');
      log('Data Input: $json', name: 'AttendanceStatus.fromJson Error');
      log('Stack Trace: $stackTrace', name: 'AttendanceStatus.fromJson Error');

      // Memberikan pesan error yang jelas
      throw FormatException('Failed to parse AttendanceStatus model: $e');
    }
  }
}
