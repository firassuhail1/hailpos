import 'package:pos/models/User.dart';
import 'dart:developer';

class SalesTarget {
  final int id;
  final int outletId;
  final int year;
  final int month;
  final double targetAmount;
  final int? targetTransactions;
  final double? targetProfit;
  final String? notes;
  final String createdAt;
  final String updatedAt;

  // Relationships
  final User? createdByUser;

  SalesTarget({
    required this.id,
    required this.outletId,
    required this.year,
    required this.month,
    required this.targetAmount,
    this.targetTransactions,
    this.targetProfit,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
    this.createdByUser,
  });

  factory SalesTarget.fromJson(Map<String, dynamic> json) {
    try {
      return SalesTarget(
        id: json['id'] as int? ?? 0,
        outletId: json['outlet_id'] as int? ?? 0,
        year: json['year'] as int? ?? DateTime.now().year,
        month: json['month'] as int? ?? DateTime.now().month,
        targetAmount: _parseDouble(json['target_amount']),
        targetTransactions: json['target_transactions'] as int?,
        targetProfit: _parseDouble(json['target_profit']),
        notes: json['notes'] as String?,
        createdAt: json['created_at'],
        updatedAt: json['updated_at'],
        createdByUser:
            json['created_by_user'] != null
                ? User.fromJson(json['created_by_user'] as Map<String, dynamic>)
                : null,
      );
    } catch (e, stackTrace) {
      // Log error untuk debugging
      print('Error parsing SalesTarget: $e');
      print('Stack trace: $stackTrace');
      print('JSON data: $json');

      // Throw error dengan informasi lebih jelas
      throw FormatException(
        'Failed to parse SalesTarget from JSON: $e',
        json.toString(),
      );
    }
  }

  // Helper method untuk parsing double dengan aman
  static double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) {
      return double.tryParse(value) ?? 0.0;
    }
    return 0.0;
  }

  Map<String, dynamic> toJson() {
    return {
      'outlet_id': outletId,
      'year': year,
      'month': month,
      'target_amount': targetAmount,
      'target_transactions': targetTransactions,
      'target_profit': targetProfit,
      'notes': notes,
    };
  }

  String get monthName {
    const months = [
      '',
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];
    return months[month];
  }

  String get periodLabel => '$monthName $year';
}

// Target Achievement Model
class TargetAchievement {
  final TargetPeriod period;
  final TargetData target;
  final ActualData actual;
  final AchievementData achievement;

  TargetAchievement({
    required this.period,
    required this.target,
    required this.actual,
    required this.achievement,
  });

  factory TargetAchievement.fromJson(Map<String, dynamic> json) {
    try {
      // Lakukan parsing dengan aman
      return TargetAchievement(
        period: TargetPeriod.fromJson(json['period']),
        target: TargetData.fromJson(json['target']),
        actual: ActualData.fromJson(json['actual']),
        achievement: AchievementData.fromJson(json['achievement']),
      );
    } catch (e, stacktrace) {
      // 1. Catat error dan stacktrace
      log(
        'TargetAchievement parsing failed!',
        error: e,
        stackTrace: stacktrace,
        name: 'TargetAchievementModel',
      );

      throw FormatException(
        'Failed to load TargetAchievement from JSON. Data integrity error: $e',
      );
    }
  }
}

class TargetPeriod {
  final int year;
  final int month;
  final String monthName;

  TargetPeriod({
    required this.year,
    required this.month,
    required this.monthName,
  });

  factory TargetPeriod.fromJson(Map<String, dynamic> json) {
    try {
      return TargetPeriod(
        // Memberi nilai default 0 jika year/month hilang atau null
        year: json['year'] ?? 0,
        month: json['month'] ?? 0,
        // Memberi nilai default string kosong jika month_name hilang atau null
        monthName: json['month_name'] ?? '',
      );
    } catch (e, stacktrace) {
      // Mencatat (logging) error dan stacktrace ke konsol untuk debugging
      log(
        'TargetPeriod parsing failed!',
        error: e,
        stackTrace: stacktrace,
        name: 'TargetPeriodModel',
      );

      // Melemparkan (throw) error baru yang lebih informatif.
      throw FormatException(
        'Failed to parse TargetPeriod from JSON. Data integrity error: $e',
      );
    }
  }
}

class TargetData {
  final double sales;
  final int transactions;
  final double profit;
  final bool hasTarget;

  TargetData({
    required this.sales,
    required this.transactions,
    required this.profit,
    required this.hasTarget,
  });

  factory TargetData.fromJson(Map<String, dynamic> json) {
    print("melakukan parsing target data");
    print(json);
    try {
      return TargetData(
        sales: double.parse(json['target_amount'] ?? "0"),
        transactions: json['target_transactions'] ?? 0,
        profit: double.parse(json['target_profit'] ?? "0"),
        hasTarget: json['has_target'] ?? false,
      );
    } catch (e, stacktrace) {
      // Mencatat error dan stacktrace ke konsol tanpa mencetak data JSON yang mentah
      log(
        'TargetData parsing failed!',
        error: e,
        stackTrace: stacktrace,
        name: 'TargetDataModel',
      );

      // Melempar error baru yang lebih informatif untuk ditangani oleh layer service
      throw FormatException(
        'Failed to parse TargetData from JSON. Data integrity error: $e',
      );
    }
  }
}

class ActualData {
  final double sales;
  final int transactions;
  final double profit;

  ActualData({
    required this.sales,
    required this.transactions,
    required this.profit,
  });

  factory ActualData.fromJson(Map<String, dynamic> json) {
    try {
      return ActualData(
        // Menggunakan null-aware operator (??) untuk menangani nilai null/hilang
        // dan memastikan konversi tipe data ke Double/Int yang benar.
        sales: (json['sales'] ?? 0).toDouble(),
        transactions: json['transactions'] ?? 0,
        profit: (json['profit'] ?? 0).toDouble(),
      );
    } catch (e, stacktrace) {
      // Mencatat (logging) error dan stacktrace ke konsol untuk debugging
      log(
        'ActualData parsing failed!',
        error: e,
        stackTrace: stacktrace,
        name: 'ActualDataModel',
      );

      // Melemparkan (throw) error baru yang lebih informatif.
      // Error ini akan ditangkap oleh layer service atau repository di atasnya.
      throw FormatException(
        'Failed to parse ActualData from JSON. Data integrity error: $e',
      );
    }
  }
}

class AchievementData {
  final double salesPercentage;
  final double transactionPercentage;
  final double profitPercentage;
  final String status;

  AchievementData({
    required this.salesPercentage,
    required this.transactionPercentage,
    required this.profitPercentage,
    required this.status,
  });

  factory AchievementData.fromJson(Map<String, dynamic> json) {
    try {
      return AchievementData(
        // Menggunakan null-aware operator (??) untuk menyediakan nilai default
        // dan memastikan konversi tipe data yang benar.
        salesPercentage: (json['sales_percentage'] ?? 0).toDouble(),
        transactionPercentage: (json['transaction_percentage'] ?? 0).toDouble(),
        profitPercentage: (json['profit_percentage'] ?? 0).toDouble(),
        status: json['status'] ?? 'not_achieved',
      );
    } catch (e, stacktrace) {
      // Mencatat (logging) error dan stacktrace ke konsol untuk debugging
      log(
        'AchievementData parsing failed!',
        error: e,
        stackTrace: stacktrace,
        name: 'AchievementDataModel',
      );

      // Melemparkan (throw) error baru yang lebih informatif.
      throw FormatException(
        'Failed to parse AchievementData from JSON. Data integrity error: $e',
      );
    }
  }

  bool get isAchieved => status == 'achieved';
}

// Sales Target Form Data
class SalesTargetFormData {
  final int outletId;
  final int year;
  final int month;
  final double targetAmount;
  final int? targetTransactions;
  final double? targetProfit;
  final String? notes;

  SalesTargetFormData({
    required this.outletId,
    required this.year,
    required this.month,
    required this.targetAmount,
    this.targetTransactions,
    this.targetProfit,
    this.notes,
  });

  Map<String, dynamic> toJson() {
    return {
      'outlet_id': outletId,
      'year': year,
      'month': month,
      'target_amount': targetAmount,
      'target_transactions': targetTransactions,
      'target_profit': targetProfit,
      'notes': notes,
    };
  }
}
