import 'package:intl/intl.dart';

String formatter(dynamic digit) {
  if (digit == null) return '0';

  // Buang semua karakter yang bukan angka, titik, minus
  final cleaned = digit.toString().replaceAll(RegExp(r'[^0-9\.\-]'), '');

  // Parse ke num dengan tryParse
  final value = num.tryParse(cleaned) ?? 0;

  return NumberFormat('#,###.##', 'id_ID').format(value);
}

String shortFormatter(double value) {
  if (value >= 1000000000) {
    return '${(value / 1000000000).toStringAsFixed(1)}M';
  } else if (value >= 1000000) {
    return '${(value / 1000000).toStringAsFixed(1)}Jt';
  } else if (value >= 1000) {
    return '${(value / 1000).toStringAsFixed(0)}K';
  } else {
    return value.toStringAsFixed(0);
  }
}

String formatDateShort(String dateString) {
  try {
    DateTime date = DateTime.parse(dateString);
    List<String> months = [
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
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  } catch (e) {
    return dateString;
  }
}

const String unknownDate = 'Tanggal Tidak Ditemukan';
const String fallbackDateString =
    '2000-01-01'; // String tanggal ISO 8601 yang aman

String formatDateString(dynamic dateValue, String formatString) {
  if (dateValue is! String || dateValue.isEmpty || dateValue == 'null') {
    return unknownDate;
  }
  try {
    final dateTime = DateTime.parse(dateValue);
    return DateFormat(formatString).format(dateTime);
  } catch (e) {
    // Jika parsing gagal, tampilkan pesan error
    return 'Format Tanggal Error';
  }
}

String formatNumber(dynamic value) {
  if (value == null) return '';

  // Pastikan jadi num
  final num number = value is num ? value : num.tryParse(value.toString()) ?? 0;

  // Kalau .00 → buang desimal
  if (number % 1 == 0) {
    return number.toInt().toString();
  }

  // Kalau ada desimal → tampilkan apa adanya
  return number.toString();
}
