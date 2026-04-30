import 'dart:convert';
import 'package:drift/drift.dart';
import 'package:http/http.dart' as http;
import 'package:pos/database/local_database.dart';
import 'package:pos/services/services.dart';

class TaxSettingsService {
  final MainServices services = MainServices();
  final db = localDb;

  Future<List<dynamic>> getAllTaxSettings() async {
    final response = await http.get(
      Uri.parse('${services.baseUrl}/tax-settings'),
      headers: await services.getAuthHeaders(),
    );
    if (response.statusCode == 200) {
      return json.decode(response.body)['data'];
    }
    return [];
  }

  Future<Map<String, dynamic>?> getDefaultTaxSettings(int outletId) async {
    try {
      // 1. Coba ambil dari API terlebih dahulu (untuk dapat data terbaru)
      final response = await http
          .get(
            Uri.parse('${services.baseUrl}/tax-settings/$outletId'),
            headers: await services.getAuthHeaders(),
          )
          .timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        final data = json.decode(response.body)['data'];

        // Sinkronkan ke Drift agar data lokal terupdate
        await _saveTaxToLocal(data);

        // VALIDASI: Jika is_active false, jangan kembalikan data (return null)
        if (data['is_active'] == 0 ||
            data['is_active'] == false ||
            data['is_active'] == '0') {
          return null;
        }

        return data;
      }
    } catch (e) {
      print("Offline mode: Mengambil tax dari database lokal...");
    }

    // 2. Jika API gagal/offline, ambil dari Drift
    return await _getTaxFromLocal(outletId);
  }

  // Fungsi pembantu untuk simpan ke Drift
  Future<void> _saveTaxToLocal(Map<String, dynamic> data) async {
    try {
      await db
          .into(db.outletTaxSettingsLocal)
          .insertOnConflictUpdate(
            OutletTaxSettingsLocalCompanion(
              // 1. SERTAKAN ID agar insertOnConflictUpdate tahu mana yang harus di-update
              id: Value(int.tryParse(data['id'].toString()) ?? 0),

              outletId: Value(int.tryParse(data['outlet_id'].toString()) ?? 0),
              taxName: Value(data['tax_name']?.toString() ?? 'PPN'),

              // 2. Gunakan parsing yang lebih aman untuk double
              taxPercentage: Value(
                double.tryParse(data['tax_percentage'].toString()) ?? 0.0,
              ),

              taxType: Value(data['tax_type']?.toString() ?? 'exclusive'),

              serviceChargePercentage: Value(
                double.tryParse(data['service_charge_percentage'].toString()) ??
                    0.0,
              ),

              // 3. Konversi integer/bool dari backend ke bool Drift secara eksplisit
              isActive: Value(
                data['is_active'] == 1 ||
                    data['is_active'] == true ||
                    data['is_active'] == '1',
              ),

              // Tambahkan timestamp jika perlu
              updatedAt: Value(DateTime.now()),
            ),
          );
      print("✅ Berhasil menyimpan data tax ke local.");
    } catch (e) {
      print("❌ Error internal Drift saat saveTax: $e");
      // Re-throw agar catch di getTaxSettings bisa menangkap dan lanjut ke mode offline
      rethrow;
    }
  }

  // Fungsi pembantu untuk baca dari Drift
  Future<Map<String, dynamic>?> _getTaxFromLocal(int outletId) async {
    final localData =
        await (db.select(db.outletTaxSettingsLocal)
          ..where((t) => t.outletId.equals(outletId))).getSingleOrNull();

    if (localData != null) {
      return {
        'tax_name': localData.taxName,
        'tax_percentage': localData.taxPercentage.toString(),
        'tax_type': localData.taxType,
        'service_charge_percentage':
            localData.serviceChargePercentage.toString(),
      };
    }
    return null;
  }

  Future<bool> updateTaxSettings(Map<String, dynamic> data) async {
    try {
      final response = await http.post(
        Uri.parse('${services.baseUrl}/tax-settings'),
        headers: await services.getAuthHeaders(),
        body: json.encode(data),
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body)['data'];

        // SINKRONISASI KE LOKAL
        // Gunakan data dari response API karena server mungkin memberikan
        // ID baru (jika insert) atau timestamp terbaru.
        await _saveTaxToLocal(responseData);

        return true;
      }
      return false;
    } catch (e) {
      print("Error updateTaxSettings: $e");
      return false;
    }
  }

  Future<bool> deleteTaxSetting(int id) async {
    try {
      final response = await http.delete(
        Uri.parse('${services.baseUrl}/tax-settings/$id'),
        headers: await services.getAuthHeaders(),
      );

      if (response.statusCode == 200) {
        // Jika sukses di server, hapus juga di Drift
        await _deleteTaxFromLocal(id);
        return true;
      }
      return false;
    } catch (e) {
      print("Error deleting tax: $e");
      return false;
    }
  }

  // Fungsi pembantu baru untuk menghapus record di Drift
  Future<void> _deleteTaxFromLocal(int id) async {
    try {
      // Pastikan ID benar-benar integer
      final intId = int.tryParse(id.toString()) ?? 0;

      final deletedRows =
          await (db.delete(db.outletTaxSettingsLocal)
            ..where((t) => t.id.equals(intId))).go();

      if (deletedRows > 0) {
        print("✅ Berhasil menghapus $deletedRows data tax dari local.");
      } else {
        print("⚠️ Query jalan, tapi tidak ada data dengan ID $intId di local.");
      }
    } catch (e) {
      print("❌ Gagal: $e");
    }
  }
}
