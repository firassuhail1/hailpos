class Role {
  final int id;
  final String role;
  DateTime createdAt;

  Role({
    required this.id,
    required this.role,
    required this.createdAt,
  });

  factory Role.fromJson(Map<String, dynamic> json) {
    return Role(
      id: json['id'],
      role: json['role'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'role': role,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
