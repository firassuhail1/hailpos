import 'dart:io';

class Outlet {
  final int id;
  String outletName;
  String? outletCode;
  String locationType;
  String? provinsi;
  String? kota;
  String? kecamatan;
  String? desa;
  String? streetAddress;
  String? email;
  String? noHp;
  String? note1;
  String? note2;
  String? note3;
  bool showQueueOnReceipt;
  bool printKitchenReceipt;
  int kitchenReceiptCopies;
  bool? isActive;
  bool? statusPublic;
  bool? pembulatanHarga;
  bool? deringScan;
  DateTime createdAt;
  String? image;

  // Receivables Settings (NEW)
  bool? enableCustomerCredit;
  bool? enableLateFee;
  double? lateFeePercentage;
  String? lateFeeType; // 'daily' atau 'one_time'
  bool? requireMinimumDp;
  double? minimumDpPercentage;
  double? minimumDpAmount;
  String? minimumDpType; // 'percentage' atau 'fixed_amount'
  int? defaultCreditDays;

  // helper
  File? imageOutlet;

  Outlet({
    required this.id,
    required this.outletName,
    this.outletCode,
    required this.locationType,
    this.provinsi,
    this.kota,
    this.kecamatan,
    this.desa,
    this.noHp,
    this.streetAddress,
    this.email,
    this.note1,
    this.note2,
    this.note3,
    this.showQueueOnReceipt = false,
    this.printKitchenReceipt = false,
    this.kitchenReceiptCopies = 2,
    this.isActive,
    this.statusPublic,
    this.pembulatanHarga,
    this.deringScan,
    this.image,
    this.imageOutlet,
    required this.createdAt,

    // Receivables (NEW)
    this.enableCustomerCredit,
    this.enableLateFee,
    this.lateFeePercentage,
    this.lateFeeType,
    this.requireMinimumDp,
    this.minimumDpPercentage,
    this.minimumDpAmount,
    this.minimumDpType,
    this.defaultCreditDays,
  });

  factory Outlet.fromJson(Map<String, dynamic> json) {
    print('parsing outlets');
    try {
      return Outlet(
        id: json['id'] as int,
        outletName: json['outlet_name'] as String,
        outletCode: json['outlet_code'],

        locationType: json['location_type']?.toString() ?? 'outlet',
        provinsi: json['province'] as String?,
        kota: json['city'] as String?,
        kecamatan: json['district'] as String?,
        desa: json['village'] as String?,
        noHp: json['no_hp'] as String?,
        streetAddress: json['street_address'] as String?,
        email: json['email'] as String?,
        note1: json['note_1_struk'] as String?,
        note2: json['note_2_struk'] as String?,
        note3: json['note_3_struk'] as String?,
        showQueueOnReceipt:
            json['show_queue_on_receipt'] == 1 ||
            json['show_queue_on_receipt'] == true ||
            json['show_queue_on_receipt'] == '1',
        printKitchenReceipt:
            json['print_kitchen_receipt'] == 1 ||
            json['print_kitchen_receipt'] == true ||
            json['print_kitchen_receipt'] == '1',

        kitchenReceiptCopies: json['kitchen_receipt_copies'] ?? 2,

        isActive: (json['status_active'] == 1 || json['status_active'] == true),
        statusPublic:
            (json['status_public'] == 1 || json['status_public'] == true),
        pembulatanHarga:
            (json['pembulatan_harga'] == 1 || json['pembulatan_harga'] == true),
        deringScan: (json['dering_scan'] == 1 || json['dering_scan'] == true),

        image: json['image_outlet'],

        createdAt:
            json['created_at'] != null
                ? DateTime.parse(json['created_at']).toLocal()
                : DateTime.now(),

        // Receivables Settings (NEW)
        enableCustomerCredit:
            (json['enable_customer_credit'] == 1 ||
                json['enable_customer_credit'] == true),
        enableLateFee:
            (json['enable_late_fee'] == 1 || json['enable_late_fee'] == true),
        lateFeePercentage:
            json['late_fee_percentage'] != null
                ? double.tryParse(json['late_fee_percentage'].toString())
                : 0.0,
        lateFeeType: json['late_fee_type'] as String?,
        requireMinimumDp:
            (json['require_minimum_dp'] == 1 ||
                json['require_minimum_dp'] == true),
        minimumDpPercentage:
            json['minimum_dp_percentage'] != null
                ? double.tryParse(json['minimum_dp_percentage'].toString())
                : null,
        minimumDpAmount:
            json['minimum_dp_amount'] != null
                ? double.tryParse(json['minimum_dp_amount'].toString())
                : null,
        minimumDpType: json['minimum_dp_type'] as String?,
        defaultCreditDays:
            json['default_credit_days'] != null
                ? int.tryParse(json['default_credit_days'].toString())
                : 7,
      );
    } catch (e, stackTrace) {
      print('Error parsing Outlet JSON: $e');
      print('Data JSON yang error: $json');
      print('Bagian yang error: $stackTrace');
      throw FormatException('Gagal mengurai data Outlet: ${e.toString()}');
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'outlet_name': outletName,
      'outlet_code': outletCode,
      'location_type': locationType,
      'province': provinsi,
      'city': kota,
      'district': kecamatan,
      'village': desa,
      'no_hp': noHp,
      'street_address': streetAddress,
      'email': email,
      'note_1_struk': note1,
      'note_2_struk': note2,
      'note_3_struk': note3,
      'show_queue_on_receipt': showQueueOnReceipt,
      'print_kitchen_receipt': printKitchenReceipt,
      'kitchen_receipt_copies': kitchenReceiptCopies,
      'status_active': isActive,
      'status_public': statusPublic,
      'pembulatan_harga': pembulatanHarga,
      'dering_scan': deringScan,
      'image_outlet': image,
      'created_at': createdAt.toIso8601String(),

      // Receivables Settings (NEW)
      'enable_customer_credit': enableCustomerCredit,
      'enable_late_fee': enableLateFee,
      'late_fee_percentage': lateFeePercentage,
      'late_fee_type': lateFeeType,
      'require_minimum_dp': requireMinimumDp,
      'minimum_dp_percentage': minimumDpPercentage,
      'minimum_dp_amount': minimumDpAmount,
      'minimum_dp_type': minimumDpType,
      'default_credit_days': defaultCreditDays,
    };
  }
}
