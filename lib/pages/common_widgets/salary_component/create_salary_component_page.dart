import 'package:flutter/material.dart';
import 'package:pos/controller/salary_component_controller.dart';
import 'package:pos/services/services.dart';
import 'package:provider/provider.dart';

class CreateSalaryComponentPage extends StatefulWidget {
  const CreateSalaryComponentPage({super.key});

  @override
  State<CreateSalaryComponentPage> createState() =>
      _CreateSalaryComponentPageState();
}

class _CreateSalaryComponentPageState extends State<CreateSalaryComponentPage> {
  final MainServices _mainServices = MainServices();
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _amountController = TextEditingController();
  final _notesController = TextEditingController();

  String _type = 'allowance';
  String? _selectedComponentCode;
  String _applicableTo = 'all';
  bool _isActive = true;
  bool _isTaxable = true;
  bool _isSubmitting = false;

  Map<String, dynamic>? _templates;

  @override
  void initState() {
    super.initState();
    _loadTemplates();
  }

  Future<void> _loadTemplates() async {
    final controller = Provider.of<SalaryComponentController>(
      context,
      listen: false,
    );
    await controller.loadTemplates();
    setState(() {
      _templates = controller.templates;
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Salary Component')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildInfoCard(),
            const SizedBox(height: 16),
            _buildTypeSelector(),
            const SizedBox(height: 16),
            _buildTemplateSelector(),
            const SizedBox(height: 16),
            _buildNameField(),
            const SizedBox(height: 16),
            _buildAmountField(),
            const SizedBox(height: 16),
            _buildApplicableToSelector(),
            const SizedBox(height: 16),
            _buildSwitches(),
            const SizedBox(height: 16),
            _buildNotesField(),
            const SizedBox(height: 24),
            _buildSubmitButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard() {
    return Card(
      color: Colors.blue[50],
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(Icons.info_outline, color: Colors.blue[700]),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Salary component akan ditambahkan ke perhitungan gaji bulanan Anda.',
                style: TextStyle(fontSize: 13, color: Colors.blue[900]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTypeSelector() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Tipe Component',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.grey[700],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildTypeOption(
                    'allowance',
                    'Allowance',
                    'Tunjangan/Tambahan',
                    Icons.add_circle,
                    Colors.green,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildTypeOption(
                    'deduction',
                    'Deduction',
                    'Potongan',
                    Icons.remove_circle,
                    Colors.red,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTypeOption(
    String value,
    String title,
    String subtitle,
    IconData icon,
    Color color,
  ) {
    final isSelected = _type == value;

    return InkWell(
      onTap: () {
        setState(() {
          _type = value;
          _selectedComponentCode = null;
          _nameController.clear();
        });
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.1) : Colors.grey[100],
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? color : Colors.grey[300]!,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(icon, color: isSelected ? color : Colors.grey, size: 32),
            const SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: isSelected ? color : Colors.grey[700],
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: TextStyle(fontSize: 11, color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTemplateSelector() {
    if (_templates == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final templateList =
        _type == 'allowance'
            ? _templates!['allowances'] as List<dynamic>
            : _templates!['deductions'] as List<dynamic>;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Pilih Template (Opsional)',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.grey[700],
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children:
                  templateList.map<Widget>((template) {
                    final code = template['code'] as String;
                    final name = template['name'] as String;
                    final isSelected = _selectedComponentCode == code;

                    return FilterChip(
                      selected: isSelected,
                      label: Text(name),
                      onSelected: (selected) {
                        setState(() {
                          if (selected) {
                            _selectedComponentCode = code;
                            _nameController.text = name;
                            _isTaxable = template['is_taxable'] ?? true;
                          } else {
                            _selectedComponentCode = null;
                            _nameController.clear();
                          }
                        });
                      },
                      backgroundColor: Colors.grey[200],
                      selectedColor:
                          _type == 'allowance'
                              ? Colors.green[100]
                              : Colors.red[100],
                      checkmarkColor:
                          _type == 'allowance' ? Colors.green : Colors.red,
                    );
                  }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNameField() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Nama Component *',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.grey[700],
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _nameController,
              decoration: InputDecoration(
                hintText: 'Contoh: Tunjangan Transport',
                prefixIcon: const Icon(Icons.label),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                filled: true,
                fillColor: Colors.grey[50],
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Nama component harus diisi';
                }
                return null;
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAmountField() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Jumlah *',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.grey[700],
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                hintText: '0',
                prefixIcon: const Icon(Icons.payments),
                prefixText: 'Rp ',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                filled: true,
                fillColor: Colors.grey[50],
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Jumlah harus diisi';
                }
                final amount = double.tryParse(value);
                if (amount == null || amount <= 0) {
                  return 'Jumlah harus lebih dari 0';
                }
                return null;
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildApplicableToSelector() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Berlaku Untuk',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.grey[700],
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _applicableTo,
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                filled: true,
                fillColor: Colors.grey[50],
                prefixIcon: const Icon(Icons.people),
              ),
              items: const [
                DropdownMenuItem(value: 'all', child: Text('Semua Tipe Gaji')),
                DropdownMenuItem(value: 'monthly', child: Text('Bulanan Only')),
                DropdownMenuItem(value: 'hourly', child: Text('Hourly Only')),
                DropdownMenuItem(value: 'daily', child: Text('Daily Only')),
              ],
              onChanged: (value) {
                setState(() => _applicableTo = value!);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSwitches() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Pengaturan',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.grey[700],
              ),
            ),
            const SizedBox(height: 12),
            SwitchListTile(
              title: const Text('Active'),
              subtitle: const Text(
                'Component akan digunakan dalam perhitungan',
              ),
              value: _isActive,
              onChanged: (value) {
                setState(() => _isActive = value);
              },
              contentPadding: EdgeInsets.zero,
            ),
            const Divider(),
            SwitchListTile(
              title: const Text('Taxable'),
              subtitle: const Text('Termasuk dalam perhitungan pajak'),
              value: _isTaxable,
              onChanged: (value) {
                setState(() => _isTaxable = value);
              },
              contentPadding: EdgeInsets.zero,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotesField() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Catatan (Opsional)',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.grey[700],
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _notesController,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'Keterangan tambahan...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                filled: true,
                fillColor: Colors.grey[50],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubmitButton() {
    return ElevatedButton(
      onPressed: _isSubmitting ? null : _submitComponent,
      style: ElevatedButton.styleFrom(
        backgroundColor:
            _type == 'allowance' ? Colors.green[700] : Colors.red[700],
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      child:
          _isSubmitting
              ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
              : const Text(
                'Save Component',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
    );
  }

  Future<void> _submitComponent() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedComponentCode == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pilih template component terlebih dahulu'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    final user = await _mainServices.getUser();
    final outlet = await _mainServices.getOutlet();

    if (user == null || outlet == null) {
      setState(() => _isSubmitting = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('User or outlet data not found'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    final amount = double.parse(_amountController.text);

    final controller = Provider.of<SalaryComponentController>(
      context,
      listen: false,
    );
    final success = await controller.createComponent(
      userId: user.id,
      outletId: outlet.id,
      type: _type,
      componentName: _nameController.text,
      componentCode: _selectedComponentCode!,
      amount: amount,
      applicableTo: _applicableTo,
      isActive: _isActive,
      isTaxable: _isTaxable,
      notes: _notesController.text.isNotEmpty ? _notesController.text : null,
    );

    setState(() => _isSubmitting = false);

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Component berhasil ditambahkan!'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(controller.error ?? 'Gagal menambahkan component'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}
