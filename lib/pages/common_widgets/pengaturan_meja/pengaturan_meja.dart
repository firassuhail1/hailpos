import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:pos/pages/common_widgets/drawer/common_drawer.dart';
import 'package:pos/utils/flushbar.dart';
import 'package:pos/utils/print/print_meja.dart';
import 'package:pos/services/table_services.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:saver_gallery/saver_gallery.dart';

class PengaturanMeja extends StatefulWidget {
  @override
  _PengaturanMejaState createState() => _PengaturanMejaState();
}

class _PengaturanMejaState extends State<PengaturanMeja> {
  final TableService _tableService = TableService();
  List<dynamic> _tables = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchTables();
  }

  Future<void> _fetchTables() async {
    setState(() => _isLoading = true);
    try {
      final tables = await _tableService.fetchTables();
      setState(() {
        _tables = tables;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      _showErrorSnackBar(e.toString());
    }
  }

  void _showTableForm({Map<String, dynamic>? table}) {
    final _tableNumberController = TextEditingController(
      text: table?['table_number'],
    );
    final _capacityController = TextEditingController(
      text: table?['capacity']?.toString() ?? '4',
    );

    String _selectedStatus = table?['status'] ?? 'available';

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: Row(
                children: [
                  Icon(
                    table == null ? Icons.add_circle : Icons.edit,
                    color: const Color(0xFF00BCD4),
                    size: 28,
                  ),
                  SizedBox(width: 12),
                  Text(
                    table == null ? 'Tambah Meja' : 'Edit Meja',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[800],
                    ),
                  ),
                ],
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Nomor Meja
                    TextField(
                      controller: _tableNumberController,
                      decoration: InputDecoration(
                        labelText: 'Nomor Meja',
                        prefixIcon: Icon(
                          Icons.table_bar,
                          color: Color(0xFF00BCD4),
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(
                            color: Color(0xFF00BCD4),
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 16),

                    // Kapasitas
                    TextField(
                      controller: _capacityController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'Kapasitas (Jumlah Kursi)',
                        prefixIcon: Icon(
                          Icons.people,
                          color: Color(0xFF00BCD4),
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(
                            color: Color(0xFF00BCD4),
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 16),

                    // Status
                    DropdownButtonFormField<String>(
                      value: _selectedStatus,
                      decoration: InputDecoration(
                        labelText: 'Status',
                        prefixIcon: Icon(
                          Icons.info_outline,
                          color: Color(0xFF00BCD4),
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(
                            color: Color(0xFF00BCD4),
                            width: 2,
                          ),
                        ),
                      ),
                      items: [
                        DropdownMenuItem(
                          value: 'available',
                          child: Row(
                            children: [
                              Container(
                                width: 12,
                                height: 12,
                                decoration: BoxDecoration(
                                  color: Colors.green,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              SizedBox(width: 8),
                              Text('Tersedia'),
                            ],
                          ),
                        ),
                        DropdownMenuItem(
                          value: 'occupied',
                          child: Row(
                            children: [
                              Container(
                                width: 12,
                                height: 12,
                                decoration: BoxDecoration(
                                  color: Colors.red,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              SizedBox(width: 8),
                              Text('Terisi'),
                            ],
                          ),
                        ),
                        DropdownMenuItem(
                          value: 'reserved',
                          child: Row(
                            children: [
                              Container(
                                width: 12,
                                height: 12,
                                decoration: BoxDecoration(
                                  color: Colors.orange,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              SizedBox(width: 8),
                              Text('Direservasi'),
                            ],
                          ),
                        ),
                      ],
                      onChanged: (value) {
                        setDialogState(() {
                          _selectedStatus = value!;
                        });
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    'Batal',
                    style: TextStyle(color: Colors.grey[700]),
                  ),
                ),
                ElevatedButton(
                  onPressed: () async {
                    final tableNumber = _tableNumberController.text;
                    final capacity =
                        int.tryParse(_capacityController.text) ?? 4;

                    if (tableNumber.isNotEmpty) {
                      try {
                        if (table == null) {
                          await _tableService.createTable(
                            tableNumber: tableNumber,
                            capacity: capacity,
                            status: _selectedStatus,
                          );
                        } else {
                          await _tableService.updateTable(
                            tableId: table['id'],
                            tableNumber: tableNumber,
                            capacity: capacity,
                            status: _selectedStatus,
                          );
                        }
                        Navigator.pop(context);
                        _fetchTables();

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              table == null
                                  ? 'Meja berhasil ditambahkan'
                                  : 'Meja berhasil diperbarui',
                            ),
                            backgroundColor: Colors.green,
                          ),
                        );
                      } catch (e) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(_getFriendlyError(e.toString())),
                            backgroundColor: Colors.red[700],
                          ),
                        );
                      }
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFF00BCD4),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _deleteTable(Map<String, dynamic> table) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              Icon(Icons.warning_rounded, color: Colors.red, size: 28),
              SizedBox(width: 12),
              Text(
                'Konfirmasi Hapus',
                style: TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Apakah Anda yakin ingin menghapus meja ini?',
                style: TextStyle(fontSize: 16),
              ),
              SizedBox(height: 12),
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Nomor Meja: ${table['table_number']}',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    SizedBox(height: 4),
                    Text('ID: ${table['id']}'),
                  ],
                ),
              ),
              SizedBox(height: 12),
              Text(
                'Tindakan ini tidak dapat dibatalkan.',
                style: TextStyle(
                  color: Colors.red,
                  fontSize: 12,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Batal', style: TextStyle(color: Colors.grey[700])),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.of(context).pop();
                await _tableService.deleteTable(table['id']);
                _fetchTables();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text('Hapus'),
            ),
          ],
        );
      },
    );
  }

  void _showQrCode(Map<String, dynamic> table) {
    final qrData = json.encode({'table_number': table['table_number']});
    GlobalKey qrKey = GlobalKey();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            'QR Code Meja ${table['table_number']}',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.grey[800],
            ),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                RepaintBoundary(
                  key: qrKey,
                  child: Container(
                    color: Colors.white,
                    padding: EdgeInsets.all(16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          "Meja ${table['table_number']}",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 10),
                        SizedBox(
                          width: 200.0,
                          height: 200.0,
                          child: QrImageView(
                            data: qrData,
                            version: QrVersions.auto,
                            size: 200.0,
                          ),
                        ),
                        SizedBox(height: 10),
                        Text(
                          'Pindai QR ini untuk memesan',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: () async {
                    await _printToThermal(qrData);
                  },
                  icon: Icon(Icons.print),
                  label: Text('Cetak dengan Printer Thermal'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFF00BCD4),
                    foregroundColor: Colors.white,
                    minimumSize: Size(double.infinity, 45),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                SizedBox(height: 10),
                ElevatedButton.icon(
                  onPressed: () async {
                    await _saveQrToGallery(
                      qrKey,
                      table['table_number'],
                      context,
                    );
                  },
                  icon: Icon(Icons.save),
                  label: Text('Simpan sebagai PNG'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    minimumSize: Size(double.infinity, 45),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _printToThermal(String data) async {
    List<int> printValue = await Print.instance.printMeja(data);
    final bool isConnected = await PrintBluetoothThermal.connectionStatus;
    if (isConnected) {
      await PrintBluetoothThermal.writeBytes(printValue);
    } else {
      showConnectionFlushbar(context, "Printer belum terhubung.");
    }
  }

  Future<void> _saveQrToGallery(
    GlobalKey qrKey,
    String tableNumber,
    BuildContext context,
  ) async {
    try {
      if (await Permission.storage.request().isGranted ||
          await Permission.photos.request().isGranted ||
          await Permission.mediaLibrary.request().isGranted) {
        final boundary =
            qrKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
        ui.Image image = await boundary.toImage(pixelRatio: 3.0);
        ByteData? byteData = await image.toByteData(
          format: ui.ImageByteFormat.png,
        );
        if (byteData == null) throw "Gagal konversi image ke bytes.";

        Uint8List pngBytes = byteData.buffer.asUint8List();

        await SaverGallery.saveImage(
          pngBytes,
          fileName: "qr_table_$tableNumber.png",
          skipIfExists: false,
          androidRelativePath: "Pictures/Hailpos",
        );

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("QR Meja $tableNumber berhasil disimpan ke galeri."),
          ),
        );
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Izin akses galeri ditolak.")));
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Gagal menyimpan QR. Coba lagi.")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      drawer: CommonDrawer(currentRoute: 'table'),
      appBar: _buildAppBar(),
      body: _buildBody(),
      floatingActionButton: _buildFloatingActionButton(),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: const Text(
        'Pengaturan Meja',
        style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
      ),
      backgroundColor: const Color(0xFF00BCD4),
      elevation: 4,
      iconTheme: const IconThemeData(color: Colors.white),
    );
  }

  Widget _buildBody() {
    return RefreshIndicator(
      onRefresh: _fetchTables,
      color: Colors.cyan,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const SizedBox(height: 20),
            Expanded(
              child:
                  _isLoading
                      ? _buildLoadingState()
                      : _tables.isNotEmpty
                      ? _buildTableList()
                      : _buildEmptyState(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final totalMeja = _tables.length;
    final mejatersedia =
        _tables.where((t) => t['status'] == 'available').length;
    final mejaTerisi = _tables.where((t) => t['status'] == 'occupied').length;
    final mejaReservasi =
        _tables.where((t) => t['status'] == 'reserved').length;

    return SizedBox(
      height: 130,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(vertical: 8),
        children: [
          _buildStatCard(
            title: 'Total Meja',
            value: totalMeja.toString(),
            icon: Icons.table_bar,
            color: Color(0xFF10B981),
          ),
          SizedBox(width: 12),
          _buildStatCard(
            title: 'Tersedia',
            value: mejatersedia.toString(),
            icon: Icons.check_circle,
            color: Color(0xFF3B82F6),
          ),
          SizedBox(width: 12),
          _buildStatCard(
            title: 'Terisi',
            value: mejaTerisi.toString(),
            icon: Icons.event_seat,
            color: Color(0xFFEF4444),
          ),
          SizedBox(width: 12),
          _buildStatCard(
            title: 'Direservasi',
            value: mejaReservasi.toString(),
            icon: Icons.bookmark,
            color: Color(0xFFF59E0B),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      width: 140,
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 6,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          SizedBox(height: 10),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Colors.grey[800],
            ),
          ),
          SizedBox(height: 2),
          Text(
            title,
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildTableList() {
    return ListView.builder(
      itemCount: _tables.length,
      itemBuilder: (context, index) {
        final table = _tables[index];
        return _buildTableCard(table);
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.table_bar_outlined, size: 80, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'Belum ada meja',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tambahkan meja pertama Anda',
            style: TextStyle(fontSize: 14, color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: Colors.cyan),
          SizedBox(height: 16),
          Text(
            'Memuat data meja...',
            style: TextStyle(color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  Widget _buildTableCard(Map<String, dynamic> table) {
    // Get status color
    Color getStatusColor(String status) {
      switch (status) {
        case 'available':
          return Colors.green;
        case 'occupied':
          return Colors.red;
        case 'reserved':
          return Colors.orange;
        default:
          return Colors.grey;
      }
    }

    // Get status text
    String getStatusText(String status) {
      switch (status) {
        case 'available':
          return 'Tersedia';
        case 'occupied':
          return 'Terisi';
        case 'reserved':
          return 'Direservasi';
        default:
          return 'Unknown';
      }
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: getStatusColor(
            table['status'] ?? 'available',
          ).withOpacity(0.3),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _buildAvatar(table['table_number']),
              const SizedBox(width: 16),
              Expanded(child: _buildTableInfo(table)),
              _buildActionButton(table),
            ],
          ),
          const SizedBox(height: 12),
          // Additional info row
          Row(
            children: [
              // Status badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: getStatusColor(
                    table['status'] ?? 'available',
                  ).withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: getStatusColor(table['status'] ?? 'available'),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      getStatusText(table['status'] ?? 'available'),
                      style: TextStyle(
                        color: getStatusColor(table['status'] ?? 'available'),
                        fontWeight: FontWeight.w600,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              // Capacity info
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.people, size: 14, color: Colors.blue[700]),
                    const SizedBox(width: 4),
                    Text(
                      '${table['capacity'] ?? 4} kursi',
                      style: TextStyle(
                        color: Colors.blue[700],
                        fontWeight: FontWeight.w600,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAvatar(String tableNumber) {
    const Color avatarColor = Color(0xFF4DB6AC);

    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: avatarColor,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Center(
        child: Text(
          tableNumber,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  Widget _buildTableInfo(Map<String, dynamic> table) {
    const Color primaryColor = Color(0xFF00BCD4);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Meja ${table['table_number']}',
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 15,
            color: Colors.black87,
          ),
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 3),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: primaryColor.withOpacity(0.15),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            'ID: ${table['id']}',
            style: TextStyle(
              color: primaryColor,
              fontWeight: FontWeight.w600,
              fontSize: 10,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton(Map<String, dynamic> table) {
    return PopupMenuButton<String>(
      onSelected: (value) => _handleMenuAction(value, table),
      itemBuilder:
          (BuildContext context) => [
            const PopupMenuItem(
              value: 'qr',
              child: Row(
                children: [
                  Icon(Icons.qr_code, color: Color(0xFF10B981), size: 20),
                  SizedBox(width: 8),
                  Text('Lihat QR Code'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'edit',
              child: Row(
                children: [
                  Icon(Icons.edit, color: Colors.orange, size: 20),
                  SizedBox(width: 8),
                  Text('Edit'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'delete',
              child: Row(
                children: [
                  Icon(Icons.delete, color: Colors.red, size: 20),
                  SizedBox(width: 8),
                  Text('Hapus'),
                ],
              ),
            ),
          ],
      icon: const Icon(Icons.more_vert, color: Colors.grey, size: 24),
    );
  }

  String _getFriendlyError(String error) {
    if (error.contains('SocketException') ||
        error.contains('Failed host lookup') ||
        error.contains('ClientException')) {
      return 'Tidak ada koneksi internet. Periksa jaringan Anda.';
    }
    if (error.contains('timeout') || error.contains('TimeoutException')) {
      return 'Koneksi timeout. Coba lagi beberapa saat.';
    }
    return 'Terjadi kesalahan. Silakan coba lagi.';
  }

  void _showErrorSnackBar(String error) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.wifi_off_rounded, color: Colors.white, size: 20),
            const SizedBox(width: 12),
            Expanded(child: Text(_getFriendlyError(error))),
          ],
        ),
        backgroundColor: Colors.orange[700],
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        action: SnackBarAction(
          label: 'Coba Lagi',
          textColor: Colors.white,
          onPressed: _fetchTables,
        ),
      ),
    );
  }

  void _handleMenuAction(String action, Map<String, dynamic> table) {
    switch (action) {
      case 'qr':
        _showQrCode(table);
        break;
      case 'edit':
        _showTableForm(table: table);
        break;
      case 'delete':
        _deleteTable(table);
        break;
    }
  }

  Widget _buildFloatingActionButton() {
    return FloatingActionButton.extended(
      onPressed: _showTableForm,
      backgroundColor: const Color(0xFF00BCD4),
      foregroundColor: Colors.white,
      icon: const Icon(Icons.add),
      label: const Text('Tambah Meja'),
    );
  }
}
