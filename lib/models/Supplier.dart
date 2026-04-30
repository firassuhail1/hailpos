class Supplier {
  final int id;
  final String nama;
  final String contactPerson;
  final String? noHp;
  final String? email;
  final String? alamat;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  Supplier({
    required this.id,
    required this.nama,
    required this.contactPerson,
    this.noHp,
    this.email,
    this.alamat,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Supplier.fromJson(Map<String, dynamic> json) {
    return Supplier(
      id: json['id'],
      nama: json['nama'],
      contactPerson: json['contact_person'],
      noHp: json['no_hp'],
      email: json['email'],
      alamat: json['alamat'],
      notes: json['notes'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nama': nama,
      'contact_person': contactPerson,
      'no_hp': noHp,
      'email': email,
      'alamat': alamat,
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}
