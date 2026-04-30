import 'dart:convert';
import 'dart:io';
import 'package:drift/drift.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:pos/database/local_database.dart' hide PaymentMethod;
import 'package:pos/models/PaymentMethod.dart';
import 'package:pos/services/services.dart';

class PaymentMethodService {
  final MainServices services = MainServices();
  final db = localDb;

  /// Get all payment methods
  Future<List<PaymentMethod>> getAllPaymentMethods() async {
    final url = Uri.parse("${services.baseUrl}/payment-methods");

    try {
      final res = await http.get(url, headers: await services.getAuthHeaders());

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        print(data);
        return (data['payment_methods'] as List)
            .map((json) => PaymentMethod.fromJson(json))
            .toList();
      } else if (res.statusCode == 404) {
        // Jika belum ada payment methods, return empty list
        return [];
      } else {
        throw Exception("Failed to load payment methods: ${res.statusCode}");
      }
    } catch (e) {
      throw Exception("Error loading payment methods: $e");
    }
  }

  /// Get active payment methods only (untuk dipakai di POS)
  // Future<List<PaymentMethod>> getActivePaymentMethods() async {
  //   final url = Uri.parse("${services.baseUrl}/payment-methods/active");

  //   try {
  //     // 1. Coba ambil dari Server (Online)
  //     final res = await http
  //         .get(url, headers: await services.getAuthHeaders())
  //         .timeout(const Duration(seconds: 5));

  //     if (res.statusCode == 200) {
  //       final data = jsonDecode(res.body);
  //       final List rawMethods = data['payment_methods'] ?? [];

  //       print("Data dari server diterima, sinkronisasi ke disk...");

  //       // PERBAIKAN: Gunakan batch agar atomik dan pasti tersimpan
  //       await db.batch((batch) {
  //         for (var item in rawMethods) {
  //           batch.insertAllOnConflictUpdate(db.paymentMethods, [
  //             PaymentMethodsCompanion.insert(
  //               id: Value(
  //                 item['id'] is int
  //                     ? item['id']
  //                     : int.parse(item['id'].toString()),
  //               ),
  //               type: item['type'] ?? 'cash',
  //               name: item['name'] ?? '',
  //               qr_image: Value(item['qr_image']),
  //               bank_name: Value(item['bank_name']),
  //               account_number: Value(item['account_number']),
  //               account_name: Value(item['account_name']),
  //               is_active: Value(
  //                 item['is_active'] == 1 || item['is_active'] == true,
  //               ),
  //               sort_order: Value(item['sort_order'] ?? 0),
  //               created_at: Value(
  //                 item['created_at'] != null
  //                     ? DateTime.parse(item['created_at'])
  //                     : null,
  //               ),
  //               updated_at: Value(
  //                 item['updated_at'] != null
  //                     ? DateTime.parse(item['updated_at'])
  //                     : null,
  //               ),
  //             ),
  //           ]);
  //         }
  //       });

  //       print("Sinkronisasi lokal selesai dan ter-commit.");
  //       return rawMethods.map((json) => PaymentMethod.fromJson(json)).toList();
  //     }
  //     throw Exception("Gagal memuat data dari server");
  //   } catch (e) {
  //     print("Mode Offline Terdeteksi. Error detail: $e");

  //     try {
  //       // Gunakan syntax yang paling stabil
  //       final query = db.select(db.paymentMethods);
  //       query.orderBy([
  //         (t) => OrderingTerm(expression: t.sort_order, mode: OrderingMode.asc),
  //       ]);

  //       final localData = await query.get();

  //       if (localData.isEmpty) {
  //         return [
  //           PaymentMethod(id: 1, name: 'Cash', type: 'cash', isActive: true),
  //         ];
  //       }

  //       return localData
  //           .map(
  //             (row) => PaymentMethod(
  //               id: row.id,
  //               type: row.type,
  //               name: row.name,
  //               qrImage: row.qr_image,
  //               bankName: row.bank_name,
  //               accountNumber: row.account_number,
  //               accountName: row.account_name,
  //               isActive: row.is_active,
  //               sortOrder: row.sort_order,
  //             ),
  //           )
  //           .toList();
  //     } catch (dbError) {
  //       print("Error fatal saat membaca database lokal: $dbError");
  //       // Jika DB lokal pun error, kembalikan minimal Cash agar kasir tidak blank
  //       return [
  //         PaymentMethod(id: 1, name: 'Cashj', type: 'cash', isActive: true),
  //       ];
  //     }
  //   }
  // }

  // Di service, tambah parameter onRefresh
  Future<List<PaymentMethod>> getActivePaymentMethods({
    Function(List<PaymentMethod>)? onRefresh,
  }) async {
    List<PaymentMethod> localMethods = await _fetchFromLocal();

    // Jika lokal kosong (fresh install), TUNGGU sync server dulu
    if (localMethods.isEmpty) {
      await _syncPaymentMethodsWithServer();
      localMethods = await _fetchFromLocal();
    }

    // Jalankan sync background, tapi panggil onRefresh setelah selesai
    _syncPaymentMethodsWithServer()
        .then((_) async {
          final freshMethods = await _fetchFromLocal();
          onRefresh?.call(freshMethods);
        })
        // ignore: invalid_return_type_for_catch_error
        .catchError((e) => print("Sync background failed: $e"));

    if (localMethods.isEmpty) {
      return [PaymentMethod(id: 1, name: 'Cash', type: 'cash', isActive: true)];
    }

    return localMethods;
  }

  // Fungsi pembantu untuk ambil data lokal
  Future<List<PaymentMethod>> _fetchFromLocal() async {
    try {
      final query = db.select(db.paymentMethods);
      query.orderBy([
        (t) => OrderingTerm(expression: t.sort_order, mode: OrderingMode.asc),
      ]);
      final localData = await query.get();

      return localData
          .map(
            (row) => PaymentMethod(
              id: row.id,
              type: row.type,
              name: row.name,
              qrImage: row.qr_image,
              bankName: row.bank_name,
              accountNumber: row.account_number,
              accountName: row.account_name,
              isActive: row.is_active,
              sortOrder: row.sort_order,
            ),
          )
          .toList();
    } catch (e) {
      return [];
    }
  }

  // Fungsi background sync
  Future<void> _syncPaymentMethodsWithServer() async {
    final url = Uri.parse("${services.baseUrl}/payment-methods/active");
    final res = await http
        .get(url, headers: await services.getAuthHeaders())
        .timeout(const Duration(seconds: 10));

    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      final List rawMethods = data['payment_methods'] ?? [];

      await db.batch((batch) {
        for (var item in rawMethods) {
          batch.insertAllOnConflictUpdate(db.paymentMethods, [
            PaymentMethodsCompanion.insert(
              id: Value(
                item['id'] is int
                    ? item['id']
                    : int.parse(item['id'].toString()),
              ),
              type: item['type'] ?? 'cash',
              name: item['name'] ?? '',
              qr_image: Value(item['qr_image']),
              bank_name: Value(item['bank_name']),
              account_number: Value(item['account_number']),
              account_name: Value(item['account_name']),
              is_active: Value(
                item['is_active'] == 1 || item['is_active'] == true,
              ),
              sort_order: Value(item['sort_order'] ?? 0),
            ),
          ]);
        }
      });
      print("Disk Local Updated from Server Background.");
    }
  }

  /// Create new payment method
  Future<PaymentMethod> createPaymentMethod(
    PaymentMethod method,
    File? qrImageFile,
  ) async {
    final url = Uri.parse("${services.baseUrl}/payment-methods");

    try {
      var request = http.MultipartRequest("POST", url);
      request.headers.addAll(await services.getAuthHeaders());

      // Add fields
      final jsonData = method.toJson();
      jsonData.forEach((key, value) {
        if (value != null) {
          request.fields[key] = value.toString();
        }
      });

      // Add QR image if exists (untuk QRIS static)
      if (qrImageFile != null && qrImageFile.existsSync()) {
        String extension = qrImageFile.path.split('.').last.toLowerCase();
        MediaType mediaType;

        switch (extension) {
          case 'png':
            mediaType = MediaType('image', 'png');
            break;
          case 'jpg':
          case 'jpeg':
            mediaType = MediaType('image', 'jpeg');
            break;
          default:
            mediaType = MediaType('image', 'jpeg');
        }

        request.files.add(
          await http.MultipartFile.fromPath(
            'qr_image',
            qrImageFile.path,
            contentType: mediaType,
          ),
        );
      }

      final streamed = await request.send();
      final response = await http.Response.fromStream(streamed);

      if (response.statusCode == 201) {
        final json = jsonDecode(response.body);
        return PaymentMethod.fromJson(json['payment_method']);
      } else if (response.statusCode == 422) {
        final json = jsonDecode(response.body);
        throw Exception(json['message'] ?? 'Validation error');
      } else {
        throw Exception(
          "Failed to create payment method: ${response.statusCode}",
        );
      }
    } catch (e) {
      throw Exception("Error creating payment method: $e");
    }
  }

  /// Update existing payment method
  Future<PaymentMethod> updatePaymentMethod(
    int id,
    PaymentMethod method,
    dynamic imageData, // Bisa File (mobile) atau String base64 (web)
  ) async {
    final url = Uri.parse("${services.baseUrl}/payment-methods/$id");

    try {
      var request = http.MultipartRequest("POST", url);
      request.headers.addAll(await services.getAuthHeaders());
      request.fields['_method'] = 'PUT'; // Laravel method spoofing

      // Add fields
      final jsonData = method.toJson();
      jsonData.forEach((key, value) {
        if (value != null) {
          request.fields[key] = value.toString();
        }
      });

      // ✅ Handle image data berdasarkan tipe
      if (imageData != null) {
        if (imageData is File) {
          // ✅ MOBILE: Upload as multipart file
          if (imageData.existsSync()) {
            String extension = imageData.path.split('.').last.toLowerCase();
            MediaType mediaType;

            switch (extension) {
              case 'png':
                mediaType = MediaType('image', 'png');
                break;
              case 'jpg':
              case 'jpeg':
                mediaType = MediaType('image', 'jpeg');
                break;
              default:
                mediaType = MediaType('image', 'jpeg');
            }

            request.files.add(
              await http.MultipartFile.fromPath(
                'qr_image',
                imageData.path,
                contentType: mediaType,
              ),
            );
          }
        } else if (imageData is String) {
          // ✅ WEB: Send as base64 string
          request.fields['qr_image_base64'] = imageData;
        }
      }

      final streamed = await request.send();
      final response = await http.Response.fromStream(streamed);

      print(response.body);
      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        return PaymentMethod.fromJson(json['payment_method']);
      } else if (response.statusCode == 422) {
        final json = jsonDecode(response.body);
        throw Exception(json['message'] ?? 'Validation error');
      } else {
        throw Exception(
          "Failed to update payment method: ${response.statusCode}",
        );
      }
    } catch (e) {
      throw Exception("Error updating payment method: $e");
    }
  }

  /// Delete payment method
  Future<bool> deletePaymentMethod(int id) async {
    final url = Uri.parse("${services.baseUrl}/payment-methods/$id");

    try {
      final res = await http.delete(
        url,
        headers: await services.getAuthHeaders(),
      );

      if (res.statusCode == 200) {
        return true;
      } else if (res.statusCode == 404) {
        throw Exception("Payment method not found");
      } else {
        throw Exception("Failed to delete payment method: ${res.statusCode}");
      }
    } catch (e) {
      throw Exception("Error deleting payment method: $e");
    }
  }

  /// Toggle payment method active status
  Future<bool> togglePaymentMethod(int id, bool isActive) async {
    final url = Uri.parse("${services.baseUrl}/payment-methods/$id/toggle");

    try {
      final res = await http.post(
        url,
        headers: {
          ...await services.getAuthHeaders(),
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'is_active': isActive ? 1 : 0}),
      );

      if (res.statusCode == 200) {
        return true;
      } else if (res.statusCode == 422) {
        return false;
      } else {
        throw Exception("Failed to toggle payment method");
      }
    } catch (e) {
      throw Exception("Error toggling payment method: $e");
    }
  }

  /// Validation helpers

  // Validate bank transfer data
  bool validateBankTransfer(PaymentMethod method) {
    if (method.type != 'bank_transfer') return true;

    return method.bankName != null &&
        method.bankName!.trim().isNotEmpty &&
        method.accountNumber != null &&
        method.accountNumber!.trim().isNotEmpty &&
        method.accountName != null &&
        method.accountName!.trim().isNotEmpty;
  }

  // Validate QRIS static (harus ada QR image)
  bool validateQrisStatic(PaymentMethod method, File? qrFile) {
    if (method.type != 'qris_static') return true;

    return qrFile != null ||
        (method.qrImage != null && method.qrImage!.isNotEmpty);
  }

  // Get error message untuk validation
  String getValidationError(PaymentMethod method, File? qrFile) {
    if (method.type == 'bank_transfer') {
      if (method.bankName == null || method.bankName!.trim().isEmpty) {
        return 'Nama bank harus diisi';
      }
      if (method.accountNumber == null ||
          method.accountNumber!.trim().isEmpty) {
        return 'Nomor rekening harus diisi';
      }
      if (method.accountName == null || method.accountName!.trim().isEmpty) {
        return 'Nama pemilik rekening harus diisi';
      }
    }

    if (method.type == 'qris_static') {
      if (qrFile == null &&
          (method.qrImage == null || method.qrImage!.isEmpty)) {
        return 'QR code image harus diupload';
      }
    }

    if (method.name.trim().isEmpty) {
      return 'Nama metode pembayaran harus diisi';
    }

    return '';
  }
}
