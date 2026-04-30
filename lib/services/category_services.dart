import 'dart:convert';
import 'package:pos/models/Category.dart';
import 'package:pos/services/services.dart';
import 'package:http/http.dart' as http;

class CategoryServices {
  final MainServices services = MainServices();

  Future<List<Category>> fetchCategories() async {
    final headers = await services.getAuthHeaders();

    final response = await http.get(
      Uri.parse("${services.baseUrl}/categories"),
      headers: headers,
    );

    if (response.statusCode == 200) {
      final jsonData = jsonDecode(response.body);

      final List<Category> loadedProducts =
          (jsonData['data'] as List)
              .map((json) => Category.fromJson(json))
              .toList();

      return loadedProducts;
    } else {
      throw Exception("Failed to load categories");
    }
  }

  Future<bool> deleteCategory(int id) async {
    final response = await http.delete(
      Uri.parse("${services.baseUrl}/categories/$id"),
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
