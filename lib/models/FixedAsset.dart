import 'package:pos/models/Outlet.dart';
import 'package:pos/models/User.dart';

class FixedAsset {
  final int id;
  final int? outletId;
  final String assetCode;
  final String assetName;
  final String assetType;
  final String category;
  final String fundingSource;
  final int? paymentAccountId;
  final double purchasePrice;
  final DateTime purchaseDate;
  final double salvageValue;
  final int usefulLifeYears;
  final String depreciationMethod;
  final double accumulatedDepreciation;
  final double bookValue;
  final DateTime? lastDepreciationDate;
  final String status;
  final DateTime? disposalDate;
  final double? disposalValue;
  final String? disposalType;
  final String? disposalNotes;
  final double? gainLossOnDisposal;
  final String? description;
  final String? serialNumber;
  final String? location;
  final String? supplierName;
  final String? purchaseInvoiceNumber;
  final DateTime? warrantyEndDate;
  final int createdBy;
  final int? updatedBy;
  final DateTime createdAt;
  final DateTime updatedAt;

  // Computed properties
  final double monthlyDepreciation;
  final int remainingUsefulLifeMonths;
  final bool isFullyDepreciated;

  // Relations
  final Outlet? outlet;
  final User? creator;
  final User? updater;

  FixedAsset({
    required this.id,
    this.outletId,
    required this.assetCode,
    required this.assetName,
    required this.assetType,
    required this.category,
    required this.fundingSource,
    this.paymentAccountId,
    required this.purchasePrice,
    required this.purchaseDate,
    required this.salvageValue,
    required this.usefulLifeYears,
    required this.depreciationMethod,
    required this.accumulatedDepreciation,
    required this.bookValue,
    this.lastDepreciationDate,
    required this.status,
    this.disposalDate,
    this.disposalValue,
    this.disposalType,
    this.disposalNotes,
    this.gainLossOnDisposal,
    this.description,
    this.serialNumber,
    this.location,
    this.supplierName,
    this.purchaseInvoiceNumber,
    this.warrantyEndDate,
    required this.createdBy,
    this.updatedBy,
    required this.createdAt,
    required this.updatedAt,
    required this.monthlyDepreciation,
    required this.remainingUsefulLifeMonths,
    required this.isFullyDepreciated,
    this.outlet,
    this.creator,
    this.updater,
  });

  factory FixedAsset.fromJson(Map<String, dynamic> json) {
    return FixedAsset(
      id: json['id'],
      outletId: json['outlet_id'],
      assetCode: json['asset_code'],
      assetName: json['asset_name'],
      assetType: json['asset_type'],
      category: json['category'],
      fundingSource: json['funding_source'],
      paymentAccountId: json['payment_account_id'],
      purchasePrice: double.parse(json['purchase_price'].toString()),
      purchaseDate: DateTime.parse(json['purchase_date']).toLocal(),
      salvageValue: double.parse(json['salvage_value'].toString()),
      usefulLifeYears: json['useful_life_years'],
      depreciationMethod: json['depreciation_method'],
      accumulatedDepreciation: double.parse(
        json['accumulated_depreciation'].toString(),
      ),
      bookValue: double.parse(json['book_value'].toString()),
      lastDepreciationDate:
          json['last_depreciation_date'] != null
              ? DateTime.parse(json['last_depreciation_date'])
              : null,
      status: json['status'],
      disposalDate:
          json['disposal_date'] != null
              ? DateTime.parse(json['disposal_date'])
              : null,
      disposalValue:
          json['disposal_value'] != null
              ? double.parse(json['disposal_value'].toString())
              : null,
      disposalType: json['disposal_type'],
      disposalNotes: json['disposal_notes'],
      gainLossOnDisposal:
          json['gain_loss_on_disposal'] != null
              ? double.parse(json['gain_loss_on_disposal'].toString())
              : null,
      description: json['description'],
      serialNumber: json['serial_number'],
      location: json['location'],
      supplierName: json['supplier_name'],
      purchaseInvoiceNumber: json['purchase_invoice_number'],
      warrantyEndDate:
          json['warranty_end_date'] != null
              ? DateTime.parse(json['warranty_end_date'])
              : null,
      createdBy: json['created_by'],
      updatedBy: json['updated_by'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      monthlyDepreciation: double.parse(
        json['monthly_depreciation'].toString(),
      ),
      remainingUsefulLifeMonths: json['remaining_useful_life_months'],
      isFullyDepreciated:
          json['is_fully_depreciated'] == true ||
          json['is_fully_depreciated'] == 1,
      outlet: json['outlet'] != null ? Outlet.fromJson(json['outlet']) : null,
      creator: json['creator'] != null ? User.fromJson(json['creator']) : null,
      updater: json['updater'] != null ? User.fromJson(json['updater']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'outlet_id': outletId,
      'asset_code': assetCode,
      'asset_name': assetName,
      'asset_type': assetType,
      'category': category,
      'purchase_price': purchasePrice,
      'purchase_date': purchaseDate.toIso8601String().split('T')[0],
      'salvage_value': salvageValue,
      'useful_life_years': usefulLifeYears,
      'depreciation_method': depreciationMethod,
      'description': description,
      'serial_number': serialNumber,
      'location': location,
      'supplier_name': supplierName,
      'purchase_invoice_number': purchaseInvoiceNumber,
      'warranty_end_date': warrantyEndDate?.toIso8601String().split('T')[0],
    };
  }
}

// class Outlet {
//   final int id;
//   final String outletName;
//   final String outletCode;

//   Outlet({
//     required this.id,
//     required this.outletName,
//     required this.outletCode,
//   });

//   factory Outlet.fromJson(Map<String, dynamic> json) {
//     return Outlet(
//       id: json['id'],
//       outletName: json['outlet_name'],
//       outletCode: json['outlet_code'],
//     );
//   }
// }

// class User {
//   final int id;
//   final String name;
//   final String? email;

//   User({required this.id, required this.name, this.email});

//   factory User.fromJson(Map<String, dynamic> json) {
//     return User(id: json['id'], name: json['name'], email: json['email']);
//   }
// }
