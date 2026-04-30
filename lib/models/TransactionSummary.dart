class TransactionSummary {
  final int totalTransactions;
  final int completedCount;
  final int cancelledCount;
  final int pendingCount;
  final double totalSales;
  final double totalProfit;
  final double avgTransaction;
  final double cancellationRate;

  TransactionSummary({
    required this.totalTransactions,
    required this.completedCount,
    required this.cancelledCount,
    required this.pendingCount,
    required this.totalSales,
    required this.totalProfit,
    required this.avgTransaction,
    required this.cancellationRate,
  });

  factory TransactionSummary.fromJson(Map<String, dynamic> json) {
    return TransactionSummary(
      totalTransactions: json['total_transactions'] ?? 0,
      completedCount: json['completed_count'] ?? 0,
      cancelledCount: json['cancelled_count'] ?? 0,
      pendingCount: json['pending_count'] ?? 0,
      totalSales: (json['total_sales'] ?? 0).toDouble(),
      totalProfit: (json['total_profit'] ?? 0).toDouble(),
      avgTransaction: (json['avg_transaction'] ?? 0).toDouble(),
      cancellationRate: (json['cancellation_rate'] ?? 0).toDouble(),
    );
  }
}
