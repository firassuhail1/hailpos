import 'package:pos/models/SalesReport.dart';

class ShiftTransactionItem {
  final String productName;
  final String? variantName;
  final double quantity;
  final double price;
  final String? unitOfMeasure;

  ShiftTransactionItem({
    required this.productName,
    this.variantName,
    required this.quantity,
    required this.price,
    this.unitOfMeasure,
  });

  String get displayName {
    if (variantName != null && variantName!.isNotEmpty) {
      return '$productName - $variantName';
    }
    return productName;
  }

  double get totalPrice => price * quantity;

  factory ShiftTransactionItem.fromTransactionDetailItem(
    TransactionDetailItem item,
  ) {
    return ShiftTransactionItem(
      productName: item.productName,
      variantName: item.variantName,
      quantity: item.quantity,
      price: item.sellingPrice,
      unitOfMeasure: item.unitOfMeasure,
    );
  }
}
