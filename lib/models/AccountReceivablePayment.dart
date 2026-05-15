class AccountReceivablePayment {
  final int id;
  final String paymentCode;
  final int accountReceivableId;
  final int outletId;
  final double paymentAmount;
  final String paymentMethod;
  final String? bank;
  final String? ewalletType;
  final DateTime paymentDate;
  final double lateFeeAmount;
  final int daysOverdue;
  final String receiptNumber;
  final String? notes;
  final DateTime createdAt;

  AccountReceivablePayment({
    required this.id,
    required this.paymentCode,
    required this.accountReceivableId,
    required this.outletId,
    required this.paymentAmount,
    required this.paymentMethod,
    this.bank,
    this.ewalletType,
    required this.paymentDate,
    required this.lateFeeAmount,
    required this.daysOverdue,
    required this.receiptNumber,
    this.notes,
    required this.createdAt,
  });

  factory AccountReceivablePayment.fromJson(Map<String, dynamic> json) {
    return AccountReceivablePayment(
      id: json['id'],
      paymentCode: json['payment_code'],
      accountReceivableId: json['account_receivable_id'],
      outletId: json['outlet_id'],
      paymentAmount: double.parse(json['payment_amount'].toString()),
      paymentMethod: json['payment_method'],
      bank: json['bank'],
      ewalletType: json['ewallet_type'],
      paymentDate: DateTime.parse(json['payment_date']).toLocal(),
      lateFeeAmount: double.parse(json['late_fee_amount']?.toString() ?? '0'),
      daysOverdue: json['days_overdue'] ?? 0,
      receiptNumber: json['receipt_number'],
      notes: json['notes'],
      createdAt: DateTime.parse(json['created_at']).toLocal(),
    );
  }

  // Helper: Total dibayar (payment + late fee)
  double get totalPaid => paymentAmount + lateFeeAmount;

  // Helper: Payment method display name
  String getPaymentMethodName() {
    switch (paymentMethod) {
      case 'cash':
        return 'Tunai';
      case 'bank_transfer':
        return 'Transfer Bank${bank != null ? ' ($bank)' : ''}';
      case 'e_wallet':
        return 'E-Wallet${ewalletType != null ? ' ($ewalletType)' : ''}';
      case 'qris':
        return 'QRIS';
      case 'qris_static':
        return 'QRIS';
      case 'qris_dynamic':
        return 'QRIS';
      default:
        return paymentMethod;
    }
  }
}
