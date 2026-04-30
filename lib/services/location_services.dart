import 'dart:convert';
import 'package:pos/models/LocationData.dart';
import 'package:http/http.dart' as http;
import 'package:pos/services/services.dart';

class LocationService {
  final MainServices services = MainServices();

  Future<List<LocationData>> _fetchLocationData(String endpoint) async {
    final headers = await services.getAuthHeaders();
    try {
      final response = await http.get(
        Uri.parse('${services.baseUrl}$endpoint'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);
        // Asumsi data berada di dalam key 'data' dari respons JSON
        final List<dynamic> dataList = responseData['data'];
        return dataList.map((json) => LocationData.fromJson(json)).toList();
      } else {
        String errorMessage =
            'Failed to load data from $endpoint. Status: ${response.statusCode}';
        if (response.body.isNotEmpty) {
          try {
            final errorJson = jsonDecode(response.body);
            errorMessage += ' - ${errorJson['message'] ?? 'Unknown error'}';
          } catch (e) {
            errorMessage += ' - ${response.body}';
          }
        }
        throw Exception(errorMessage);
      }
    } catch (e) {
      print('Error fetching location data from $endpoint: $e');
      rethrow;
    }
  }

  Future<List<LocationData>> getProvinces() {
    return _fetchLocationData('/provinces');
  }

  Future<List<LocationData>> getCities(int provinceId) {
    return _fetchLocationData('/cities/$provinceId');
  }

  Future<List<LocationData>> getDistricts(int cityId) {
    return _fetchLocationData('/districts/$cityId');
  }

  Future<List<LocationData>> getVillages(int districtId) {
    return _fetchLocationData('/villages/$districtId');
  }
}
