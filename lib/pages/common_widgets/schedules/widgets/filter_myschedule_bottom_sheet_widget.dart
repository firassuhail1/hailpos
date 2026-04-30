import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ScheduleFilterBottomSheet extends StatefulWidget {
  final String? initialStatus;
  final DateTime? initialStartDate;
  final DateTime? initialEndDate;

  const ScheduleFilterBottomSheet({
    Key? key,
    this.initialStatus,
    this.initialStartDate,
    this.initialEndDate,
  }) : super(key: key);

  @override
  State<ScheduleFilterBottomSheet> createState() =>
      _ScheduleFilterBottomSheetState();
}

class _ScheduleFilterBottomSheetState extends State<ScheduleFilterBottomSheet> {
  String? _selectedStatus;
  DateTime? _startDate;
  DateTime? _endDate;
  String _filterMode = 'week'; // 'week', 'month', 'custom'

  @override
  void initState() {
    super.initState();
    _selectedStatus = widget.initialStatus;
    _startDate = widget.initialStartDate;
    _endDate = widget.initialEndDate;
  }

  void _selectQuickFilter(String mode) {
    setState(() {
      _filterMode = mode;
      final now = DateTime.now();

      switch (mode) {
        case 'today':
          _startDate = now;
          _endDate = now;
          break;
        case 'week':
          _startDate = now.subtract(Duration(days: now.weekday - 1));
          _endDate = _startDate!.add(const Duration(days: 6));
          break;
        case 'month':
          _startDate = DateTime(now.year, now.month, 1);
          _endDate = DateTime(now.year, now.month + 1, 0);
          break;
        case 'custom':
          // Keep current dates or set to null
          break;
      }
    });
  }

  Future<void> _pickCustomDateRange() async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      initialDateRange:
          _startDate != null && _endDate != null
              ? DateTimeRange(start: _startDate!, end: _endDate!)
              : null,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: Colors.blue,
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _filterMode = 'custom';
        _startDate = picked.start;
        _endDate = picked.end;
      });
    }
  }

  void _applyFilter() {
    Navigator.pop(context, {
      'status': _selectedStatus,
      'start_date': _startDate,
      'end_date': _endDate,
      'filter_mode': _filterMode,
    });
  }

  void _resetFilter() {
    setState(() {
      _selectedStatus = null;
      _filterMode = 'week';
      final now = DateTime.now();
      _startDate = now.subtract(Duration(days: now.weekday - 1));
      _endDate = _startDate!.add(const Duration(days: 6));
    });
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '-';
    return DateFormat('dd MMM yyyy', 'id_ID').format(date);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle Bar
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Header
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Filter Jadwal',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                TextButton(onPressed: _resetFilter, child: const Text('Reset')),
              ],
            ),
          ),

          const Divider(height: 1),

          // Content
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Status Filter
                  const Text(
                    'Status Jadwal',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _buildStatusChip('Semua', null, Icons.all_inclusive),
                      _buildStatusChip('Planned', 'planned', Icons.schedule),
                      _buildStatusChip(
                        'Completed',
                        'completed',
                        Icons.check_circle,
                      ),
                      _buildStatusChip('Canceled', 'canceled', Icons.cancel),
                      _buildStatusChip('Absent', 'absent', Icons.warning),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Date Range Filter
                  const Text(
                    'Rentang Tanggal',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),

                  // Quick Date Filters
                  Row(
                    children: [
                      Expanded(
                        child: _buildQuickDateButton(
                          'Hari Ini',
                          'today',
                          Icons.today,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildQuickDateButton(
                          'Minggu Ini',
                          'week',
                          Icons.date_range,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildQuickDateButton(
                          'Bulan Ini',
                          'month',
                          Icons.calendar_month,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // Custom Date Range
                  InkWell(
                    onTap: _pickCustomDateRange,
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color:
                            _filterMode == 'custom'
                                ? Colors.blue.shade50
                                : Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color:
                              _filterMode == 'custom'
                                  ? Colors.blue
                                  : Colors.grey.shade300,
                          width: _filterMode == 'custom' ? 2 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.edit_calendar,
                            color:
                                _filterMode == 'custom'
                                    ? Colors.blue
                                    : Colors.grey.shade600,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Pilih Tanggal Custom',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color:
                                        _filterMode == 'custom'
                                            ? Colors.blue.shade900
                                            : Colors.black87,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _filterMode == 'custom' && _startDate != null
                                      ? '${_formatDate(_startDate)} - ${_formatDate(_endDate)}'
                                      : 'Tap untuk memilih rentang tanggal',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            Icons.chevron_right,
                            color: Colors.grey.shade400,
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Selected Date Range Display
                  if (_startDate != null && _endDate != null)
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.blue.shade200),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.info_outline,
                            size: 18,
                            color: Colors.blue.shade700,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Rentang Terpilih:',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Colors.blue.shade700,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${_formatDate(_startDate)} - ${_formatDate(_endDate)}',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Colors.blue.shade900,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),

          // Bottom Actions
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.shade300,
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Batal'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed: _applyFilter,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Terapkan Filter',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusChip(String label, String? value, IconData icon) {
    final isSelected = _selectedStatus == value;

    return FilterChip(
      selected: isSelected,
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [Icon(icon, size: 16), const SizedBox(width: 6), Text(label)],
      ),
      onSelected: (selected) {
        setState(() {
          _selectedStatus = selected ? value : null;
        });
      },
      selectedColor: Colors.blue.shade100,
      checkmarkColor: Colors.blue.shade900,
      backgroundColor: Colors.grey.shade100,
      side: BorderSide(
        color: isSelected ? Colors.blue : Colors.grey.shade300,
        width: isSelected ? 2 : 1,
      ),
    );
  }

  Widget _buildQuickDateButton(String label, String mode, IconData icon) {
    final isSelected = _filterMode == mode;

    return OutlinedButton(
      onPressed: () => _selectQuickFilter(mode),
      style: OutlinedButton.styleFrom(
        backgroundColor: isSelected ? Colors.blue.shade50 : Colors.white,
        foregroundColor: isSelected ? Colors.blue.shade900 : Colors.black87,
        side: BorderSide(
          color: isSelected ? Colors.blue : Colors.grey.shade300,
          width: isSelected ? 2 : 1,
        ),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 20),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(fontSize: 11),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
