class User {
  final int id;
  final String role;
  final String name;
  final String? alamat;
  final String? noHp;
  final String? email;
  final String status;
  final String? image;
  final String? position;
  final int paymentDay;
  final DateTime createdAt;
  final DateTime updatedAt;

  User({
    required this.id,
    required this.role,
    required this.name,
    this.alamat,
    this.noHp,
    this.email,
    required this.status,
    this.image,
    this.position,
    required this.paymentDay,
    required this.createdAt,
    required this.updatedAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    try {
      return User(
        id: json['id'] ?? 0,
        role: json['role'] ?? 'unknown',
        name: json['name'] ?? 'no name',
        email: json['email'],
        alamat: json['address'],
        noHp: json['phone'],
        status: json['status'] ?? 'inactive',
        image: json['image'],
        position: json['position'],
        paymentDay: json['payment_day'] ?? 2,
        createdAt:
            DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
        updatedAt:
            DateTime.tryParse(json['updated_at'] ?? '') ?? DateTime.now(),
      );
    } catch (e) {
      // Log error biar gampang debug
      print("❌ Error parsing User: $e");
      print("❌ Data json: $json");

      // Kembalikan default agar app tidak crash
      return User(
        id: 0,
        role: 'unknown',
        name: 'unknown',
        status: 'unknown',
        paymentDay: 2,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
    }
  }

  Map<String, dynamic> toJson() {
    try {
      return {
        'id': id,
        'role': role,
        'name': name,
        'email': email,
        'address': alamat,
        'phone': noHp,
        'status': status,
        'image': image,
        'created_at': createdAt.toIso8601String(),
        'updated_at': updatedAt.toIso8601String(),
      };
    } catch (e) {
      print("❌ Error converting User toJson: $e");

      return {
        'id': 0,
        'role': 'unknown',
        'name': 'unknown',
        'status': 'unknown',
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      };
    }
  }
}
