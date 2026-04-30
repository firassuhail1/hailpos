import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:pos/controller/attendance_controller.dart';
import 'package:pos/controller/auth_controller.dart';
import 'package:pos/controller/cashier_performances_controller.dart';
import 'package:pos/controller/cashier_session_report_controller.dart';
import 'package:pos/controller/expense_controller.dart';
import 'package:pos/controller/financial_report_controller.dart';
import 'package:pos/controller/fixed_asset_controller.dart';
import 'package:pos/controller/jadwal_controller.dart';
import 'package:pos/controller/leave_request_controller.dart';
import 'package:pos/controller/order_management_controller.dart';
import 'package:pos/controller/outlet_activity_controller.dart';
import 'package:pos/controller/overtime_controller.dart';
import 'package:pos/controller/owner_activity_controller.dart';
import 'package:pos/controller/owner_balance_sheet_controller.dart';
import 'package:pos/controller/owner_cashflow_controller.dart';
import 'package:pos/controller/owner_cashier_session_report_controller.dart';
import 'package:pos/controller/owner_financial_dashboard_controller.dart';
import 'package:pos/controller/owner_profit_loss_controller.dart';
import 'package:pos/controller/owner_sales_report_controller.dart';
import 'package:pos/controller/payment_analytics_controller.dart';
import 'package:pos/controller/payroll_controller.dart';
import 'package:pos/controller/pos_controller.dart';
import 'package:pos/controller/product_performance_controller.dart';
import 'package:pos/controller/promotion_controller.dart';
import 'package:pos/controller/promotion_report_controller.dart';
import 'package:pos/controller/salary_component_controller.dart';
import 'package:pos/controller/sales_report_controller.dart';
import 'package:pos/controller/sales_target_controller.dart';
import 'package:pos/controller/transaction_history_controller.dart';
import 'package:pos/database/local_database.dart';
import 'package:pos/services/sync_services.dart';
import 'package:pos/utils/secure_storage.dart';
import 'package:pos/utils/sync_manager.dart';
import 'package:pos/widgets/wrapper/auth_wrapper.dart';
import 'package:provider/provider.dart';
// import 'package:shared_preferences/shared_preferences.dart';

Future<void> ensureDefaultPrinterSetting() async {
  final existing = await storage.read(key: StorageKeys.printerWidth);

  if (existing == null) {
    await storage.write(key: StorageKeys.printerWidth, value: '58');
  }
}

final SyncManager _syncManager = SyncManager();
final SyncServices _syncService = SyncServices();

final GlobalKey<ScaffoldMessengerState> snackbarKey =
    GlobalKey<ScaffoldMessengerState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  initializeDatabase(); // Inisialisasi

  _syncService.processPendingRequests();
  _syncManager.startMonitoring();

  // 🔑 DEVICE BOOTSTRAP
  await ensureDefaultPrinterSetting();
  await initializeDateFormatting('id_ID', null);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthController()),
        ChangeNotifierProvider(create: (_) => SalesReportController()),
        ChangeNotifierProvider(create: (_) => SalesTargetController()),
        ChangeNotifierProvider(create: (_) => FinancialReportController()),
        ChangeNotifierProvider(create: (_) => PosController()),
        ChangeNotifierProvider(create: (_) => JadwalController()),
        ChangeNotifierProvider(create: (_) => ExpenseController()),
        ChangeNotifierProvider(create: (_) => CashierSessionReportController()),
        ChangeNotifierProvider(create: (_) => AttendanceController()),
        ChangeNotifierProvider(create: (_) => LeaveRequestController()),
        ChangeNotifierProvider(create: (_) => OutletActivityController()),
        ChangeNotifierProvider(create: (_) => OwnerActivityController()),
        ChangeNotifierProvider(
          create: (_) => OwnerCashierSessionReportController(),
        ),
        ChangeNotifierProvider(create: (_) => PromotionController()),
        ChangeNotifierProvider(create: (_) => OwnerSalesReportController()),
        ChangeNotifierProvider(create: (_) => ProductPerformanceController()),
        ChangeNotifierProvider(create: (_) => CashierPerformanceController()),
        ChangeNotifierProvider(create: (_) => PaymentAnalyticsController()),
        ChangeNotifierProvider(create: (_) => TransactionHistoryController()),
        ChangeNotifierProvider(create: (_) => OwnerProfitLossController()),
        ChangeNotifierProvider(create: (_) => OwnerCashFlowController()),
        ChangeNotifierProvider(create: (_) => OwnerBalanceSheetController()),
        ChangeNotifierProvider(create: (_) => FixedAssetController()),
        ChangeNotifierProvider(create: (_) => PromotionReportController()),
        ChangeNotifierProvider(create: (_) => OrderManagementController()),
        ChangeNotifierProvider(
          create: (_) => OwnerFinancialDashboardController(),
        ),
        // Payroll Provider
        ChangeNotifierProvider(create: (_) => PayrollController()),

        // Overtime Provider
        ChangeNotifierProvider(create: (_) => OvertimeController()),

        // Salary Component Provider
        ChangeNotifierProvider(create: (_) => SalaryComponentController()),
      ],
      child: const MainApp(), // harus jadi child dari MultiProvider
    ),
  );
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: AuthWrapper(),
      scaffoldMessengerKey: snackbarKey,
    );
  }
}
