import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pos/services/attendance_services.dart';
import 'package:pos/utils/capitalize.dart';

class RequestShiftSwapPage extends StatefulWidget {
  const RequestShiftSwapPage({Key? key}) : super(key: key);

  @override
  State<RequestShiftSwapPage> createState() => _RequestShiftSwapPageState();
}

class _RequestShiftSwapPageState extends State<RequestShiftSwapPage> {
  final AttendanceService _service = AttendanceService();
  final TextEditingController _reasonController = TextEditingController();

  bool _isLoading = true;
  bool _isSubmitting = false;
  List<dynamic> _mySchedules = [];
  List<dynamic> _eligibleTargets = [];

  dynamic _selectedSchedule;
  dynamic _selectedTarget;

  @override
  void initState() {
    super.initState();
    _loadMySchedules();
  }

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _loadMySchedules() async {
    setState(() => _isLoading = true);

    try {
      final response = await _service.getAvailableSchedules();

      if (response['success']) {
        setState(() {
          _mySchedules = response['data'] ?? [];
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() => _isLoading = false);
      _showErrorSnackBar('Gagal memuat jadwal, periksa koneksi anda');
    }
  }

  Future<void> _loadEligibleTargets(int scheduleId) async {
    setState(() => _isLoading = true);

    try {
      final response = await _service.getEligibleTargets(scheduleId);

      if (response['success']) {
        setState(() {
          _eligibleTargets = response['data'] ?? [];
          _selectedTarget = null;
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() => _isLoading = false);
      _showErrorSnackBar('Gagal memuat target, periksa koneksi anda.');
    }
  }

  Future<void> _submitSwapRequest() async {
    if (_selectedSchedule == null || _selectedTarget == null) {
      _showErrorSnackBar('Pilih jadwal dan target terlebih dahulu');
      return;
    }

    if (_reasonController.text.trim().isEmpty) {
      _showErrorSnackBar('Alasan tidak boleh kosong');
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final response = await _service.createSwapRequest(
        requesterScheduleId: _selectedSchedule['id'],
        targetScheduleId: _selectedTarget['schedule_id'],
        targetUserId: _selectedTarget['user_id'],
        reason: _reasonController.text.trim(),
      );

      setState(() => _isSubmitting = false);

      if (response['success']) {
        _showSuccessSnackBar(
          response['message'] ?? 'Permintaan berhasil dibuat',
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      setState(() => _isSubmitting = false);
      _showErrorSnackBar('Gagal membuat permintaan: $e');
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  String _formatDate(String date) {
    try {
      final dateTime = DateTime.parse(date);
      return DateFormat('EEEE, dd MMM yyyy', 'id_ID').format(dateTime);
    } catch (e) {
      return date;
    }
  }

  String _formatTime(String time) {
    try {
      final parts = time.split(':');
      return '${parts[0]}:${parts[1]}';
    } catch (e) {
      return time;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        elevation: 0,
        title: const Text(
          'Ajukan Tukar Shift',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
        backgroundColor: Colors.cyan[600],
        foregroundColor: Colors.white,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body:
          _isLoading
              ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(color: Colors.cyan[600]),
                    const SizedBox(height: 16),
                    Text(
                      'Memuat data...',
                      style: TextStyle(color: Colors.grey[600], fontSize: 14),
                    ),
                  ],
                ),
              )
              : SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Progress Indicator
                    _buildProgressIndicator(),
                    const SizedBox(height: 32),

                    // Step 1: Select My Schedule
                    _buildStepHeader(
                      1,
                      'Pilih Jadwal Anda',
                      _selectedSchedule != null,
                    ),
                    const SizedBox(height: 16),
                    _buildMyScheduleSelector(),

                    const SizedBox(height: 32),

                    // Step 2: Select Target
                    if (_selectedSchedule != null) ...[
                      _buildStepHeader(
                        2,
                        'Pilih Rekan Tukar Shift',
                        _selectedTarget != null,
                      ),
                      const SizedBox(height: 16),
                      _buildTargetSelector(),
                      const SizedBox(height: 32),
                    ],

                    // Step 3: Reason
                    if (_selectedTarget != null) ...[
                      _buildStepHeader(
                        3,
                        'Alasan Tukar Shift',
                        _reasonController.text.isNotEmpty,
                      ),
                      const SizedBox(height: 16),
                      _buildReasonInput(),
                      const SizedBox(height: 24),

                      // Validation Info
                      _buildValidationInfo(),

                      const SizedBox(height: 32),

                      // Submit Button
                      Container(
                        width: double.infinity,
                        height: 56,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          gradient:
                              _isSubmitting
                                  ? LinearGradient(
                                    colors: [
                                      Colors.grey[400]!,
                                      Colors.grey[400]!,
                                    ],
                                  )
                                  : LinearGradient(
                                    colors: [
                                      Colors.cyan[600]!,
                                      Colors.cyan[500]!,
                                    ],
                                  ),
                          boxShadow:
                              _isSubmitting
                                  ? []
                                  : [
                                    BoxShadow(
                                      color: Colors.cyan.withOpacity(0.4),
                                      blurRadius: 12,
                                      offset: const Offset(0, 6),
                                    ),
                                  ],
                        ),
                        child: ElevatedButton(
                          onPressed: _isSubmitting ? null : _submitSwapRequest,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child:
                              _isSubmitting
                                  ? const SizedBox(
                                    height: 24,
                                    width: 24,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 3,
                                    ),
                                  )
                                  : Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Icon(
                                        Icons.send_rounded,
                                        color: Colors.white,
                                      ),
                                      const SizedBox(width: 8),
                                      const Text(
                                        'Ajukan Permintaan',
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                                    ],
                                  ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
    );
  }

  Widget _buildProgressIndicator() {
    int currentStep = 0;
    if (_selectedSchedule != null) currentStep = 1;
    if (_selectedTarget != null) currentStep = 2;
    if (_reasonController.text.isNotEmpty && _selectedTarget != null)
      currentStep = 3;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.cyan[600]!, Colors.cyan[400]!],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.cyan.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.swap_horiz_rounded,
              color: Colors.white,
              size: 32,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Ajukan Tukar Shift',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Langkah $currentStep dari 3',
                  style: const TextStyle(fontSize: 14, color: Colors.white70),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '$currentStep/3',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.cyan[600],
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepHeader(int step, String title, bool isComplete) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            gradient:
                isComplete
                    ? LinearGradient(
                      colors: [Colors.green[600]!, Colors.green[500]!],
                    )
                    : LinearGradient(
                      colors: [Colors.cyan[600]!, Colors.cyan[400]!],
                    ),
            shape: BoxShape.circle,
          ),
          child: Center(
            child:
                isComplete
                    ? const Icon(
                      Icons.check_rounded,
                      color: Colors.white,
                      size: 24,
                    )
                    : Text(
                      step.toString(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1F2937),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMyScheduleSelector() {
    if (_mySchedules.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(
              Icons.calendar_today_rounded,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'Tidak ada jadwal yang tersedia',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.grey[700],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Tidak ada jadwal yang dapat ditukar saat ini',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[500]),
            ),
          ],
        ),
      );
    }

    return Column(
      children:
          _mySchedules.map((schedule) {
            final isSelected = _selectedSchedule?['id'] == schedule['id'];

            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isSelected ? Colors.cyan[600]! : Colors.grey[300]!,
                  width: isSelected ? 2 : 1,
                ),
                boxShadow:
                    isSelected
                        ? [
                          BoxShadow(
                            color: Colors.cyan.withOpacity(0.2),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ]
                        : [],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () {
                    setState(() {
                      _selectedSchedule = schedule;
                      _eligibleTargets = [];
                      _selectedTarget = null;
                    });
                    _loadEligibleTargets(schedule['id']);
                  },
                  borderRadius: BorderRadius.circular(16),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color:
                                  isSelected
                                      ? Colors.cyan[600]!
                                      : Colors.grey[400]!,
                              width: 2,
                            ),
                            color:
                                isSelected
                                    ? Colors.cyan[600]
                                    : Colors.transparent,
                          ),
                          child:
                              isSelected
                                  ? const Icon(
                                    Icons.check,
                                    color: Colors.white,
                                    size: 16,
                                  )
                                  : null,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _formatDate(schedule['shift_date']),
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color:
                                      isSelected
                                          ? Colors.cyan[900]
                                          : const Color(0xFF1F2937),
                                ),
                              ),
                              const SizedBox(height: 8),
                              _buildScheduleInfoRow(
                                Icons.access_time_rounded,
                                '${_formatTime(schedule['planned_start'])} - ${_formatTime(schedule['planned_end'])}',
                              ),
                              const SizedBox(height: 6),
                              _buildScheduleInfoRow(
                                Icons.store_rounded,
                                schedule['outlet']['outlet_name'],
                              ),
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.cyan[100],
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  schedule['role_at_shift'],
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.cyan[900],
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
    );
  }

  Widget _buildScheduleInfoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey[600]),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            style: TextStyle(color: Colors.grey[700], fontSize: 14),
          ),
        ),
      ],
    );
  }

  Widget _buildTargetSelector() {
    if (_eligibleTargets.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(
              Icons.person_search_rounded,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'Tidak ada rekan tersedia',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.grey[700],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Tidak ada rekan yang tersedia\nuntuk tanggal ini',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[500]),
            ),
          ],
        ),
      );
    }

    return Column(
      children:
          _eligibleTargets.map((target) {
            final isSelected = _selectedTarget?['user_id'] == target['user_id'];
            final validation = target['validation'];

            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isSelected ? Colors.green[600]! : Colors.grey[300]!,
                  width: isSelected ? 2 : 1,
                ),
                boxShadow:
                    isSelected
                        ? [
                          BoxShadow(
                            color: Colors.green.withOpacity(0.2),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ]
                        : [],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => setState(() => _selectedTarget = target),
                  borderRadius: BorderRadius.circular(16),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color:
                                  isSelected
                                      ? Colors.green[600]!
                                      : Colors.grey[400]!,
                              width: 2,
                            ),
                            color:
                                isSelected
                                    ? Colors.green[600]
                                    : Colors.transparent,
                          ),
                          child:
                              isSelected
                                  ? const Icon(
                                    Icons.check,
                                    color: Colors.white,
                                    size: 16,
                                  )
                                  : null,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          Colors.green[600]!,
                                          Colors.green[400]!,
                                        ],
                                      ),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Center(
                                      child: Text(
                                        target['user_name']
                                            .toString()[0]
                                            .toUpperCase(),
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 18,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      target['user_name']
                                          .toString()
                                          .capitalize(),
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                        color:
                                            isSelected
                                                ? Colors.green[900]
                                                : const Color(0xFF1F2937),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              _buildScheduleInfoRow(
                                Icons.access_time_rounded,
                                '${_formatTime(target['planned_start'])} - ${_formatTime(target['planned_end'])}',
                              ),
                              const SizedBox(height: 6),
                              _buildScheduleInfoRow(
                                Icons.store_rounded,
                                target['outlet_name'],
                              ),
                              const SizedBox(height: 12),
                              Wrap(
                                spacing: 8,
                                children: [
                                  _buildValidationChip(
                                    'Outlet',
                                    validation['same_outlet'],
                                  ),
                                  _buildValidationChip(
                                    'Role',
                                    validation['same_role'],
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
    );
  }

  Widget _buildValidationChip(String label, bool isValid) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: isValid ? Colors.green[50] : Colors.orange[50],
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: isValid ? Colors.green[300]! : Colors.orange[300]!,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isValid ? Icons.check_circle_rounded : Icons.warning_rounded,
            size: 14,
            color: isValid ? Colors.green[700] : Colors.orange[700],
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: isValid ? Colors.green[900] : Colors.orange[900],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReasonInput() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.cyan[50],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.message_rounded,
                  color: Colors.cyan[600],
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'Jelaskan Alasan Anda',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _reasonController,
            maxLines: 5,
            maxLength: 500,
            style: const TextStyle(fontSize: 14),
            decoration: InputDecoration(
              hintText: 'Contoh: Saya memiliki keperluan keluarga mendesak...',
              hintStyle: TextStyle(color: Colors.grey[400]),
              filled: true,
              fillColor: Colors.grey[50],
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey[300]!),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey[300]!),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.cyan[600]!, width: 2),
              ),
              contentPadding: const EdgeInsets.all(16),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildValidationInfo() {
    if (_selectedTarget == null) return const SizedBox.shrink();

    final validation = _selectedTarget!['validation'];
    final sameOutlet = validation['same_outlet'];
    final sameRole = validation['same_role'];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.cyan[200]!),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.cyan[50],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.info_outline_rounded,
                  color: Colors.cyan[600],
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'Informasi Validasi',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildValidationRow(
            'Outlet sama',
            sameOutlet,
            sameOutlet ? 'Memenuhi syarat' : 'Perlu persetujuan manager',
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Divider(height: 1, color: Colors.grey[300]),
          ),
          _buildValidationRow(
            'Role sama',
            sameRole,
            sameRole ? 'Memenuhi syarat' : 'Perlu persetujuan manager',
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Divider(height: 1, color: Colors.grey[300]),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.schedule_rounded, size: 18, color: Colors.blue[600]),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Validasi waktu istirahat akan diperiksa otomatis oleh sistem',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                    fontStyle: FontStyle.italic,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildValidationRow(String label, bool isValid, String description) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: (isValid ? Colors.green : Colors.orange).withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(
            isValid ? Icons.check_circle_rounded : Icons.warning_rounded,
            color: isValid ? Colors.green : Colors.orange,
            size: 20,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                description,
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
