// shift_template.dart
class ShiftTemplate {
  final int id;
  final String name;
  final String startTime;
  final String endTime;

  ShiftTemplate(
      {required this.id,
      required this.name,
      required this.startTime,
      required this.endTime});

  factory ShiftTemplate.fromJson(Map<String, dynamic> json) {
    return ShiftTemplate(
      id: json['id'] ?? 1,
      name: json['name'] ?? "N/A",
      startTime: json['start_time'] ?? "N/A",
      endTime: json['end_time'] ?? "N/A",
    );
  }
}
