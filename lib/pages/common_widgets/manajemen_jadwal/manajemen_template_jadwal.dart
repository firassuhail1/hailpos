import 'package:flutter/material.dart';
import 'package:pos/controller/template_jadwal_controller.dart';
import 'package:provider/provider.dart';
import 'package:pos/models/UserScheduleTemplate.dart';

class ManajemenTemplateJadwal extends StatefulWidget {
  final int outletId;

  const ManajemenTemplateJadwal({super.key, required this.outletId});

  @override
  State<ManajemenTemplateJadwal> createState() =>
      _ManajemenTemplateJadwalState();
}

class _ManajemenTemplateJadwalState extends State<ManajemenTemplateJadwal> {
  late TemplateJadwalController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TemplateJadwalController(outletId: widget.outletId);
    _controller.initialize();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _showSnackBar(String message, {bool isError = false}) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? Colors.red : null,
        ),
      );
    }
  }

  Future<void> _handleDeleteTemplate(int templateId, String userName) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: Row(
              children: [
                Icon(Icons.warning_rounded, color: Colors.red, size: 28),
                SizedBox(width: 12),
                Text('Konfirmasi Hapus', style: TextStyle(color: Colors.red)),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Hapus pola jadwal untuk:'),
                SizedBox(height: 8),
                Container(
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    userName,
                    style: TextStyle(fontWeight: FontWeight.w600),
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
                onPressed: () => Navigator.pop(context, false),
                child: Text('Batal', style: TextStyle(color: Colors.grey[700])),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text('Hapus', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
    );

    if (confirm == true) {
      final success = await _controller.deleteTemplate(templateId);
      if (success) {
        _showSnackBar('✓ Pola jadwal berhasil dihapus');
      } else if (_controller.errorMessage != null) {
        _showSnackBar(_controller.errorMessage!, isError: true);
      }
    }
  }

  void _showTemplateForm() {
    final formKey = GlobalKey<FormState>();
    int? selectedUserId;
    int? selectedDay;
    int? selectedShiftId;
    String? selectedRole;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Color(0xFF00BCD4).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(Icons.add, color: Color(0xFF00BCD4)),
                  ),
                  SizedBox(width: 12),
                  Text('Tambah Pola Jadwal', style: TextStyle(fontSize: 16)),
                ],
              ),
              content: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Dropdown Karyawan
                      DropdownButtonFormField<int>(
                        decoration: InputDecoration(
                          labelText: 'Pilih Karyawan',
                          prefixIcon: Icon(Icons.person, size: 20),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 16,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: Colors.grey.shade300),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: Colors.cyan),
                          ),
                        ),
                        value: selectedUserId,
                        items:
                            _controller.users
                                .map(
                                  (user) => DropdownMenuItem(
                                    value: user.id,
                                    child: Text(user.name),
                                  ),
                                )
                                .toList(),
                        onChanged: (value) {
                          setDialogState(() {
                            selectedUserId = value;
                            if (value != null) {
                              final selectedUser = _controller.users.firstWhere(
                                (u) => u.id == value,
                              );
                              selectedRole = selectedUser.role;
                            }
                          });
                        },
                        validator:
                            (value) => value == null ? 'Pilih karyawan' : null,
                      ),
                      const SizedBox(height: 16),

                      // Dropdown Hari
                      DropdownButtonFormField<int>(
                        decoration: InputDecoration(
                          labelText: 'Pilih Hari',
                          prefixIcon: Icon(Icons.calendar_today, size: 20),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 16,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: Colors.grey.shade300),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: Colors.cyan),
                          ),
                        ),
                        value: selectedDay,
                        items:
                            _controller.dayNames.entries
                                .map(
                                  (entry) => DropdownMenuItem(
                                    value: entry.key,
                                    child: Text(entry.value),
                                  ),
                                )
                                .toList(),
                        onChanged: (value) {
                          setDialogState(() => selectedDay = value);
                        },
                        validator:
                            (value) =>
                                value == null ? 'Pilih hari kerja' : null,
                      ),
                      const SizedBox(height: 16),

                      // Dropdown Shift
                      DropdownButtonFormField<int>(
                        isExpanded: true,
                        decoration: InputDecoration(
                          labelText: 'Pilih Shift',
                          prefixIcon: Icon(Icons.access_time, size: 20),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 16,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: Colors.grey.shade300),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: Colors.cyan),
                          ),
                        ),
                        value: selectedShiftId,
                        items:
                            _controller.shiftTemplates
                                .map(
                                  (shift) => DropdownMenuItem(
                                    value: shift.id,
                                    child: Text(
                                      '${shift.name} (${shift.startTime.substring(0, 5)}-${shift.endTime.substring(0, 5)})',
                                    ),
                                  ),
                                )
                                .toList(),
                        onChanged: (value) {
                          setDialogState(() => selectedShiftId = value);
                        },
                        validator:
                            (value) => value == null ? 'Pilih shift' : null,
                      ),
                      const SizedBox(height: 16),

                      // Dropdown Role (Auto-filled)
                      DropdownButtonFormField<String>(
                        decoration: InputDecoration(
                          labelText: 'Pilih Role',
                          prefixIcon: Icon(Icons.badge, size: 20),
                          helperText:
                              selectedUserId != null
                                  ? '✓ Auto-filled dari data karyawan'
                                  : null,
                          helperStyle: TextStyle(
                            color: Colors.green,
                            fontSize: 11,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 16,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: Colors.grey.shade300),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: Colors.cyan),
                          ),
                        ),
                        value: selectedRole,
                        items:
                            _controller.roles
                                .map(
                                  (role) => DropdownMenuItem(
                                    value: role.role,
                                    child: Text(role.role),
                                  ),
                                )
                                .toList(),
                        onChanged: (value) {
                          setDialogState(() => selectedRole = value);
                        },
                        validator:
                            (value) => value == null ? 'Pilih role' : null,
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: Text(
                    'Batal',
                    style: TextStyle(color: Colors.grey[700]),
                  ),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (formKey.currentState!.validate()) {
                      Navigator.of(dialogContext).pop();

                      final success = await _controller.addTemplate(
                        userId: selectedUserId!,
                        dayOfWeek: selectedDay!,
                        shiftTemplateId: selectedShiftId!,
                        roleAtShift: selectedRole!,
                      );

                      if (success) {
                        _showSnackBar('✓ Pola jadwal berhasil ditambahkan');
                      } else if (_controller.errorMessage != null) {
                        _showSnackBar(_controller.errorMessage!, isError: true);
                      }
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFF00BCD4),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text('Simpan', style: TextStyle(color: Colors.white)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _controller,
      child: Scaffold(
        backgroundColor: Colors.grey[50],
        appBar: _buildAppBar(),
        body: _buildBody(),
        floatingActionButton: _buildFAB(),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: const Text(
        'Template Jadwal',
        style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
      ),
      backgroundColor: const Color(0xFF00BCD4),
      elevation: 0,
      iconTheme: const IconThemeData(color: Colors.white),
      actions: [
        IconButton(
          icon: const Icon(Icons.refresh, color: Colors.white),
          onPressed: () => _controller.fetchTemplates(),
          tooltip: 'Refresh',
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildFAB() {
    return Consumer<TemplateJadwalController>(
      builder: (context, controller, child) {
        // Cek apakah data meta sudah tersedia
        final canAdd =
            controller.users.isNotEmpty &&
            controller.shiftTemplates.isNotEmpty &&
            controller.roles.isNotEmpty;

        return FloatingActionButton.extended(
          onPressed: canAdd ? _showTemplateForm : null,
          backgroundColor: canAdd ? Color(0xFF00BCD4) : Colors.grey,
          icon: const Icon(Icons.add, color: Colors.white),
          label: const Text(
            'Tambah Template',
            style: TextStyle(color: Colors.white),
          ),
        );
      },
    );
  }

  Widget _buildBody() {
    return Consumer<TemplateJadwalController>(
      builder: (context, controller, child) {
        if (controller.isLoading) {
          return _buildLoadingState();
        }

        // ✅ Cek error dulu sebelum empty state
        if (controller.errorMessage != null && !controller.hasTemplates) {
          return _buildErrorState(controller.errorMessage!);
        }

        if (!controller.hasTemplates) {
          return _buildEmptyState();
        }

        return RefreshIndicator(
          onRefresh: () => controller.fetchTemplates(),
          color: Colors.cyan,
          backgroundColor: Colors.white,
          strokeWidth: 3.0,
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(child: _buildStatisticsHeader(controller)),
              _buildTemplateList(controller),
              SliverPadding(padding: EdgeInsets.only(bottom: 80)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildErrorState(String error) {
    final bool isOffline =
        error.contains('SocketException') ||
        error.contains('Failed host lookup') ||
        error.contains('ClientException') ||
        error.contains('koneksi');

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: Colors.orange.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isOffline ? Icons.wifi_off_rounded : Icons.cloud_off_rounded,
                size: 56,
                color: Colors.orange,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              isOffline ? 'Tidak Ada Koneksi' : 'Gagal Memuat Data',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
            ),
            const SizedBox(height: 10),
            Text(
              isOffline
                  ? 'Periksa koneksi internet Anda, lalu coba lagi.'
                  : 'Terjadi kesalahan saat mengambil data template.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[500],
                height: 1.5,
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _controller.fetchTemplates(),
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Coba Lagi'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00BCD4),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(color: Color(0xFF00BCD4)),
          const SizedBox(height: 16),
          Text('Memuat template...', style: TextStyle(color: Colors.grey[600])),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.schedule, size: 64, color: Colors.grey[400]),
            ),
            const SizedBox(height: 24),
            Text(
              'Belum Ada Template',
              style: TextStyle(
                fontSize: 20,
                color: Colors.grey[800],
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Template adalah pola jadwal mingguan\nyang akan digunakan saat generate jadwal',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            _buildInfoCard(
              icon: Icons.info_outline,
              title: 'Cara Kerja Template:',
              steps: [
                '1. Tentukan karyawan dan hari kerjanya',
                '2. Pilih shift (waktu kerja)',
                '3. Template siap digunakan untuk generate',
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required List<String> steps,
  }) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Color(0xFF00BCD4).withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Color(0xFF00BCD4).withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: Color(0xFF00BCD4), size: 20),
              SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF00BCD4),
                  fontSize: 14,
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          ...steps.map(
            (step) => Padding(
              padding: EdgeInsets.only(left: 8, bottom: 4),
              child: Text(
                step,
                style: TextStyle(fontSize: 13, color: Colors.grey[700]),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatisticsHeader(TemplateJadwalController controller) {
    return Container(
      margin: EdgeInsets.all(16),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF00BCD4), Color(0xFF00ACC1)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Color(0xFF00BCD4).withOpacity(0.3),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildStatItem(
              label: 'Total Template',
              value: controller.totalTemplates.toString(),
              icon: Icons.schedule,
            ),
          ),
          Container(width: 1, height: 40, color: Colors.white24),
          Expanded(
            child: _buildStatItem(
              label: 'Karyawan',
              value: controller.totalUsers.toString(),
              icon: Icons.people,
            ),
          ),
          Container(width: 1, height: 40, color: Colors.white24),
          Expanded(
            child: _buildStatItem(
              label: 'Hari Tersibuk',
              value: controller.dayNames[controller.getMostBusyDay()]!
                  .substring(0, 3),
              icon: Icons.trending_up,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem({
    required String label,
    required String value,
    required IconData icon,
  }) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 24),
        SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        Text(
          label,
          style: TextStyle(fontSize: 12, color: Colors.white70),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildTemplateList(TemplateJadwalController controller) {
    final userIds = controller.userIds;

    return SliverList(
      delegate: SliverChildBuilderDelegate((context, index) {
        final userId = userIds[index];
        final templates = controller.getTemplatesByUserId(userId);
        final userName = controller.getUserName(userId);

        return _buildUserTemplateSection(userName, templates, controller);
      }, childCount: userIds.length),
    );
  }

  Widget _buildUserTemplateSection(
    String userName,
    List<UserScheduleTemplate> templates,
    TemplateJadwalController controller,
  ) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header dengan nama karyawan
          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Color(0xFF00BCD4).withOpacity(0.1),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Color(0xFF00BCD4),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Center(
                    child: Text(
                      userName
                          .split(' ')
                          .map((e) => e[0])
                          .take(2)
                          .join()
                          .toUpperCase(),
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        userName,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey[800],
                        ),
                      ),
                      Text(
                        '${templates.length} pola jadwal',
                        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Color(0xFF00BCD4),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${templates.length}',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // List template untuk user ini
          ...templates.asMap().entries.map((entry) {
            final index = entry.key;
            final template = entry.value;
            final isLast = index == templates.length - 1;

            return _buildTemplateCard(template, controller, isLast);
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildTemplateCard(
    UserScheduleTemplate template,
    TemplateJadwalController controller,
    bool isLast,
  ) {
    final dayColor = controller.getDayColor(template.dayOfWeek);

    return Container(
      decoration: BoxDecoration(
        border: Border(
          bottom:
              isLast
                  ? BorderSide.none
                  : BorderSide(color: Colors.grey.shade200, width: 1),
        ),
      ),
      child: ListTile(
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: dayColor.withOpacity(0.15),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: dayColor.withOpacity(0.4), width: 2),
          ),
          child: Center(
            child: Text(
              controller.dayNames[template.dayOfWeek]!.substring(0, 3),
              style: TextStyle(
                color: dayColor,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
        ),
        title: Row(
          children: [
            Text(
              controller.dayNames[template.dayOfWeek]!,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 15,
                color: Colors.black87,
              ),
            ),
            SizedBox(width: 8),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: Color(0xFF00BCD4).withOpacity(0.1),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                template.roleAtShift,
                style: TextStyle(
                  color: Color(0xFF00BCD4),
                  fontWeight: FontWeight.w600,
                  fontSize: 10,
                ),
              ),
            ),
          ],
        ),
        subtitle: Padding(
          padding: EdgeInsets.only(top: 6),
          child: Row(
            children: [
              Icon(Icons.access_time, size: 14, color: Colors.grey[600]),
              SizedBox(width: 4),
              Text(
                template.shiftName,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        trailing: IconButton(
          icon: Icon(Icons.delete_outline, color: Colors.red[400]),
          onPressed:
              () => _handleDeleteTemplate(
                template.id,
                '${controller.dayNames[template.dayOfWeek]} - ${template.userName}',
              ),
          tooltip: 'Hapus template',
        ),
      ),
    );
  }
}
