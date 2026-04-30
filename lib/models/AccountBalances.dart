class AccountBalances {
  final int id;
  final String accountName;
  final AccountType accountType;
  final double currentBalance;
  final Currency currency;
  final String? notes;

  AccountBalances({
    required this.id,
    required this.accountName,
    required this.accountType,
    required this.currentBalance,
    required this.currency,
    this.notes,
  });

  factory AccountBalances.fromJson(Map<String, dynamic> json) {
    return AccountBalances(
      id: json['id'] as int,
      accountName: json['account_name'] as String,
      accountType: AccountType.fromString(json['account_type'] as String),
      currentBalance: (json['current_balance'] as num).toDouble(),
      currency: Currency.fromString(json['currency'] as String),
      notes: json['notes'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'account_name': accountName,
      'account_type': accountType.value,
      'current_balance': currentBalance,
      'currency': currency.value,
      'notes': notes,
    };
  }
}

enum AccountType {
  cash('cash'),
  transferBank('bank_transfer'),
  eWallet('e-wallet'),
  qris('qris');

  final String value;
  const AccountType(this.value);

  static AccountType fromString(String value) {
    return AccountType.values.firstWhere(
      (type) => type.value == value,
      orElse: () => AccountType.cash,
    );
  }
}

enum Currency {
  idr('IDR'),
  usd('USD');

  final String value;
  const Currency(this.value);

  static Currency fromString(String value) {
    return Currency.values.firstWhere(
      (currency) => currency.value == value,
      orElse: () => Currency.idr,
    );
  }
}

class AccountBalancesWithSum {
  final List<AccountBalances> accounts;
  final double totalBalance;

  AccountBalancesWithSum({required this.accounts, required this.totalBalance});

  factory AccountBalancesWithSum.fromJson(Map<String, dynamic> json) {
    return AccountBalancesWithSum(
      accounts:
          (json['accounts'] as List)
              .map((account) => AccountBalances.fromJson(account))
              .toList(),
      totalBalance: (json['total_balance'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'accounts': accounts.map((account) => account.toJson()).toList(),
      'total_balance': totalBalance,
    };
  }
}
