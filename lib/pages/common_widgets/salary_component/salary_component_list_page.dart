import 'package:flutter/material.dart';
import 'package:pos/controller/salary_component_controller.dart';
import 'package:pos/models/SalaryComponent.dart';
import 'package:pos/pages/common_widgets/salary_component/create_salary_component_page.dart';
import 'package:pos/services/services.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

class SalaryComponentListPage extends StatefulWidget {
  const SalaryComponentListPage({super.key});

  @override
  State<SalaryComponentListPage> createState() =>
      _SalaryComponentListPageState();
}

class _SalaryComponentListPageState extends State<SalaryComponentListPage> {
  final MainServices _mainServices = MainServices();

  @override
  void initState() {
    super.initState();
    _loadComponents();
  }

  Future<void> _loadComponents() async {
    final user = await _mainServices.getUser();
    if (user != null) {
      final controller = Provider.of<SalaryComponentController>(
        context,
        listen: false,
      );
      await controller.loadByUser(user.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Salary Components')),
      body: Consumer<SalaryComponentController>(
        builder: (context, controller, child) {
          if (controller.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (controller.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 48, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(
                    controller.error!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.red),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _loadComponents,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: _loadComponents,
            color: Colors.cyan,
            backgroundColor: Colors.white, // Background spinner
            strokeWidth: 3.0,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildSummaryCard(controller),
                const SizedBox(height: 16),
                _buildAllowancesSection(controller),
                const SizedBox(height: 16),
                _buildDeductionsSection(controller),
                const SizedBox(height: 80),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const CreateSalaryComponentPage(),
            ),
          ).then((_) => _loadComponents());
        },
        icon: const Icon(Icons.add),
        label: const Text('Add Component'),
      ),
    );
  }

  Widget _buildSummaryCard(SalaryComponentController controller) {
    final currencyFormat = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.blue[700]!, Colors.blue[500]!],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text(
              'Total Summary',
              style: TextStyle(color: Colors.white70, fontSize: 14),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: _buildSummaryItem(
                    'Tunjangan',
                    currencyFormat.format(controller.totalAllowances),
                    Icons.add_circle,
                    Colors.green[300]!,
                  ),
                ),
                Container(width: 1, height: 40, color: Colors.white30),
                Expanded(
                  child: _buildSummaryItem(
                    'Potongan',
                    currencyFormat.format(controller.totalDeductions),
                    Icons.remove_circle,
                    Colors.red[300]!,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryItem(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Column(
      children: [
        Icon(icon, color: color, size: 28),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 12),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildAllowancesSection(SalaryComponentController controller) {
    if (controller.allowances.isEmpty) {
      return _buildEmptySection(
        'Tunjangan',
        'Belum ada tunjangan',
        Icons.add_circle_outline,
        Colors.green,
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.add_circle, color: Colors.green[700], size: 24),
                const SizedBox(width: 8),
                const Text(
                  'Allowances (Tunjangan)',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const Divider(height: 24),
            ...controller.allowances.map(
              (component) => _buildComponentItem(component, true),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDeductionsSection(SalaryComponentController controller) {
    if (controller.deductions.isEmpty) {
      return _buildEmptySection(
        'Potongan',
        'Belum ada potongan',
        Icons.remove_circle_outline,
        Colors.red,
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.remove_circle, color: Colors.red[700], size: 24),
                const SizedBox(width: 8),
                const Text(
                  'Deductions (Potongan)',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const Divider(height: 24),
            ...controller.deductions.map(
              (component) => _buildComponentItem(component, false),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptySection(
    String title,
    String message,
    IconData icon,
    Color color,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 24),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Icon(icon, size: 48, color: Colors.grey[300]),
            const SizedBox(height: 8),
            Text(
              message,
              style: TextStyle(color: Colors.grey[600], fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildComponentItem(SalaryComponent component, bool isAllowance) {
    final currencyFormat = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    final color = isAllowance ? Colors.green : Colors.red;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: component.isActive ? Colors.white : Colors.grey[100],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color:
              component.isActive ? color.withOpacity(0.3) : Colors.grey[300]!,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            component.componentName,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color:
                                  component.isActive
                                      ? Colors.black
                                      : Colors.grey,
                            ),
                          ),
                        ),
                        if (!component.isActive)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.grey[300],
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text(
                              'INACTIVE',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: Colors.grey,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      currencyFormat.format(component.amount),
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: component.isActive ? color : Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                onSelected: (value) => _handleMenuAction(value, component),
                itemBuilder:
                    (context) => [
                      PopupMenuItem(
                        value: 'toggle',
                        child: Row(
                          children: [
                            Icon(
                              component.isActive
                                  ? Icons.toggle_on
                                  : Icons.toggle_off,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              component.isActive ? 'Deactivate' : 'Activate',
                            ),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(Icons.edit, size: 20),
                            SizedBox(width: 8),
                            Text('Edit'),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete, size: 20, color: Colors.red),
                            SizedBox(width: 8),
                            Text('Delete', style: TextStyle(color: Colors.red)),
                          ],
                        ),
                      ),
                    ],
              ),
            ],
          ),
          if (component.notes != null) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(6),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.notes, size: 14, color: Colors.grey[600]),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      component.notes!,
                      style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 8),
          Row(
            children: [
              _buildBadge(
                component.isTaxable ? 'Taxable' : 'Non-Taxable',
                component.isTaxable ? Colors.orange : Colors.blue,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBadge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }

  Future<void> _handleMenuAction(
    String action,
    SalaryComponent component,
  ) async {
    switch (action) {
      case 'toggle':
        await _toggleStatus(component);
        break;
      case 'edit':
        await _editComponent(component);
        break;
      case 'delete':
        await _deleteComponent(component);
        break;
    }
  }

  Future<void> _toggleStatus(SalaryComponent component) async {
    final user = await _mainServices.getUser();
    if (user == null) return;

    final controller = Provider.of<SalaryComponentController>(
      context,
      listen: false,
    );
    final success = await controller.toggleStatus(component.id, user.id);

    if (mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              component.isActive
                  ? 'Component berhasil dinonaktifkan'
                  : 'Component berhasil diaktifkan',
            ),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(controller.error ?? 'Gagal toggle status'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _editComponent(SalaryComponent component) async {
    final TextEditingController amountController = TextEditingController(
      text: component.amount.toString(),
    );
    final TextEditingController notesController = TextEditingController(
      text: component.notes ?? '',
    );

    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Edit Component'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: amountController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Amount',
                      prefixText: 'Rp ',
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: notesController,
                    maxLines: 3,
                    decoration: const InputDecoration(labelText: 'Notes'),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Update'),
              ),
            ],
          ),
    );

    if (confirmed != true) return;

    final amount = double.tryParse(amountController.text);
    if (amount == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Invalid amount'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    final controller = Provider.of<SalaryComponentController>(
      context,
      listen: false,
    );
    final success = await controller.updateComponent(component.id, {
      'amount': amount,
      'notes': notesController.text.isNotEmpty ? notesController.text : null,
    });

    if (mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Component berhasil diupdate'),
            backgroundColor: Colors.green,
          ),
        );
        _loadComponents();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(controller.error ?? 'Gagal update component'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _deleteComponent(SalaryComponent component) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Delete Component'),
            content: Text(
              'Apakah Anda yakin ingin menghapus "${component.componentName}"?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                child: const Text('Delete'),
              ),
            ],
          ),
    );

    if (confirm != true) return;

    final user = await _mainServices.getUser();
    if (user == null) return;

    final controller = Provider.of<SalaryComponentController>(
      context,
      listen: false,
    );
    final success = await controller.deleteComponent(component.id, user.id);

    if (mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Component berhasil dihapus'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(controller.error ?? 'Gagal delete component'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
