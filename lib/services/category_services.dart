import 'dart:convert';
import 'package:pos/models/Category.dart';
import 'package:pos/database/local_database.dart' as db;
import 'package:pos/services/services.dart';
import 'package:http/http.dart' as http;

class CategoryServices {
  final MainServices services = MainServices();
  final _database = db.localDb;

  Future<List<Category>> fetchCategories() async {
    final headers = await services.getAuthHeaders();

    try {
      final response = await http
          .get(Uri.parse("${services.baseUrl}/categories"), headers: headers)
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        final List<dynamic> rawData = jsonData['data'];

        // ✅ Simpan ke Drift
        final categoriesForDrift =
            rawData.map((cat) {
              return db.CategoryLocalData(
                id: cat['id'],
                nameCategory: cat['name_category'] ?? cat['name'] ?? '',
                taxSettingId: cat['tax_setting_id'],
              );
            }).toList();

        await _database.upsertCategories(categoriesForDrift);

        return rawData.map((json) => Category.fromJson(json)).toList();
      } else {
        throw Exception("Server error: ${response.statusCode}");
      }
    } catch (e) {
      print("CategoryServices offline fallback: $e");

      // ✅ Fallback ke Drift
      final localCategories = await _database.getAllCategories();
      if (localCategories.isEmpty) throw Exception("Database lokal kosong.");

      return localCategories
          .map((c) => Category(id: c.id, name: c.nameCategory))
          .toList();
    }
  }

  Future<bool> deleteCategory(int id) async {
    final headers = await services.getAuthHeaders();

    final response = await http.delete(
      Uri.parse("${services.baseUrl}/categories/$id"),
      headers:
          headers, // ✅ ini juga bug minor, headers tidak dikirim sebelumnya
    );

    return response.statusCode == 200;
  }

  Future<bool> updateCategory(int id, String newName) async {
    final response = await http.put(
      Uri.parse("${services.baseUrl}/categories/$id"),
      headers: await services.getAuthHeaders(),
      body: jsonEncode({"nama_kategori": newName}),
    );

    return response.statusCode == 200;
  }

  Future<bool> createCategory(String name) async {
    final response = await http.post(
      Uri.parse("${services.baseUrl}/categories"),
      headers: await services.getAuthHeaders(),
      body: jsonEncode({"nama_kategori": name}),
    );

    return response.statusCode == 201;
  }
}
