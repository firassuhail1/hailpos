import 'package:flutter/material.dart';
import 'package:pos/models/TransactionSetting.dart';
import 'package:pos/services/transaction_setting_services.dart';
import 'package:pos/widgets/pengaturan/pengaturan_transaksi/pengaturan_transaksi.dart';

class AllOutletsSettingsPage extends StatefulWidget {
  const AllOutletsSettingsPage({Key? key}) : super(key: key);

  @override
  State<AllOutletsSettingsPage> createState() => _AllOutletsSettingsPageState();
}

class _AllOutletsSettingsPageState extends State<AllOutletsSettingsPage> {
  final TransactionSettingService _service = TransactionSettingService();
  bool _isLoading = true;
  List<TransactionSetting> _allSettings = [];

  @override
  void initState() {
    super.initState();
    _loadAllSettings();
  }

  Future<void> _loadAllSettings() async {
    setState(() => _isLoading = true);
    try {
      final settings = await _service.getAllSettings();
      setState(() {
        _allSettings = settings;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memuat data, periksa koneksi anda.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengaturan Transaksi Semua Outlet'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadAllSettings,
          ),
        ],
      ),
      body:
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _allSettings.isEmpty
              ? const Center(child: Text('Tidak ada data'))
              : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _allSettings.length,
                itemBuilder: (context, index) {
                  final setting = _allSettings[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      leading: const CircleAvatar(child: Icon(Icons.store)),
                      title: Text(
                        setting.outlet?.outletName ??
                            'Outlet #${setting.outletId}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 4),
                          Text('Refund: ${setting.refundDays} hari'),
                          Text(
                            'Min Order: Rp ${setting.minOrderAmount.toStringAsFixed(0)}',
                          ),
                        ],
                      ),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder:
                                (context) => TransactionSettingsPage(
                                  outletId: setting.outletId,
                                  outletName: setting.outlet?.outletName,
                                ),
                          ),
                        ).then((_) => _loadAllSettings());
                      },
                    ),
                  );
                },
              ),
    );
  }
}
