import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:pos/pages/owner/screens/beranda/owner_dashboard.dart';
import 'package:pos/services/tenant_services.dart';
import 'package:pos/utils/flushbar.dart';
import 'package:pos/models/Toko.dart';
import 'package:pos/utils/secure_storage.dart'; // Import secure storage abstraction

class MakeToMethodSelection extends StatefulWidget {
  const MakeToMethodSelection({Key? key}) : super(key: key);

  @override
  State<MakeToMethodSelection> createState() => _MakeToMethodSelectionState();
}

class _MakeToMethodSelectionState extends State<MakeToMethodSelection> {
  // Gunakan SecureStorage yang sudah support multi-platform
  final SecureStorage _storage = SecureStorage();

  String? selectedMethod;
  bool showDetailedInfo = false;

  Toko? tenant;

  @override
  void initState() {
    super.initState();
    getTenant();
  }

  void getTenant() async {
    String? _toko = await _storage.read(key: '_tenant');

    if (_toko == null || !mounted) return;

    final toko = Toko.fromJson(jsonDecode(_toko));

    if (!mounted) return;

    setState(() {
      tenant = toko;
    });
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
          'Pengaturan Metode Produksi',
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
                          'Pilih metode produksi yang sesuai dengan model bisnis Anda.\nPilihan ini akan mempengaruhi manajemen stok, produksi, dan operasional toko Anda.',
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
              'Pilih Metode Produksi Bisnis',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade800,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              'Tentukan apakah bisnis Anda memproduksi barang berdasarkan stok yang tersedia atau berdasarkan pesanan pelanggan. Hal ini akan mempengaruhi cara aplikasi mengelola inventory dan proses produksi.',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey.shade600,
                height: 1.5,
              ),
            ),

            const SizedBox(height: 24),

            // Method Cards
            _buildMethodCard(
              'make_to_stock',
              'Make to Stock (MTS)',
              'Produksi berdasarkan prediksi permintaan',
              'Cocok untuk produk dengan permintaan yang stabil dan dapat diprediksi, seperti barang dengan produksi sendiri, produk retail umum. Singkatnya, produk jadi yang dijual harus menyimpan stok dahulu dari proses produksi baru bisa dijual.',
              Icons.inventory_2,
              Colors.blue,
              [
                'Stok selalu tersedia',
                'Waktu tunggu pelanggan minimal',
                'Efisiensi produksi tinggi',
                'Risiko barang expired/rusak',
              ],
            ),

            const SizedBox(height: 16),

            _buildMethodCard(
              'make_to_order',
              'Make to Order (MTO)',
              'Produksi berdasarkan pesanan pelanggan',
              'Cocok untuk produk custom, makanan segar, atau produk dengan variasi tinggi yang dibuat setelah ada pesanan. Singkatnya, produk jadi tidak melakukan produksi untuk membuat stok, tetapi metode ini baru melakukan produksi saat ada pesanan masuk saat itu.',
              Icons.assignment,
              Colors.green,
              [
                'Tidak ada waste/kerusakan stok',
                'Produk selalu fresh',
                'Fleksibilitas tinggi',
                'Waktu tunggu pelanggan lebih lama',
              ],
            ),

            const SizedBox(height: 16),

            _buildMethodCard(
              'hybrid',
              'Hybrid (MTS + MTO)',
              'Kombinasi kedua metode',
              'Cocok untuk bisnis yang memiliki produk andalan (MTS) dan produk custom (MTO), seperti F&B dengan menu reguler dan menu spesial',
              Icons.merge_type,
              Colors.purple,
              [
                'Fleksibilitas maksimal',
                'Mengoptimalkan kedua strategi',
                'Cocok untuk bisnis berkembang',
                'Manajemen lebih kompleks',
              ],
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
                            ? 'Sembunyikan contoh bisnis dan implementasi'
                            : 'Tampilkan contoh bisnis dan implementasi detail',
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
                    'Pilih metode produksi yang paling sesuai dengan model bisnis Anda:',
                    style: TextStyle(fontSize: 16, color: Colors.grey.shade700),
                  ),

                  const SizedBox(height: 16),

                  // Radio buttons
                  _buildRadioOption('make_to_stock', 'Make to Stock (MTS)'),
                  _buildRadioOption('make_to_order', 'Make to Order (MTO)'),
                  _buildRadioOption('hybrid', 'Hybrid (MTS + MTO)'),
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
                        'Perhatian',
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
                    '• Akan mempengaruhi cara manajemen stok dan produksi\n• Dapat diubah nantinya sesuai perkembangan bisnis\n• Pastikan pilihan sesuai dengan operasional saat ini',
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
                onPressed: _showBusinessExamplesDialog,
                child: Text(
                  'Lihat contoh bisnis untuk setiap metode',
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
    String value,
    String title,
    String subtitle,
    String description,
    IconData icon,
    Color color,
    List<String> features,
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
              fontSize: 14,
              color: Colors.grey.shade600,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 16),
          // Features
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children:
                features
                    .map(
                      (feature) => Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: color.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: color.withOpacity(0.3)),
                        ),
                        child: Text(
                          feature,
                          style: TextStyle(
                            fontSize: 12,
                            color: color.withOpacity(0.8),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    )
                    .toList(),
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
            'Contoh Implementasi per Jenis Bisnis:',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.cyan.shade800,
            ),
          ),
          const SizedBox(height: 16),
          _buildBusinessExample(
            'Toko Kelontong/Sembako',
            'Make to Stock (MTS)',
            'Stok barang berdasarkan penjualan harian, mingguan. Produk selalu tersedia.',
            Colors.blue,
          ),
          _buildBusinessExample(
            'Warung Makan/Catering',
            'Make to Order (MTO)',
            'Masak setelah ada pesanan, bahan baku disiapkan, produk fresh.',
            Colors.green,
          ),
          _buildBusinessExample(
            'Toko Roti/Bakery',
            'Hybrid',
            'Roti populer diproduksi rutin (MTS), kue custom berdasarkan pesanan (MTO).',
            Colors.purple,
          ),
          _buildBusinessExample(
            'Toko Pakaian',
            'Make to Stock (MTS)',
            'Stok berdasarkan trend dan musim, display produk untuk pelanggan.',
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
              'Tip: Bisnis yang baru mulai bisa memilih Make to Order dulu untuk mengurangi risiko, kemudian beralih ke Make to Stock atau Hybrid setelah memahami pola permintaan pelanggan.\n \nTetapi khusus untuk toko retail dan sejenisnya yang menggunakan konsep (beli lalu dijual), wajib menggunakan Make To Stock.',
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

  Widget _buildBusinessExample(
    String business,
    String method,
    String description,
    Color color,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 6,
            height: 6,
            margin: const EdgeInsets.only(top: 8, right: 12),
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  business,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey.shade800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  method,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey.shade600,
                    height: 1.3,
                  ),
                ),
              ],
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
          title: const Text('Konfirmasi Final'),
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
                'Metode ini dapat diubah nanti sesuai perkembangan bisnis. Apakah Anda yakin dengan pilihan ini?',
                style: TextStyle(fontSize: 14, color: Colors.grey.shade700),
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
                try {
                  final result = await TenantServices().editMakeToMethod(
                    tenant!.id,
                    selectedMethod ?? "make_to_stock",
                    "make_to_method",
                  );

                  if (!mounted) return;
                  setState(() {
                    tenant = result;
                  });

                  // Simpan menggunakan SecureStorage yang support multi-platform
                  await _storage.write(
                    key: '_tenant',
                    value: jsonEncode(tenant?.toJson()),
                  );

                  await flushbar(
                    context,
                    "Metode ${_getMethodName(selectedMethod!)} berhasil disimpan!",
                    Color(0xFF10B981),
                    Icons.check_circle,
                  );

                  Navigator.of(context, rootNavigator: true).pop();

                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => OwnerDashboard()),
                  );
                } catch (e) {
                  flushbar(
                    context,
                    "Gagal menyimpan metode. $e",
                    Colors.red.shade600,
                    Icons.error,
                  );
                }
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

  void _showBusinessExamplesDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              Icon(Icons.business, color: Colors.cyan.shade600, size: 28),
              const SizedBox(width: 12),
              const Text('Contoh Bisnis'),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Make to Stock (MTS):',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue.shade700,
                  ),
                ),
                const SizedBox(height: 8),
                _buildHelpItem(
                  'Toko Kelontong',
                  'Stok beras, minyak, gula, dll berdasarkan penjualan harian',
                ),
                _buildHelpItem(
                  'Minimarket',
                  'Stok produk consumer goods yang terjual rutin',
                ),
                _buildHelpItem(
                  'Toko Pakaian',
                  'Stok berdasarkan trend dan musim',
                ),
                const SizedBox(height: 16),
                Text(
                  'Make to Order (MTO):',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.green.shade700,
                  ),
                ),
                const SizedBox(height: 8),
                _buildHelpItem(
                  'Warung Makan',
                  'Masak setelah ada pesanan pelanggan',
                ),
                _buildHelpItem('Catering', 'Produksi berdasarkan order event'),
                _buildHelpItem(
                  'Tukang Jahit',
                  'Jahit setelah ada pesanan custom',
                ),
                _buildHelpItem('Café', 'Dibuat setelah ada pemesanan.'),
                const SizedBox(height: 16),
                Text(
                  'Hybrid (MTS + MTO):',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.purple.shade700,
                  ),
                ),
                const SizedBox(height: 8),
                _buildHelpItem(
                  'Toko Roti',
                  'Roti populer diproduksi rutin, kue custom by order',
                ),
                _buildHelpItem(
                  'Toko Furniture',
                  'Produk standar ready stock, custom furniture by order',
                ),
                const Text(
                  'Tip: Ini adalah contoh bisnis, tidak selalu harus seperti itu.',
                  style: TextStyle(
                    fontStyle: FontStyle.italic,
                    color: Colors.cyan,
                  ),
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
                Text(
                  'Pertanyaan untuk membantu Anda memilih:',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey.shade800,
                  ),
                ),
                const SizedBox(height: 12),
                _buildHelpItem(
                  'Apakah produk Anda tahan lama?',
                  'Jika ya → MTS, Jika tidak → MTO',
                ),
                _buildHelpItem(
                  'Apakah permintaan pelanggan dapat diprediksi?',
                  'Jika ya → MTS, Jika tidak → MTO',
                ),
                _buildHelpItem(
                  'Apakah pelanggan mau menunggu produksi?',
                  'Jika ya → MTO, Jika tidak → MTS',
                ),
                _buildHelpItem(
                  'Apakah modal untuk stok cukup?',
                  'Jika ya → MTS, Jika tidak → MTO',
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.cyan.shade50,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'Tip: Jika masih ragu, pilih Hybrid. Ini memberikan fleksibilitas maksimal untuk bisnis yang berkembang.',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.cyan.shade700,
                      fontStyle: FontStyle.italic,
                      height: 1.4,
                    ),
                  ),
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

  Widget _buildHelpItem(String question, String answer) {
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
              text: '$question\n',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            TextSpan(text: answer),
          ],
        ),
      ),
    );
  }

  String _getMethodName(String method) {
    switch (method) {
      case 'make_to_stock':
        return 'Make to Stock (MTS)';
      case 'make_to_order':
        return 'Make to Order (MTO)';
      case 'hybrid':
        return 'Hybrid (MTS + MTO)';
      default:
        return method;
    }
  }
}
