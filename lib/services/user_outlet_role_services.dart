import 'dart:convert';
import 'package:pos/models/UserOutletRole.dart';
import 'package:pos/services/services.dart';
import 'package:http/http.dart' as http;

class UserOutletRoleService {
  final MainServices services = MainServices();

  Future<List<UserOutletRole>> getUserOutletRole() async {
    try {
      final baseUrl = services.baseUrl;
      final headers = await services.getAuthHeaders();
      headers["TIPE"] = "BY-USER";

      final response = await http.get(
        Uri.parse('$baseUrl/user-outlet-role'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final responseData =
            (data['data'] as List)
                .map((item) => UserOutletRole.fromJson(item))
                .toList();

        return responseData;
      } else {
        throw Exception('Error status code');
      }
    } catch (e) {
      print(e);
      return [];
    }
  }

  Future<List<UserOutletRole>> getUserOutletRoleByUser(int userId) async {
    try {
      final baseUrl = services.baseUrl;
      final headers = await services.getAuthHeaders();
      headers["TIPE"] = "BY-USER";

      final response = await http.get(
        Uri.parse('$baseUrl/user-outlet-role/$userId'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final responseData =
            (data['data'] as List)
                .map((item) => UserOutletRole.fromJson(item))
                .toList();

        return responseData;
      } else {
        throw Exception('Error status code');
      }
    } catch (e) {
      print(e);
      return [];
    }
  }

  Future<List<UserOutletRole>> getUserOutletRoleByOutlet(int outletId) async {
    try {
      final baseUrl = services.baseUrl;
      final headers = await services.getAuthHeaders();
      headers["TIPE"] = "BY-OUTLET";

      final response = await http.get(
        Uri.parse('$baseUrl/user-outlet-role/$outletId'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final responseData =
            (data['data'] as List)
                .map((item) => UserOutletRole.fromJson(item))
                .toList();

        return responseData;
      } else {
        throw Exception('Error status code');
      }
    } catch (e) {
      print(e);
      return [];
    }
  }

  Future<UserOutletRole?> addUserOutletRole(
    int userId,
    int outlet_id,
    int role,
  ) async {
    final headers = await services.getAuthHeaders();

    try {
      final response = await http.post(
        Uri.parse('${services.baseUrl}/user-outlet-role'),
        body: jsonEncode({
          'user_id': userId,
          'outlet_id': outlet_id,
          'role_id': role,
        }),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);

        return UserOutletRole.fromJson(responseData['data']);
      } else {
        print(response.body);
        return null;
      }
    } catch (e) {
      print(e);
      return null;
    }
  }

  Future<UserOutletRole?> updateUserOutletRole(
    UserOutletRole userOutletRole,
    int role,
  ) async {
    final headers = await services.getAuthHeaders();

    try {
      final response = await http.put(
        Uri.parse('${services.baseUrl}/user-outlet-role/${userOutletRole.id}'),
        body: jsonEncode({
          'user_id': userOutletRole.user.id,
          'outlet_id': userOutletRole.outlet.id,
          'role_id': role,
        }),
        headers: headers,
      );

      print(response.body);
      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);

        return UserOutletRole.fromJson(responseData['data']);
      } else {
        print(response.body);
        return null;
      }
    } catch (e) {
      print(e);
      return null;
    }
  }
}
