import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:pos/models/PromotionReport.dart';
import 'package:pos/services/services.dart';

class PromotionReportService {
  final MainServices services = MainServices();

  Future<PromotionReport> getPromotionReport({
    String? period,
    String? startDate,
    String? endDate,
    int? outletId,
    int? promotionId,
    int? categoryId,
  }) async {
    try {
      final queryParams = <String, dynamic>{};

      if (period != null) queryParams['period'] = period;
      if (startDate != null) queryParams['start_date'] = startDate;
      if (endDate != null) queryParams['end_date'] = endDate;
      if (outletId != null)
        queryParams['outlet_id'] =
            outletId.toString(); // Pastikan int dikonversi ke string
      if (promotionId != null)
        queryParams['promotion_id'] = promotionId.toString();
      if (categoryId != null)
        queryParams['category_id'] = categoryId.toString();

      // Membangun URI lengkap dengan query parameters
      final uri = Uri.parse(
        '${services.baseUrl}/manager/reports/sales/promotions',
      ).replace(
        queryParameters: queryParams.map(
          (key, value) => MapEntry(key, value.toString()),
        ),
      );

      final response = await http.get(
        uri,
        headers: await services.getAuthHeaders(),
      );

      // Mengubah body (String JSON) menjadi Map Dart
      final responseBody = json.decode(response.body);

      if (response.statusCode == 200 && responseBody['success'] == true) {
        return PromotionReport.fromJson(responseBody['data']);
      } else {
        // Penanganan error dari server
        throw Exception(
          responseBody['message'] ?? 'Failed to load promotion report',
        );
      }
    } catch (e) {
      // Menangkap error lainnya (network, parsing JSON, dll.)
      throw Exception('Unexpected error: $e');
    }
  }
}
