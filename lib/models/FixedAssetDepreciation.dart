class FixedAssetDepreciation {
  final int id;
  final int fixedAssetId;
  final int periodMonth;
  final int periodYear;
  final double depreciationAmount;
  final double accumulatedDepreciation;
  final double bookValue;
  final bool isAdjusted;
  final DateTime calculatedAt;

  FixedAssetDepreciation({
    required this.id,
    required this.fixedAssetId,
    required this.periodMonth,
    required this.periodYear,
    required this.depreciationAmount,
    required this.accumulatedDepreciation,
    required this.bookValue,
    required this.isAdjusted,
    required this.calculatedAt,
  });

  factory FixedAssetDepreciation.fromJson(Map<String, dynamic> json) {
    return FixedAssetDepreciation(
      id: json['id'],
      fixedAssetId: json['fixed_asset_id'],
      periodMonth: json['period_month'],
      periodYear: json['period_year'],
      depreciationAmount: double.parse(json['depreciation_amount'].toString()),
      accumulatedDepreciation: double.parse(
        json['accumulated_depreciation'].toString(),
      ),
      bookValue: double.parse(json['book_value'].toString()),
      isAdjusted: json['is_adjusted'] == true || json['is_adjusted'] == 1,
      calculatedAt: DateTime.parse(json['calculated_at']),
    );
  }

  String get periodName {
    const months = [
      '',
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    return '${months[periodMonth]} $periodYear';
  }
}

class DepreciationSchedule {
  final String period;
  final int month;
  final int year;
  final double depreciationAmount;
  final double accumulatedDepreciation;
  final double bookValue;

  DepreciationSchedule({
    required this.period,
    required this.month,
    required this.year,
    required this.depreciationAmount,
    required this.accumulatedDepreciation,
    required this.bookValue,
  });

  factory DepreciationSchedule.fromJson(Map<String, dynamic> json) {
    return DepreciationSchedule(
      period: json['period'],
      month: json['month'],
      year: json['year'],
      depreciationAmount: double.parse(json['depreciation_amount'].toString()),
      accumulatedDepreciation: double.parse(
        json['accumulated_depreciation'].toString(),
      ),
      bookValue: double.parse(json['book_value'].toString()),
    );
  }
}
