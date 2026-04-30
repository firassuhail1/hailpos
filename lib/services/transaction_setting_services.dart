import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:pos/models/TransactionSetting.dart';
import 'package:pos/services/services.dart';

class TransactionSettingService {
  final MainServices services = MainServices();

  // Get settings by outlet ID
  Future<TransactionSetting> getSettingsByOutlet(int outletId) async {
    try {
      final response = await http.get(
        Uri.parse('${services.baseUrl}/transaction-settings/outlet/$outletId'),
        headers: await services.getAuthHeaders(),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return TransactionSetting.fromJson(data['data']);
      } else {
        throw Exception('Failed to load settings: ${response.body}');
      }
    } catch (e) {
      throw Exception('Error getting settings: $e');
    }
  }

  // Get all settings (all outlets)
  Future<List<TransactionSetting>> getAllSettings() async {
    try {
      final response = await http.get(
        Uri.parse('${services.baseUrl}/transaction-settings'),
        headers: await services.getAuthHeaders(),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        List<TransactionSetting> settings =
            (data['data'] as List)
                .map((item) => TransactionSetting.fromJson(item))
                .toList();
        return settings;
      } else {
        throw Exception('Failed to load settings');
      }
    } catch (e) {
      throw Exception('Error getting all settings: $e');
    }
  }

  // Update settings for specific outlet
  Future<TransactionSetting> updateSettings(
    int outletId,
    TransactionSetting settings,
  ) async {
    try {
      final response = await http.put(
        Uri.parse('${services.baseUrl}/transaction-settings/outlet/$outletId'),
        headers: await services.getAuthHeaders(),
        body: json.encode(settings.toJson()),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return TransactionSetting.fromJson(data['data']);
      } else {
        final error = json.decode(response.body);
        throw Exception(error['message'] ?? 'Failed to update settings');
      }
    } catch (e) {
      throw Exception('Error updating settings: $e');
    }
  }

  // Reset to default for specific outlet
  Future<TransactionSetting> resetSettings(int outletId) async {
    try {
      final response = await http.post(
        Uri.parse(
          '${services.baseUrl}/transaction-settings/outlet/$outletId/reset',
        ),
        headers: await services.getAuthHeaders(),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return TransactionSetting.fromJson(data['data']);
      } else {
        throw Exception('Failed to reset settings');
      }
    } catch (e) {
      throw Exception('Error resetting settings: $e');
    }
  }

  // Create settings for new outlet
  Future<TransactionSetting> createSettings(int outletId) async {
    try {
      final response = await http.post(
        Uri.parse('${services.baseUrl}/transaction-settings'),
        headers: await services.getAuthHeaders(),
        body: json.encode({'outlet_id': outletId}),
      );

      if (response.statusCode == 201) {
        final data = json.decode(response.body);
        return TransactionSetting.fromJson(data['data']);
      } else {
        throw Exception('Failed to create settings');
      }
    } catch (e) {
      throw Exception('Error creating settings: $e');
    }
  }
}
