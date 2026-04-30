import 'dart:convert';
import 'package:pos/models/RawMaterial.dart';
import 'package:pos/models/Recipe.dart';
import 'package:pos/services/services.dart';
import 'package:http/http.dart' as http;

class ResepServices {
  static Future<List<Recipe>> getRecipes() async {
    try {
      final baseUrl = MainServices().baseUrl;
      final headers = await MainServices().getAuthHeaders();

      final response = await http.get(
        Uri.parse('$baseUrl/recipes'),
        headers: headers,
      );

      print(response.body);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final responseData =
            (data['data'] as List)
                .map((item) => Recipe.fromJson(item))
                .toList();

        return responseData;
      } else {
        throw Exception('Error status code');
      }
    } catch (e) {
      print(e);
      throw Exception('kesalahan server');
    }
  }

  static Future<List<RawMaterial>> getRawMaterials() async {
    try {
      final baseUrl = MainServices().baseUrl;
      final headers = await MainServices().getAuthHeaders();

      final response = await http.get(
        Uri.parse('$baseUrl/raw-materials'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final responseData =
            (data['data'] as List)
                .map((item) => RawMaterial.fromJson(item))
                .toList();

        return responseData;
      } else {
        throw Exception('Error status code');
      }
    } catch (e) {
      print(e);
      throw Exception('kesalahan server');
    }
  }

  static Future<bool> createRecipe(Recipe recipe) async {
    final headers = await MainServices().getAuthHeaders();

    try {
      final response = await http.post(
        Uri.parse('${MainServices().baseUrl}/recipes'),
        body: jsonEncode(recipe),
        headers: headers,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return true;
      } else {
        print(response.body);
        return false;
      }
    } catch (e) {
      print(e);
      throw Exception('kesalahan server');
    }
  }

  static Future<bool> updateRecipe(int recipeId, Recipe recipe) async {
    final headers = await MainServices().getAuthHeaders();
    print("resep id : $recipeId");
    print("resep : $recipe");
    try {
      final response = await http.put(
        Uri.parse('${MainServices().baseUrl}/recipes/$recipeId'),
        body: jsonEncode(recipe),
        headers: headers,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return true;
      } else {
        print(response.body);
        return false;
      }
    } catch (e) {
      print(e);
      throw Exception('kesalahan server');
    }
  }
}
