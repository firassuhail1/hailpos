class UserScheduleTemplate {
  final int id;
  final int userId;
  final int outletId;
  final int shiftTemplateId;
  final int dayOfWeek; // 1-7
  final String roleAtShift;

  // Relasi
  final String userName;
  final String shiftName;
  final String outletName;

  UserScheduleTemplate({
    required this.id,
    required this.userId,
    required this.outletId,
    required this.shiftTemplateId,
    required this.dayOfWeek,
    required this.roleAtShift,
    required this.userName,
    required this.shiftName,
    required this.outletName,
  });

  factory UserScheduleTemplate.fromJson(Map<String, dynamic> json) {
    print('Parsing UserScheduleTemplate from JSON: $json'); // Debug

    return UserScheduleTemplate(
      id: _parseInt(json['id']),
      userId: _parseInt(json['user_id']),
      outletId: _parseInt(json['outlet_id']),
      shiftTemplateId: _parseInt(json['shift_template_id']),
      dayOfWeek: _parseInt(json['day_of_week'], defaultValue: 1),
      roleAtShift: _parseString(json['role_at_shift']),
      userName: _extractName(json, 'user'),
      shiftName: _extractName(json, 'shift_template'),
      outletName: _extractName(json, 'outlet'),
    );
  }

  // Helper method untuk parse int dengan null safety
  static int _parseInt(dynamic value, {int defaultValue = 0}) {
    if (value == null) return defaultValue;
    if (value is int) return value;
    if (value is String) {
      return int.tryParse(value) ?? defaultValue;
    }
    return defaultValue;
  }

  // Helper method untuk parse string dengan null safety
  static String _parseString(dynamic value, {String defaultValue = ''}) {
    if (value == null) return defaultValue;
    return value.toString();
  }

  // Helper method untuk extract name dari relasi dengan null safety
  static String _extractName(Map<String, dynamic> json, String key) {
    try {
      // Cek apakah key exists dan bukan null
      if (!json.containsKey(key) || json[key] == null) {
        print('Key "$key" not found or null in JSON');
        return 'N/A';
      }

      final relationData = json[key];

      // Cek apakah relationData adalah Map
      if (relationData is! Map) {
        print('Key "$key" is not a Map: ${relationData.runtimeType}');
        return 'N/A';
      }

      final relationMap = relationData as Map<String, dynamic>;

      // Cek apakah 'name' exists
      if (!relationMap.containsKey('name') || relationMap['name'] == null) {
        print('Name field not found in "$key"');
        return 'N/A';
      }

      return relationMap['name'].toString();
    } catch (e) {
      print('Error extracting $key name: $e');
      return 'N/A';
    }
  }

  // Method untuk debugging
  @override
  String toString() {
    return 'UserScheduleTemplate(id: $id, userId: $userId, userName: $userName, '
        'dayOfWeek: $dayOfWeek, shiftName: $shiftName, roleAtShift: $roleAtShift)';
  }

  // Method toJson untuk keperluan serialisasi (opsional)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'outlet_id': outletId,
      'shift_template_id': shiftTemplateId,
      'day_of_week': dayOfWeek,
      'role_at_shift': roleAtShift,
      'user': {'name': userName},
      'shift_template': {'name': shiftName},
      'outlet': {'name': outletName},
    };
  }
}
