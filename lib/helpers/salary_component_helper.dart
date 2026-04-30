import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Helper class for Salary Component related functions
/// All mappings are DYNAMIC, can be extended from backend templates
class SalaryComponentHelper {
  /// Format currency
  static String formatCurrency(double amount) {
    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    return formatter.format(amount);
  }

  /// Get component type label
  static String getComponentTypeLabel(String type) {
    switch (type.toLowerCase()) {
      case 'allowance':
        return 'Tunjangan';
      case 'deduction':
        return 'Potongan';
      default:
        return type;
    }
  }

  /// Get component type color
  static Color getComponentTypeColor(String type) {
    switch (type.toLowerCase()) {
      case 'allowance':
        return Colors.green;
      case 'deduction':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  /// Get component type icon
  static IconData getComponentTypeIcon(String type) {
    switch (type.toLowerCase()) {
      case 'allowance':
        return Icons.add_circle;
      case 'deduction':
        return Icons.remove_circle;
      default:
        return Icons.payments;
    }
  }

  /// Get component name by code (can be extended from backend templates)
  static String getComponentName(String code) {
    final Map<String, String> codeToName = {
      'transport': 'Tunjangan Transport',
      'meal': 'Tunjangan Makan',
      'communication': 'Tunjangan Komunikasi',
      'position': 'Tunjangan Jabatan',
      'housing': 'Tunjangan Perumahan',
      'health': 'Tunjangan Kesehatan',
      'education': 'Tunjangan Pendidikan',
      'other_allowance': 'Tunjangan Lainnya',
      'loan': 'Potongan Pinjaman',
      'advance': 'Potongan Kasbon',
      'other_deduction': 'Potongan Lainnya',
    };

    return codeToName[code.toLowerCase()] ?? code;
  }

  /// Get component icon by code
  static IconData getComponentIcon(String code) {
    final Map<String, IconData> codeToIcon = {
      'transport': Icons.directions_car,
      'meal': Icons.restaurant,
      'communication': Icons.phone,
      'position': Icons.work,
      'housing': Icons.home,
      'health': Icons.medical_services,
      'education': Icons.school,
      'other_allowance': Icons.more_horiz,
      'loan': Icons.account_balance,
      'advance': Icons.money_off,
      'other_deduction': Icons.remove_circle_outline,
    };

    return codeToIcon[code.toLowerCase()] ?? Icons.payments;
  }

  /// Get component description by code
  static String getComponentDescription(String code) {
    final Map<String, String> codeToDescription = {
      'transport': 'Tunjangan transportasi bulanan',
      'meal': 'Tunjangan makan bulanan',
      'communication': 'Tunjangan pulsa/internet',
      'position': 'Tunjangan sesuai posisi',
      'housing': 'Tunjangan sewa rumah/kos',
      'health': 'Tunjangan kesehatan tambahan',
      'education': 'Tunjangan pendidikan anak',
      'other_allowance': 'Tunjangan lain-lain',
      'loan': 'Cicilan pinjaman karyawan',
      'advance': 'Cicilan kasbon/uang muka',
      'other_deduction': 'Potongan lain-lain',
    };

    return codeToDescription[code.toLowerCase()] ?? '';
  }

  /// Get applicable to label
  static String getApplicableToLabel(String applicableTo) {
    switch (applicableTo.toLowerCase()) {
      case 'all':
        return 'Semua Tipe Gaji';
      case 'monthly':
        return 'Gaji Bulanan';
      case 'hourly':
        return 'Upah Per Jam';
      case 'daily':
        return 'Upah Harian';
      default:
        return applicableTo;
    }
  }

  /// Get applicable to icon
  static IconData getApplicableToIcon(String applicableTo) {
    switch (applicableTo.toLowerCase()) {
      case 'all':
        return Icons.people;
      case 'monthly':
        return Icons.calendar_month;
      case 'hourly':
        return Icons.access_time;
      case 'daily':
        return Icons.today;
      default:
        return Icons.help_outline;
    }
  }

  /// Build component type badge
  static Widget buildTypeBadge(String type) {
    final color = getComponentTypeColor(type);
    final label = getComponentTypeLabel(type);
    final icon = getComponentTypeIcon(type);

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
          Icon(icon, size: 14, color: color),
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

  /// Build info badge (for taxable, applicable_to, etc)
  static Widget buildInfoBadge({
    required String label,
    required Color color,
    IconData? icon,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: color),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  /// Get taxable label
  static String getTaxableLabel(bool isTaxable) {
    return isTaxable ? 'Kena Pajak' : 'Bebas Pajak';
  }

  /// Get taxable color
  static Color getTaxableColor(bool isTaxable) {
    return isTaxable ? Colors.orange : Colors.blue;
  }

  /// Get active status label
  static String getActiveStatusLabel(bool isActive) {
    return isActive ? 'Aktif' : 'Nonaktif';
  }

  /// Get active status color
  static Color getActiveStatusColor(bool isActive) {
    return isActive ? Colors.green : Colors.grey;
  }

  /// Get component category color (for detailed display)
  static Color getCategoryColor(String category) {
    // Earning categories
    if ([
      'basic_salary',
      'hourly_wage',
      'allowance',
      'overtime',
      'bonus',
      'incentive',
      'thr',
      'other_earning',
    ].contains(category)) {
      return Colors.green;
    }
    // Deduction categories
    else if ([
      'late_penalty',
      'absence_penalty',
      'bpjs_kesehatan',
      'bpjs_ketenagakerjaan',
      'tax',
      'loan',
      'advance',
      'other_deduction',
    ].contains(category)) {
      return Colors.red;
    }
    return Colors.grey;
  }

  /// Get category label (for payroll components)
  static String getCategoryLabel(String category) {
    final Map<String, String> categoryLabels = {
      // Earnings
      'basic_salary': 'Gaji Pokok',
      'hourly_wage': 'Upah Kerja',
      'allowance': 'Tunjangan',
      'overtime': 'Lembur',
      'bonus': 'Bonus',
      'incentive': 'Insentif',
      'thr': 'THR',
      'other_earning': 'Penghasilan Lain',
      // Deductions
      'late_penalty': 'Potongan Telat',
      'absence_penalty': 'Potongan Alpha',
      'bpjs_kesehatan': 'BPJS Kesehatan',
      'bpjs_ketenagakerjaan': 'BPJS Ketenagakerjaan',
      'tax': 'Pajak',
      'loan': 'Pinjaman',
      'advance': 'Kasbon',
      'other_deduction': 'Potongan Lain',
    };

    return categoryLabels[category.toLowerCase()] ?? category;
  }

  /// Parse component templates from backend
  /// This allows dynamic component types from backend
  static Map<String, dynamic> parseTemplate(Map<String, dynamic> template) {
    return {
      'code': template['code'],
      'name': template['name'],
      'description': template['description'] ?? '',
      'is_taxable': template['is_taxable'] ?? true,
      'icon': getComponentIcon(template['code']),
    };
  }

  /// Group components by type for display
  static Map<String, List<Map<String, dynamic>>> groupComponentsByType(
    List<Map<String, dynamic>> components,
  ) {
    final Map<String, List<Map<String, dynamic>>> grouped = {
      'allowance': [],
      'deduction': [],
    };

    for (var component in components) {
      final type = component['type']?.toString().toLowerCase() ?? 'allowance';
      grouped[type]?.add(component);
    }

    return grouped;
  }

  /// Calculate total by type
  static Map<String, double> calculateTotals(
    List<Map<String, dynamic>> components,
  ) {
    double totalAllowances = 0;
    double totalDeductions = 0;

    for (var component in components) {
      final type = component['type']?.toString().toLowerCase();
      final amount = (component['amount'] ?? 0).toDouble();
      final isActive = component['is_active'] ?? true;

      if (!isActive) continue;

      if (type == 'allowance') {
        totalAllowances += amount;
      } else if (type == 'deduction') {
        totalDeductions += amount;
      }
    }

    return {
      'allowances': totalAllowances,
      'deductions': totalDeductions,
      'net': totalAllowances - totalDeductions,
    };
  }

  /// Get salary type label
  static String getSalaryTypeLabel(String salaryType) {
    switch (salaryType.toLowerCase()) {
      case 'monthly':
        return 'Bulanan';
      case 'hourly':
        return 'Per Jam';
      case 'daily':
        return 'Harian';
      default:
        return salaryType;
    }
  }

  /// Build component summary card data
  static Map<String, dynamic> buildSummaryData(
    List<Map<String, dynamic>> components,
  ) {
    final totals = calculateTotals(components);
    final grouped = groupComponentsByType(components);

    return {
      'total_allowances': totals['allowances'],
      'total_deductions': totals['deductions'],
      'net_amount': totals['net'],
      'allowances_count': grouped['allowance']?.length ?? 0,
      'deductions_count': grouped['deduction']?.length ?? 0,
      'active_count': components.where((c) => c['is_active'] == true).length,
      'inactive_count': components.where((c) => c['is_active'] == false).length,
    };
  }

  /// Format component details for display
  static String formatComponentDetails({
    required String componentName,
    required double amount,
    required String applicableTo,
    required bool isTaxable,
    required bool isActive,
    String? notes,
  }) {
    final List<String> details = [];

    details.add('Jumlah: ${formatCurrency(amount)}');
    details.add('Berlaku: ${getApplicableToLabel(applicableTo)}');
    details.add('Status: ${getActiveStatusLabel(isActive)}');
    details.add('Pajak: ${getTaxableLabel(isTaxable)}');

    if (notes != null && notes.isNotEmpty) {
      details.add('Catatan: $notes');
    }

    return details.join('\n');
  }
}
