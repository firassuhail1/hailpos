import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class PeriodSelector extends StatefulWidget {
  final String currentPeriod;
  final Function(String period, {String? start, String? end}) onPeriodChanged;

  const PeriodSelector({
    Key? key,
    required this.currentPeriod,
    required this.onPeriodChanged,
  }) : super(key: key);

  @override
  State<PeriodSelector> createState() => _PeriodSelectorState();
}

class _PeriodSelectorState extends State<PeriodSelector> {
  static const Color primaryColor = Color(0xFF00BCD4);

  final List<PeriodOption> _periods = [
    PeriodOption('today', 'Hari Ini', Icons.today),
    PeriodOption('yesterday', 'Kemarin', Icons.last_page),
    PeriodOption('this_week', 'Minggu Ini', Icons.date_range),
    PeriodOption('last_week', 'Minggu Lalu', Icons.calendar_view_week),
    PeriodOption('this_month', 'Bulan Ini', Icons.calendar_today),
    PeriodOption('last_month', 'Bulan Lalu', Icons.calendar_month),
    PeriodOption('custom', 'Custom', Icons.date_range_outlined),
  ];

  String? _customStartDate;
  String? _customEndDate;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: _buildContainerDecoration(),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          const SizedBox(height: 12),
          _buildDropdown(),
          if (_shouldShowCustomDateRange()) ...[
            const SizedBox(height: 12),
            _buildCustomDateRangeDisplay(),
          ],
        ],
      ),
    );
  }

  // ==================== BUILD METHODS ====================

  BoxDecoration _buildContainerDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.05),
          blurRadius: 10,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Icon(Icons.calendar_month, color: primaryColor, size: 20),
        const SizedBox(width: 8),
        Text(
          'Periode Laporan',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.grey[800],
          ),
        ),
      ],
    );
  }

  Widget _buildDropdown() {
    final selectedPeriod = _periods.firstWhere(
      (p) => p.value == widget.currentPeriod,
      orElse: () => _periods[0],
    );

    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: primaryColor.withOpacity(0.3), width: 1.5),
        borderRadius: BorderRadius.circular(10),
        color: Colors.white,
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          isExpanded: true,
          value: selectedPeriod.value,
          icon: Icon(Icons.keyboard_arrow_down, color: primaryColor),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          borderRadius: BorderRadius.circular(10),
          dropdownColor: Colors.white,
          elevation: 8,
          style: const TextStyle(
            fontSize: 14,
            color: Colors.black87,
            fontWeight: FontWeight.w500,
          ),
          selectedItemBuilder: (BuildContext context) {
            return _periods.map<Widget>((PeriodOption period) {
              return Row(
                children: [
                  Icon(period.icon, size: 20, color: primaryColor),
                  const SizedBox(width: 12),
                  Text(
                    period.label,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                ],
              );
            }).toList();
          },
          items:
              _periods.map((PeriodOption period) {
                final isSelected = widget.currentPeriod == period.value;

                return DropdownMenuItem<String>(
                  value: period.value,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 8,
                      horizontal: 12,
                    ),
                    decoration: BoxDecoration(
                      color:
                          isSelected
                              ? primaryColor.withOpacity(0.1)
                              : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color:
                                isSelected
                                    ? primaryColor.withOpacity(0.15)
                                    : Colors.grey[100],
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            period.icon,
                            size: 20,
                            color: isSelected ? primaryColor : Colors.grey[700],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            period.label,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight:
                                  isSelected
                                      ? FontWeight.w600
                                      : FontWeight.normal,
                              color: isSelected ? primaryColor : Colors.black87,
                            ),
                          ),
                        ),
                        if (isSelected)
                          Icon(
                            Icons.check_circle,
                            size: 20,
                            color: primaryColor,
                          ),
                      ],
                    ),
                  ),
                );
              }).toList(),
          onChanged: (String? newValue) {
            if (newValue != null) {
              _handlePeriodSelection(
                _periods.firstWhere((p) => p.value == newValue),
              );
            }
          },
        ),
      ),
    );
  }

  Widget _buildCustomDateRangeDisplay() {
    return _CustomDateRangeCard(
      startDate: _customStartDate!,
      endDate: _customEndDate!,
      onEdit: () => _showCustomDatePicker(context),
    );
  }

  // ==================== HELPER METHODS ====================

  bool _shouldShowCustomDateRange() {
    return widget.currentPeriod == 'custom' &&
        _customStartDate != null &&
        _customEndDate != null;
  }

  void _handlePeriodSelection(PeriodOption period) {
    if (period.value == 'custom') {
      _showCustomDatePicker(context);
    } else {
      widget.onPeriodChanged(period.value);
    }
  }

  Future<void> _showCustomDatePicker(BuildContext context) async {
    final result = await showDialog<Map<String, DateTime>>(
      context: context,
      builder:
          (context) => _CustomDatePickerDialog(
            initialStartDate:
                _customStartDate != null
                    ? DateTime.parse(_customStartDate!)
                    : null,
            initialEndDate:
                _customEndDate != null ? DateTime.parse(_customEndDate!) : null,
          ),
    );

    if (result != null && mounted) {
      setState(() {
        _customStartDate = result['start']!.toIso8601String().split('T')[0];
        _customEndDate = result['end']!.toIso8601String().split('T')[0];
      });
      widget.onPeriodChanged(
        'custom',
        start: _customStartDate,
        end: _customEndDate,
      );
    }
  }
}

// ============================================
// HELPER CLASSES
// ============================================

class PeriodOption {
  final String value;
  final String label;
  final IconData icon;

  PeriodOption(this.value, this.label, this.icon);
}

// ============================================
// WIDGET COMPONENTS
// ============================================

class _CustomDateRangeCard extends StatelessWidget {
  final String startDate;
  final String endDate;
  final VoidCallback onEdit;

  const _CustomDateRangeCard({
    required this.startDate,
    required this.endDate,
    required this.onEdit,
  });

  static const Color primaryColor = Color(0xFF00BCD4);

  String _formatDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('dd MMM yyyy', 'id_ID').format(date);
    } catch (e) {
      return dateStr;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            primaryColor.withOpacity(0.1),
            primaryColor.withOpacity(0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: primaryColor.withOpacity(0.3), width: 1.5),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: primaryColor.withOpacity(0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(Icons.date_range, color: primaryColor, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Periode Custom',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${_formatDate(startDate)} - ${_formatDate(endDate)}',
                  style: const TextStyle(
                    color: primaryColor,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.edit_outlined, size: 20),
            onPressed: onEdit,
            color: primaryColor,
            padding: const EdgeInsets.all(8),
            constraints: const BoxConstraints(),
            tooltip: 'Edit tanggal',
            style: IconButton.styleFrom(
              backgroundColor: primaryColor.withOpacity(0.1),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================
// CUSTOM DATE PICKER DIALOG
// ============================================

class _CustomDatePickerDialog extends StatefulWidget {
  final DateTime? initialStartDate;
  final DateTime? initialEndDate;

  const _CustomDatePickerDialog({this.initialStartDate, this.initialEndDate});

  @override
  State<_CustomDatePickerDialog> createState() =>
      _CustomDatePickerDialogState();
}

class _CustomDatePickerDialogState extends State<_CustomDatePickerDialog> {
  static const Color primaryColor = Color(0xFF00BCD4);

  DateTime? _startDate;
  DateTime? _endDate;

  @override
  void initState() {
    super.initState();
    _startDate = widget.initialStartDate;
    _endDate = widget.initialEndDate;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: _buildDialogTitle(),
      content: _buildDialogContent(),
      actions: _buildDialogActions(),
    );
  }

  Widget _buildDialogTitle() {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: primaryColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(Icons.date_range, color: primaryColor, size: 24),
        ),
        const SizedBox(width: 12),
        const Text('Pilih Periode Custom', style: TextStyle(fontSize: 18)),
      ],
    );
  }

  Widget _buildDialogContent() {
    return SingleChildScrollView(
      child: SizedBox(
        width: MediaQuery.of(context).size.width * 0.8,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _DatePickerField(
              label: 'Tanggal Mulai',
              selectedDate: _startDate,
              onDateSelected: (date) {
                setState(() {
                  _startDate = date;
                  if (_endDate != null && _endDate!.isBefore(date)) {
                    _endDate = null;
                  }
                });
              },
              firstDate: DateTime(2020),
              lastDate: DateTime.now(),
            ),
            const SizedBox(height: 16),
            _DatePickerField(
              label: 'Tanggal Akhir',
              selectedDate: _endDate,
              onDateSelected: (date) {
                setState(() {
                  _endDate = date;
                });
              },
              firstDate: _startDate ?? DateTime(2020),
              lastDate: DateTime.now(),
              enabled: _startDate != null,
            ),
            const SizedBox(height: 16),
            _QuickSelectSection(
              onQuickSelect: (start, end) {
                setState(() {
                  _startDate = start;
                  _endDate = end;
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildDialogActions() {
    return [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text('Batal', style: TextStyle(color: Colors.grey[700])),
      ),
      ElevatedButton(
        onPressed:
            _canSubmit()
                ? () {
                  Navigator.pop(context, {
                    'start': _startDate!,
                    'end': _endDate!,
                  });
                }
                : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          disabledBackgroundColor: Colors.grey[300],
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        ),
        child: const Text('Terapkan', style: TextStyle(color: Colors.white)),
      ),
    ];
  }

  bool _canSubmit() => _startDate != null && _endDate != null;
}

// ============================================
// DATE PICKER FIELD COMPONENT
// ============================================

class _DatePickerField extends StatelessWidget {
  final String label;
  final DateTime? selectedDate;
  final Function(DateTime) onDateSelected;
  final DateTime firstDate;
  final DateTime lastDate;
  final bool enabled;

  const _DatePickerField({
    required this.label,
    required this.selectedDate,
    required this.onDateSelected,
    required this.firstDate,
    required this.lastDate,
    this.enabled = true,
  });

  static const Color primaryColor = Color(0xFF00BCD4);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: enabled ? () => _selectDate(context) : null,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey[300]!),
              borderRadius: BorderRadius.circular(8),
              color: enabled ? Colors.white : Colors.grey[100],
            ),
            child: Row(
              children: [
                Icon(
                  Icons.calendar_today,
                  size: 20,
                  color: enabled ? primaryColor : Colors.grey,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _getDisplayText(),
                    style: TextStyle(
                      color:
                          selectedDate != null ? Colors.black87 : Colors.grey,
                      fontSize: 14,
                    ),
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios,
                  size: 14,
                  color: enabled ? Colors.grey[400] : Colors.grey[300],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  String _getDisplayText() {
    if (selectedDate != null) {
      return DateFormat('dd MMMM yyyy', 'id_ID').format(selectedDate!);
    }
    if (!enabled) {
      return 'Pilih tanggal mulai dulu';
    }
    return 'Pilih $label';
  }

  Future<void> _selectDate(BuildContext context) async {
    // Clamp initialDate agar tidak melebihi lastDate maupun kurang dari firstDate
    final clampedInitial =
        selectedDate != null
            ? (selectedDate!.isAfter(lastDate)
                ? lastDate
                : (selectedDate!.isBefore(firstDate)
                    ? firstDate
                    : selectedDate!))
            : (DateTime.now().isAfter(lastDate)
                ? lastDate
                : (DateTime.now().isBefore(firstDate)
                    ? firstDate
                    : DateTime.now()));

    final picked = await showDatePicker(
      context: context,
      initialDate: clampedInitial, // ✅ sudah di-clamp
      firstDate: firstDate,
      lastDate: lastDate,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: primaryColor,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      onDateSelected(picked);
    }
  }
}

// ============================================
// QUICK SELECT SECTION
// ============================================

class _QuickSelectSection extends StatelessWidget {
  final Function(DateTime start, DateTime end) onQuickSelect;

  const _QuickSelectSection({required this.onQuickSelect});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Pilih Cepat',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _QuickSelectButton(
              label: 'Hari Ini',
              onPressed: () {
                final now = DateTime.now();
                onQuickSelect(now, now);
              },
            ),
            _QuickSelectButton(
              label: '7 Hari',
              onPressed: () {
                final end = DateTime.now();
                final start = end.subtract(const Duration(days: 6));
                onQuickSelect(start, end);
              },
            ),
            _QuickSelectButton(
              label: '30 Hari',
              onPressed: () {
                final end = DateTime.now();
                final start = end.subtract(const Duration(days: 29));
                onQuickSelect(start, end);
              },
            ),
            _QuickSelectButton(
              label: 'Bulan Ini',
              onPressed: () {
                final now = DateTime.now();
                final start = DateTime(now.year, now.month, 1);
                onQuickSelect(start, DateTime.now());
              },
            ),
            _QuickSelectButton(
              label: 'Tahun Ini',
              onPressed: () {
                final now = DateTime.now();
                final startOfYear = DateTime(now.year, 1, 1);
                onQuickSelect(startOfYear, DateTime.now());
              },
            ),
            _QuickSelectButton(
              label: 'Tahun Lalu',
              onPressed: () {
                final now = DateTime.now();
                final lastYear = now.year - 1;
                final startOfLastYear = DateTime(lastYear, 1, 1);
                final endOfLastYear = DateTime(lastYear, 12, 31);
                onQuickSelect(startOfLastYear, endOfLastYear);
              },
            ),
          ],
        ),
      ],
    );
  }
}

class _QuickSelectButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;

  const _QuickSelectButton({required this.label, required this.onPressed});

  static const Color primaryColor = Color(0xFF00BCD4);

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        side: const BorderSide(color: primaryColor),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 12,
          color: primaryColor,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
