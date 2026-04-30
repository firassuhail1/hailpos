import 'package:flutter/material.dart';
import 'package:pos/controller/overtime_controller.dart';
import 'package:pos/utils/secure_storage.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

class CreateOvertimePage extends StatefulWidget {
  final int? forUserId; // Optional: untuk manager request ke karyawan

  const CreateOvertimePage({Key? key, this.forUserId}) : super(key: key);

  @override
  State<CreateOvertimePage> createState() => _CreateOvertimePageState();
}

class _CreateOvertimePageState extends State<CreateOvertimePage> {
  final _formKey = GlobalKey<FormState>();
  final _notesController = TextEditingController();

  DateTime _selectedDate = DateTime.now();
  TimeOfDay _startTime = const TimeOfDay(hour: 17, minute: 0);
  TimeOfDay _endTime = const TimeOfDay(hour: 20, minute: 0);
  String _overtimeType = 'weekday';

  int? _userId;
  int? _outletId;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final storage = SecureStorage();
    final userIdStr = await storage.read(key: 'user_id');
    final outletIdStr = await storage.read(key: 'outlet_id');
    final roleStr = await storage.read(key: 'user_role');

    // Check if user is owner/finance (global user)
    final isGlobal = roleStr == 'owner' || roleStr == 'finance';

    if (isGlobal && mounted) {
      // Owner/Finance tidak bisa request lembur
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Owner/Finance tidak dapat membuat request lembur'),
          backgroundColor: Colors.red,
        ),
      );
      Navigator.pop(context);
      return;
    }

    setState(() {
      _userId =
          widget.forUserId ?? (userIdStr != null ? int.parse(userIdStr) : null);
      _outletId = outletIdStr != null ? int.parse(outletIdStr) : null;
    });
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now().subtract(const Duration(days: 7)),
      lastDate: DateTime.now().add(const Duration(days: 30)),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(primary: Colors.cyan),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        // Auto detect overtime type based on day
        if (picked.weekday == DateTime.saturday ||
            picked.weekday == DateTime.sunday) {
          _overtimeType = 'weekend';
        } else {
          _overtimeType = 'weekday';
        }
      });
    }
  }

  Future<void> _selectStartTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _startTime,
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(primary: Colors.cyan),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _startTime = picked;
      });
    }
  }

  Future<void> _selectEndTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _endTime,
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(primary: Colors.cyan),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _endTime = picked;
      });
    }
  }

  String _formatTimeOfDay(TimeOfDay time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    if (_userId == null || _outletId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Data user atau outlet tidak ditemukan')),
      );
      return;
    }

    setState(() => _isLoading = true);

    final controller = context.read<OvertimeController>();
    final success = await controller.createOvertime(
      userId: _userId!,
      outletId: _outletId!,
      overtimeDate: _selectedDate,
      startTime: _formatTimeOfDay(_startTime),
      endTime: _formatTimeOfDay(_endTime),
      overtimeType: _overtimeType,
      notes:
          _notesController.text.trim().isNotEmpty
              ? _notesController.text.trim()
              : null,
    );

    setState(() => _isLoading = false);

    if (success) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Request lembur berhasil dibuat'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(controller.error ?? 'Gagal membuat request lembur'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.cyan,
        foregroundColor: Colors.white,
        title: const Text('Request Lembur'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Date Picker
            Card(
              child: ListTile(
                leading: const Icon(Icons.calendar_today, color: Colors.cyan),
                title: const Text('Tanggal Lembur'),
                subtitle: Text(
                  DateFormat('dd MMMM yyyy').format(_selectedDate),
                ),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: _selectDate,
              ),
            ),
            const SizedBox(height: 16),

            // Start Time
            Card(
              child: ListTile(
                leading: const Icon(Icons.access_time, color: Colors.cyan),
                title: const Text('Waktu Mulai'),
                subtitle: Text(_startTime.format(context)),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: _selectStartTime,
              ),
            ),
            const SizedBox(height: 16),

            // End Time
            Card(
              child: ListTile(
                leading: const Icon(
                  Icons.access_time_filled,
                  color: Colors.cyan,
                ),
                title: const Text('Waktu Selesai'),
                subtitle: Text(_endTime.format(context)),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: _selectEndTime,
              ),
            ),
            const SizedBox(height: 16),

            // Overtime Type
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Tipe Lembur',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      value: _overtimeType,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'weekday',
                          child: Text('Hari Kerja (1.5x)'),
                        ),
                        DropdownMenuItem(
                          value: 'weekend',
                          child: Text('Weekend (2x)'),
                        ),
                        DropdownMenuItem(
                          value: 'holiday',
                          child: Text('Hari Libur (3x)'),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _overtimeType = value);
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Notes
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Catatan (Opsional)',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _notesController,
                      maxLines: 3,
                      maxLength: 500,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        hintText: 'Tambahkan catatan jika diperlukan...',
                        contentPadding: EdgeInsets.all(12),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Submit Button
            ElevatedButton(
              onPressed: _isLoading ? null : _submitForm,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.cyan,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child:
                  _isLoading
                      ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation(Colors.white),
                        ),
                      )
                      : const Text(
                        'Kirim Request',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
            ),
          ],
        ),
      ),
    );
  }
}
