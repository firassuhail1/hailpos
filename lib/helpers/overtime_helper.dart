import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Helper class for Overtime related functions
/// All data is DYNAMIC from backend/outlet settings, NOT HARDCODED
class OvertimeHelper {
  /// Format currency
  static String formatCurrency(double amount) {
    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    return formatter.format(amount);
  }

  /// Format date
  static String formatDate(DateTime date) {
    return DateFormat('dd MMMM yyyy', 'id_ID').format(date);
  }

  /// Format date short
  static String formatDateShort(DateTime date) {
    return DateFormat('dd MMM yyyy', 'id_ID').format(date);
  }

  /// Get overtime type label
  static String getOvertimeTypeLabel(String type) {
    switch (type.toLowerCase()) {
      case 'weekday':
        return 'Hari Kerja';
      case 'weekend':
        return 'Weekend';
      case 'holiday':
        return 'Hari Libur';
      default:
        return type;
    }
  }

  /// Get overtime type description WITH DYNAMIC MULTIPLIER from outlet
  /// This is DYNAMIC, not hardcoded!
  static String getOvertimeTypeDescription(
    String type,
    Map<String, dynamic>? outletSettings,
  ) {
    if (outletSettings == null) {
      return 'Memuat...';
    }

    double multiplier = 1.5; // default fallback

    switch (type.toLowerCase()) {
      case 'weekday':
        multiplier =
            outletSettings['overtime_weekday_multiplier']?.toDouble() ?? 1.5;
        break;
      case 'weekend':
        multiplier =
            outletSettings['overtime_weekend_multiplier']?.toDouble() ?? 2.0;
        break;
      case 'holiday':
        multiplier =
            outletSettings['overtime_holiday_multiplier']?.toDouble() ?? 3.0;
        break;
    }

    return '${multiplier}x dari upah normal';
  }

  /// Get overtime type color
  static Color getOvertimeTypeColor(String type) {
    switch (type.toLowerCase()) {
      case 'weekday':
        return Colors.blue;
      case 'weekend':
        return Colors.orange;
      case 'holiday':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  /// Get overtime type icon
  static IconData getOvertimeTypeIcon(String type) {
    switch (type.toLowerCase()) {
      case 'weekday':
        return Icons.calendar_today;
      case 'weekend':
        return Icons.weekend;
      case 'holiday':
        return Icons.celebration;
      default:
        return Icons.schedule;
    }
  }

  /// Get status label in Indonesian
  static String getStatusLabel(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return 'Menunggu';
      case 'approved':
        return 'Disetujui';
      case 'rejected':
        return 'Ditolak';
      case 'paid':
        return 'Dibayar';
      default:
        return status;
    }
  }

  /// Get status color
  static Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Colors.orange;
      case 'approved':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      case 'paid':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  /// Get status icon
  static IconData getStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Icons.hourglass_empty;
      case 'approved':
        return Icons.check_circle;
      case 'rejected':
        return Icons.cancel;
      case 'paid':
        return Icons.payments;
      default:
        return Icons.help_outline;
    }
  }

  /// Build status badge widget
  static Widget buildStatusBadge(String status) {
    final color = getStatusColor(status);
    final label = getStatusLabel(status);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(getStatusIcon(status), size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            label.toUpperCase(),
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  /// Build overtime type chip with DYNAMIC description
  static Widget buildOvertimeTypeChip(
    String type,
    Map<String, dynamic>? outletSettings,
  ) {
    final color = getOvertimeTypeColor(type);
    final label = getOvertimeTypeLabel(type);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(getOvertimeTypeIcon(type), size: 14, color: color),
          const SizedBox(width: 4),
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
    );
  }

  /// Calculate hourly rate from user salary (same as backend logic)
  static double calculateHourlyRate(
    String salaryType,
    double basicSalary,
    double hourlyRate,
    double dailyRate,
  ) {
    switch (salaryType.toLowerCase()) {
      case 'monthly':
        // 173 = average working hours per month (8 hours × 21.6 days)
        return basicSalary / 173;
      case 'hourly':
        return hourlyRate;
      case 'daily':
        // Assume 8 hours per day
        return dailyRate / 8;
      default:
        return 0;
    }
  }

  /// Calculate overtime amount (for preview before submit)
  static double calculateOvertimeAmount({
    required double hourlyRate,
    required double totalHours,
    required double multiplier,
  }) {
    return hourlyRate * totalHours * multiplier;
  }

  /// Format hours to display (e.g., "2.5 jam" or "2 jam 30 menit")
  static String formatHours(double hours) {
    if (hours == hours.floor()) {
      return '${hours.toInt()} jam';
    }

    final fullHours = hours.floor();
    final minutes = ((hours - fullHours) * 60).round();

    if (fullHours == 0) {
      return '$minutes menit';
    }

    return '$fullHours jam $minutes menit';
  }

  /// Get all overtime types with DYNAMIC data from outlet
  static List<Map<String, dynamic>> getOvertimeTypes(
    Map<String, dynamic>? outletSettings,
  ) {
    return [
      {
        'value': 'weekday',
        'label': 'Hari Kerja',
        'description': getOvertimeTypeDescription('weekday', outletSettings),
        'icon': Icons.calendar_today,
        'color': Colors.blue,
      },
      {
        'value': 'weekend',
        'label': 'Weekend',
        'description': getOvertimeTypeDescription('weekend', outletSettings),
        'icon': Icons.weekend,
        'color': Colors.orange,
      },
      {
        'value': 'holiday',
        'label': 'Hari Libur',
        'description': getOvertimeTypeDescription('holiday', outletSettings),
        'icon': Icons.celebration,
        'color': Colors.red,
      },
    ];
  }

  /// Get multiplier from outlet settings
  static double getMultiplier(
    String overtimeType,
    Map<String, dynamic>? outletSettings,
  ) {
    if (outletSettings == null) return 1.5;

    switch (overtimeType.toLowerCase()) {
      case 'weekday':
        return outletSettings['overtime_weekday_multiplier']?.toDouble() ?? 1.5;
      case 'weekend':
        return outletSettings['overtime_weekend_multiplier']?.toDouble() ?? 2.0;
      case 'holiday':
        return outletSettings['overtime_holiday_multiplier']?.toDouble() ?? 3.0;
      default:
        return 1.5;
    }
  }

  /// Format time range display
  static String formatTimeRange(String startTime, String endTime) {
    return '$startTime - $endTime';
  }

  /// Parse time string to minutes
  static int timeToMinutes(String time) {
    final parts = time.split(':');
    if (parts.length != 2) return 0;

    final hours = int.tryParse(parts[0]) ?? 0;
    final minutes = int.tryParse(parts[1]) ?? 0;

    return (hours * 60) + minutes;
  }

  /// Calculate duration between two times
  static double calculateDuration(String startTime, String endTime) {
    final startMinutes = timeToMinutes(startTime);
    final endMinutes = timeToMinutes(endTime);

    int totalMinutes = endMinutes - startMinutes;
    if (totalMinutes < 0) {
      totalMinutes += 24 * 60; // Handle overnight
    }

    return totalMinutes / 60.0;
  }

  /// Validate time range
  static String? validateTimeRange(String? startTime, String? endTime) {
    if (startTime == null || endTime == null) {
      return 'Pilih jam mulai dan selesai';
    }

    final startMinutes = timeToMinutes(startTime);
    final endMinutes = timeToMinutes(endTime);

    if (endMinutes <= startMinutes) {
      return 'Jam selesai harus lebih dari jam mulai';
    }

    return null;
  }

  /// Get overtime summary text
  static String getOvertimeSummary({
    required DateTime overtimeDate,
    required String startTime,
    required String endTime,
    required String overtimeType,
    required double totalHours,
    required double overtimeAmount,
  }) {
    return '''
Tanggal: ${formatDate(overtimeDate)}
Waktu: ${formatTimeRange(startTime, endTime)}
Tipe: ${getOvertimeTypeLabel(overtimeType)}
Durasi: ${formatHours(totalHours)}
Total: ${formatCurrency(overtimeAmount)}
''';
  }
}
