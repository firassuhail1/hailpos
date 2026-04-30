import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:pos/models/Toko.dart';

class InventoryMethodSelection extends StatefulWidget {
  const InventoryMethodSelection({Key? key}) : super(key: key);

  @override
  State<InventoryMethodSelection> createState() =>
      _InventoryMethodSelectionState();
}

class _InventoryMethodSelectionState extends State<InventoryMethodSelection> {
  FlutterSecureStorage storage = FlutterSecureStorage();

  String? selectedMethod;
  bool showDetailedInfo = false;

  Toko? tenant;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    getTenant();
  }

  void getTenant() async {
    String? _toko = await storage.read(key: '_tenant');

    if (_toko == null || !mounted) return;

    final toko = Toko.fromJson(jsonDecode(_toko));

    if (!mounted) return;

    setState(() {
      tenant = toko;
    });

    print("ini adalah inventory method : $tenant");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.cyan[600],
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Pengaturan Metode Inventory',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Warning Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.amber.shade50,
                border: Border.all(color: Colors.amber.shade300),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.warning_amber_rounded,
                    color: Colors.amber.shade700,
                    size: 28,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'PENTING!',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.amber.shade800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Sebelum anda masuk ke pengelolaan toko, anda harus menentukan rencana kedepan dengan memilih metode perhitungan dahulu.\nPilihan metode ini akan mempengaruhi seluruh perhitungan bisnis Anda kedepannya',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.amber.shade700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Main Title
            Text(
              'Pilih Metode Perhitungan Inventory',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade800,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              'Karena bisnis Anda memproduksi produk sendiri, Anda perlu memilih metode perhitungan HPP serta penyimpanan dan penggunaan stok yang tepat untuk akurasi finansial dan pelaporan.',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey.shade600,
                height: 1.5,
              ),
            ),

            const SizedBox(height: 24),

            // Method Cards
            _buildMethodCard(
              'FIFO',
              'First In, First Out',
              'Barang yang masuk pertama, keluar pertama',
              'Cocok untuk produk yang mudah expired atau fashion dengan trend musiman',
              Icons.trending_up,
              Colors.green,
            ),

            const SizedBox(height: 16),

            _buildMethodCard(
              'LIFO',
              'Last In, First Out',
              'Barang yang masuk terakhir, keluar pertama',
              'Berguna saat harga bahan baku cenderung naik, dapat mengurangi pajak',
              Icons.trending_down,
              Colors.orange,
            ),

            const SizedBox(height: 16),

            _buildMethodCard(
              'WEIGHTED AVERAGE',
              'Rata-rata Tertimbang',
              'Menggunakan rata-rata harga dari semua inventory',
              'Memberikan stabilitas harga dan mudah dipahami',
              Icons.balance,
              Colors.blue,
            ),

            const SizedBox(height: 24),

            // Detailed Info Toggle
            GestureDetector(
              onTap: () {
                setState(() {
                  showDetailedInfo = !showDetailedInfo;
                });
              },
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.cyan.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.cyan.shade200),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.cyan.shade700),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        showDetailedInfo
                            ? 'Sembunyikan penjelasan detail'
                            : 'Tampilkan penjelasan detail dan dampak bisnis',
                        style: TextStyle(
                          color: Colors.cyan.shade700,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    Icon(
                      showDetailedInfo ? Icons.expand_less : Icons.expand_more,
                      color: Colors.cyan.shade700,
                    ),
                  ],
                ),
              ),
            ),

            // Detailed Information
            if (showDetailedInfo) ...[
              const SizedBox(height: 16),
              _buildDetailedInfo(),
            ],

            const SizedBox(height: 32),

            // Confirmation Section
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.check_circle_outline,
                        color: Colors.cyan.shade600,
                        size: 24,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Konfirmasi Pilihan Anda',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey.shade800,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  Text(
                    'Pilih metode yang paling sesuai dengan karakteristik bisnis Anda:',
                    style: TextStyle(fontSize: 16, color: Colors.grey.shade700),
                  ),

                  const SizedBox(height: 16),

                  // Radio buttons
                  _buildRadioOption('FIFO', 'FIFO - First In, First Out'),
                  _buildRadioOption('LIFO', 'LIFO - Last In, First Out'),
                  _buildRadioOption(
                    'WEIGHTED_AVERAGE',
                    'Weighted Average - Rata-rata Tertimbang',
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Final Warning
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                border: Border.all(color: Colors.red.shade200),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.error_outline,
                        color: Colors.red.shade600,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Peringatan Penting',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.red.shade700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '• Akan mempengaruhi semua perhitungan HPP dan keuntungan\n• Pastikan Anda memahami konsekuensi dari pilihan ini',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.red.shade600,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // Continue Button
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: selectedMethod != null ? _onContinuePressed : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.cyan.shade600,
                  disabledBackgroundColor: Colors.grey.shade300,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: selectedMethod != null ? 2 : 0,
                ),
                child: Text(
                  selectedMethod != null
                      ? 'Konfirmasi dan Lanjutkan'
                      : 'Pilih Metode Terlebih Dahulu',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color:
                        selectedMethod != null
                            ? Colors.white
                            : Colors.grey.shade500,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Help Text
            Center(
              child: TextButton(
                onPressed: _showAnalogiDialog,
                child: Text(
                  'Butuh analogi penjelasan? Klik di sini',
                  style: TextStyle(
                    color: Colors.cyan.shade600,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
            Center(
              child: TextButton(
                onPressed: _showHelpDialog,
                child: Text(
                  'Butuh bantuan memilih? Klik di sini',
                  style: TextStyle(
                    color: Colors.cyan.shade600,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMethodCard(
    String title,
    String subtitle,
    String description,
    String usage,
    IconData icon,
    Color color,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3)),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            description,
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey.shade800,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            usage,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade600,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailedInfo() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.cyan.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.cyan.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Dampak Bisnis dari Setiap Metode:',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.cyan.shade800,
            ),
          ),
          const SizedBox(height: 16),
          _buildImpactItem(
            'FIFO',
            'Keuntungan lebih tinggi saat inflasi, cocok untuk produk perishable',
            Colors.green,
          ),
          _buildImpactItem(
            'LIFO',
            'Pajak lebih rendah saat inflasi, tapi keuntungan terlihat lebih kecil',
            Colors.orange,
          ),
          _buildImpactItem(
            'Weighted Average',
            'Stabilitas harga, mudah dipahami, mengurangi fluktuasi (perubahan lonjakan harga)',
            Colors.blue,
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.cyan.shade100,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              'Konsultasikan dengan akuntan Anda jika masih ragu, karena pilihan ini akan mempengaruhi laporan keuangan dan perpajakan bisnis Anda.',
              style: TextStyle(
                fontSize: 14,
                color: Colors.cyan.shade800,
                fontStyle: FontStyle.italic,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImpactItem(String method, String impact, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 6,
            height: 6,
            margin: const EdgeInsets.only(top: 6, right: 12),
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade700,
                  height: 1.4,
                ),
                children: [
                  TextSpan(
                    text: '$method: ',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  TextSpan(text: impact),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRadioOption(String value, String title) {
    return RadioListTile<String>(
      value: value,
      groupValue: selectedMethod,
      onChanged: (String? newValue) {
        setState(() {
          selectedMethod = newValue;
        });
      },
      title: Text(
        title,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: Colors.grey.shade800,
        ),
      ),
      activeColor: Colors.cyan.shade600,
      contentPadding: EdgeInsets.zero,
    );
  }

  void _onContinuePressed() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Row(children: [const Text('Konfirmasi Final')]),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Anda akan menggunakan metode:',
                style: TextStyle(fontSize: 16, color: Colors.grey.shade700),
              ),
              const SizedBox(height: 8),
              Text(
                _getMethodName(selectedMethod!),
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.cyan.shade700,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Metode ini akan mempengaruhi seluruh perhitungan laporan keuangan dan inventory anda. Apakah Anda yakin?',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.red.shade600,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'Batal',
                style: TextStyle(color: Colors.grey.shade600),
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                // // TODO: Implement navigation to next page
                // try {
                //   final result = await TenantServices().editInventoryMethod(
                //     tenant!.id,
                //     selectedMethod ?? "weighted_average",
                //     "inventory_method",
                //   );

                //   if (!mounted) return;
                //   setState(() {
                //     tenant = result;
                //   });

                //   await storage.write(
                //       key: '_tenant', value: jsonEncode(tenant?.toJson()));

                //   await flushbarMessage(
                //     context,
                //     "Metode ${selectedMethod?.toLowerCase()} berhasil disimpan!",
                //     Color(0xFF10B981),
                //     Icons.check_circle,
                //   );

                //   Navigator.of(context, rootNavigator: true).pop();

                //   Navigator.pushReplacement(context,
                //       MaterialPageRoute(builder: (context) => Beranda()));
                // } catch (e) {
                //   flushbar(context, "Gagal menyimpan metode. $e",
                //       Colors.red.shade600, Icons.error);
                // }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.cyan.shade600,
              ),
              child: const Text(
                'Ya, Konfirmasi',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showAnalogiDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              Icon(Icons.help_outline, color: Colors.cyan.shade600, size: 28),
              const SizedBox(width: 12),
              const Text('Analogi'),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Bayangkan anda membeli barang yang sama di bulan Januari',
                ),
                const SizedBox(height: 6),
                _buildHelpItem('5 Januari', 'Rp100.000'),
                _buildHelpItem('15 Januari', 'Rp120.000'),
                _buildHelpItem('30 Januari', 'Rp130.000'),
                _buildHelpItem(
                  'Weighted Average',
                  'Saat ekonomi inflasi atau deflasi, HPP Anda cenderung lebih stabil. Ini karena metode ini mengambil rata-rata biaya dari SEMUA barang yang masuk, sehingga perubahan harga yang drastis (lonjakan atau penurunan) akan "diredam" oleh harga-harga lain yang sudah ada. Laba Anda akan terlihat konsisten, tidak melonjak drastis.',
                ),
                _buildHelpItem(
                  'FIFO - produk lama keluar dulu',
                  'Dalam inflasi (harga naik) seperti contoh Anda, HPP Anda akan terlihat lebih rendah. Anda menggunakan stok paling awal (yang Rp 100.000), sehingga selisih dengan harga jual yang tinggi (karena inflasi) akan membuat laba bersih Anda terlihat lebih tinggi.',
                ),
                _buildHelpItem(
                  'LIFO - untuk optimasi pajak',
                  'Dalam inflasi (harga naik) seperti contoh Anda, HPP Anda akan terlihat lebih tinggi. Anda menggunakan stok yang paling baru masuk (yang Rp 130.000), sehingga selisih dengan harga jual akan membuat laba bersih Anda terlihat lebih rendah. Ini seringkali dipilih untuk tujuan pajak, karena laba yang lebih rendah berarti kewajiban pajak yang berpotensi lebih kecil saat inflasi.',
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'Mengerti',
                style: TextStyle(color: Colors.cyan.shade600),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showHelpDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              Icon(Icons.help_outline, color: Colors.cyan.shade600, size: 28),
              const SizedBox(width: 12),
              const Text('Panduan Memilih'),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildHelpItem(
                  'Bisnis F&B dengan menu racikan',
                  'Weighted Average - stabil dan mudah dipahami',
                ),
                _buildHelpItem(
                  'Fashion/Pakaian',
                  'FIFO - produk lama keluar dulu',
                ),
                _buildHelpItem(
                  'Produk dengan harga bahan baku fluktuatif',
                  'LIFO - untuk optimasi pajak (Tidak disarankan)',
                ),
                _buildHelpItem(
                  'Bisnis baru/belum pasti',
                  'Weighted Average - paling aman',
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'Mengerti',
                style: TextStyle(color: Colors.cyan.shade600),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildHelpItem(String business, String recommendation) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: RichText(
        text: TextSpan(
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey.shade700,
            height: 1.4,
          ),
          children: [
            TextSpan(
              text: '$business: ',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            TextSpan(text: recommendation),
          ],
        ),
      ),
    );
  }

  String _getMethodName(String method) {
    switch (method) {
      case 'FIFO':
        return 'FIFO (First In, First Out)';
      case 'LIFO':
        return 'LIFO (Last In, First Out)';
      case 'WEIGHTED_AVERAGE':
        return 'Weighted Average (Rata-rata Tertimbang)';
      default:
        return method;
    }
  }
}
