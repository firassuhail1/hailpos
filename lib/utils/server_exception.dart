class ServerException implements Exception {
  final String message;

  ServerException(this.message);

  @override
  String toString() {
    // Kita sengaja hanya mengembalikan pesan, tanpa awalan 'Exception: '
    return message;
  }
}
