import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:pos/models/OutletActivity.dart';
import 'package:pos/services/services.dart';
// Import model Anda
// import 'package:your_app/models/outlet_activity.dart';

class OutletActivityService {
  final MainServices services = MainServices();

  /// Get recent activities (10 terakhir untuk dashboard)
  Future<ActivityResponse> getRecentActivities() async {
    final outlet = await services.getOutlet();

    try {
      final response = await http.get(
        Uri.parse(
          '${services.baseUrl}/outlet-activities/recent?outlet_id=${outlet?.id}',
        ),
        headers: await services.getAuthHeaders(),
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        return ActivityResponse.fromJson(jsonData);
      } else {
        throw Exception('Failed to load recent activities');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  /// Get all activities dengan filter
  Future<ActivityResponse> getAllActivities({
    String? filter, // today, this_week, this_month, custom
    String? startDate,
    String? endDate,
    String? activityType,
    int page = 1,
    int perPage = 20,
  }) async {
    try {
      final outlet = await services.getOutlet();

      // Build query parameters
      Map<String, String> queryParams = {
        'outlet_id': outlet!.id.toString(),
        'page': page.toString(),
        'per_page': perPage.toString(),
      };

      if (filter != null) queryParams['filter'] = filter;
      if (startDate != null) queryParams['start_date'] = startDate;
      if (endDate != null) queryParams['end_date'] = endDate;
      if (activityType != null) queryParams['activity_type'] = activityType;

      final uri = Uri.parse(
        '${services.baseUrl}/outlet-activities',
      ).replace(queryParameters: queryParams);

      final response = await http.get(
        uri,
        headers: await services.getAuthHeaders(),
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        return ActivityResponse.fromJson(jsonData);
      } else {
        throw Exception('Failed to load activities');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  /// Get activity detail
  Future<OutletActivity> getActivityDetail(int activityId) async {
    try {
      final response = await http.get(
        Uri.parse('${services.baseUrl}/outlet-activities/$activityId'),
        headers: await services.getAuthHeaders(),
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        if (jsonData['success']) {
          return OutletActivity.fromJson(jsonData['data']);
        } else {
          throw Exception(jsonData['message']);
        }
      } else {
        throw Exception('Failed to load activity detail');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  /// Get activity statistics
  Future<Map<String, dynamic>> getActivityStats({
    String filter = 'today', // today, this_week, this_month
  }) async {
    try {
      final outlet = await services.getOutlet();

      final response = await http.get(
        Uri.parse(
          '${services.baseUrl}/outlet-activities/stats?outlet_id=${outlet?.id}&filter=$filter',
        ),
        headers: await services.getAuthHeaders(),
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        if (jsonData['success']) {
          return jsonData['data'];
        } else {
          throw Exception(jsonData['message']);
        }
      } else {
        throw Exception('Failed to load statistics');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }
}
