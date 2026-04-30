class LocationData {
  final String id;
  final String name;

  LocationData({required this.id, required this.name});

  factory LocationData.fromJson(Map<String, dynamic> json) {
    return LocationData(
      id: json['id'].toString(),
      name: json['name'],
    );
  }

  // Metode untuk mengonversi kembali ke JSON (opsional, jika perlu mengirim data ke API)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
    };
  }

  @override
  String toString() {
    return 'LocationData(id: $id, name: $name)';
  }
}
