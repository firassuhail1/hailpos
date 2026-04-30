import 'package:flutter/material.dart';
import 'package:pos/models/ProductAttribute.dart';
import 'package:pos/services/product_attribute_services.dart';
import 'package:pos/utils/flushbar.dart';

class ManageProductAttributes extends StatefulWidget {
  final bool withAppBar;

  const ManageProductAttributes({Key? key, this.withAppBar = true})
    : super(key: key);

  @override
  State<ManageProductAttributes> createState() =>
      _ManageProductAttributesState();
}

class _ManageProductAttributesState extends State<ManageProductAttributes> {
  final ProductAttributeServices _services = ProductAttributeServices();
  List<ProductAttribute>? _attributes;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAttributes();
  }

  Future<void> _loadAttributes() async {
    setState(() => _isLoading = true);
    final result = await _services.fetchAttributes();
    setState(() {
      _attributes = result;
      _isLoading = false;
    });
  }

  void _showAddAttributeDialog() {
    showDialog(
      context: context,
      builder:
          (context) => AddAttributeDialog(
            onSuccess: () {
              _loadAttributes();
            },
          ),
    );
  }

  void _showEditAttributeDialog(ProductAttribute attribute) {
    showDialog(
      context: context,
      builder:
          (context) => EditAttributeDialog(
            attribute: attribute,
            onSuccess: () {
              _loadAttributes();
            },
          ),
    );
  }

  void _confirmDeleteAttribute(ProductAttribute attribute) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: Colors.orange[700]),
              SizedBox(width: 8),
              Text('Konfirmasi Hapus'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Apakah Anda yakin ingin menghapus atribut "${attribute.displayName}"?',
              ),
              SizedBox(height: 12),
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red.withOpacity(0.3)),
                ),
                child: Text(
                  '⚠️ Atribut yang sedang digunakan pada produk tidak dapat dihapus.',
                  style: TextStyle(fontSize: 12, color: Colors.red[800]),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                _deleteAttribute(attribute.id);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: Text('Hapus'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _deleteAttribute(int id) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (context) =>
              Center(child: CircularProgressIndicator(color: Colors.cyan)),
    );

    final result = await _services.deleteAttribute(id);

    if (!mounted) return;
    Navigator.pop(context); // Close loading

    if (result['success']) {
      await flushbar(
        context,
        result['message'],
        Color(0xFF10B981),
        Icons.check_circle,
      );
      _loadAttributes();
    } else {
      await flushbar(
        context,
        result['message'],
        Colors.red.shade600,
        Icons.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          Navigator.pop(context, true);
        }
      },
      child: Scaffold(
        backgroundColor: Colors.grey[50],
        appBar:
            widget.withAppBar
                ? AppBar(
                  leading: IconButton(
                    icon: Icon(Icons.arrow_back_ios, color: Colors.cyan),
                    onPressed: () => Navigator.pop(context, true),
                  ),
                  backgroundColor: Colors.white,
                  elevation: 0,
                  title: Text(
                    'Kelola Atribut Produk',
                    style: TextStyle(
                      color: Colors.grey[800],
                      fontWeight: FontWeight.w600,
                      fontSize: 20,
                    ),
                  ),
                  centerTitle: true,
                  bottom: PreferredSize(
                    preferredSize: Size.fromHeight(1),
                    child: Container(height: 1, color: Colors.grey.shade200),
                  ),
                )
                : null,
        body:
            _isLoading
                ? Center(child: CircularProgressIndicator(color: Colors.cyan))
                : _attributes == null || _attributes!.isEmpty
                ? _buildEmptyState()
                : _buildAttributeList(),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _showAddAttributeDialog,
          backgroundColor: Colors.cyan,
          foregroundColor: Colors.white,
          icon: Icon(Icons.add),
          label: Text('Tambah Atribut'),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.category_outlined, size: 80, color: Colors.grey[400]),
          SizedBox(height: 16),
          Text(
            'Belum ada atribut',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.grey[600],
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Tambahkan atribut untuk membuat variasi produk',
            style: TextStyle(color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  Widget _buildAttributeList() {
    return ListView.builder(
      padding: EdgeInsets.all(20),
      itemCount: _attributes!.length,
      itemBuilder: (context, index) {
        final attr = _attributes![index];
        return Container(
          margin: EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.cyan.withOpacity(0.08),
                blurRadius: 12,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: ExpansionTile(
            leading: Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.cyan.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(Icons.style, color: Colors.cyan),
            ),
            title: Text(
              attr.displayName,
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
            ),
            subtitle: Text(
              '${attr.values.length} nilai',
              style: TextStyle(color: Colors.grey[600], fontSize: 12),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: Icon(Icons.edit_outlined, color: Colors.blue, size: 20),
                  onPressed: () => _showEditAttributeDialog(attr),
                  tooltip: 'Edit Atribut',
                ),
                IconButton(
                  icon: Icon(Icons.delete_outline, color: Colors.red, size: 20),
                  onPressed: () => _confirmDeleteAttribute(attr),
                  tooltip: 'Hapus Atribut',
                ),
                Icon(Icons.expand_more),
              ],
            ),
            children: [
              Divider(height: 1),
              Padding(
                padding: EdgeInsets.all(16),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children:
                      attr.values.map((value) {
                        return Chip(
                          label: Text(value.value),
                          backgroundColor:
                              value.colorCode != null
                                  ? _parseColor(value.colorCode!)
                                  : Colors.cyan.withOpacity(0.1),
                          labelStyle: TextStyle(
                            color:
                                value.colorCode != null
                                    ? _getContrastColor(
                                      _parseColor(value.colorCode!),
                                    )
                                    : Colors.cyan[800],
                          ),
                        );
                      }).toList(),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Color _parseColor(String hexCode) {
    try {
      return Color(int.parse(hexCode.replaceAll('#', '0xFF')));
    } catch (e) {
      return Colors.grey;
    }
  }

  Color _getContrastColor(Color color) {
    final luminance = color.computeLuminance();
    return luminance > 0.5 ? Colors.black : Colors.white;
  }
}

// ========================================
// ADD ATTRIBUTE DIALOG
// ========================================
class AddAttributeDialog extends StatefulWidget {
  final VoidCallback onSuccess;

  const AddAttributeDialog({Key? key, required this.onSuccess})
    : super(key: key);

  @override
  State<AddAttributeDialog> createState() => _AddAttributeDialogState();
}

class _AddAttributeDialogState extends State<AddAttributeDialog> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _displayNameController = TextEditingController();
  final List<Map<String, dynamic>> _values = [];

  void _addValue() {
    showDialog(
      context: context,
      builder:
          (context) => AddValueDialog(
            onAdd: (value, colorCode) {
              setState(() {
                _values.add({'value': value, 'color_code': colorCode});
              });
            },
          ),
    );
  }

  void _removeValue(int index) {
    setState(() {
      _values.removeAt(index);
    });
  }

  Future<void> _submit() async {
    if (_formKey.currentState!.validate()) {
      if (_values.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Tambahkan minimal 1 nilai atribut'),
            backgroundColor: Colors.orange,
          ),
        );
        return;
      }

      showDialog(
        context: context,
        barrierDismissible: false,
        builder:
            (context) =>
                Center(child: CircularProgressIndicator(color: Colors.cyan)),
      );

      final success = await ProductAttributeServices().createAttribute(
        name: _nameController.text,
        displayName: _displayNameController.text,
        values: _values,
      );

      if (!mounted) return;
      Navigator.pop(context); // Close loading

      if (success) {
        Navigator.pop(context); // Close dialog
        widget.onSuccess();
        await flushbar(
          context,
          "Atribut berhasil ditambahkan",
          Color(0xFF10B981),
          Icons.check_circle,
        );
      } else {
        await flushbar(
          context,
          "Gagal menambahkan atribut",
          Colors.red.shade600,
          Icons.error,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        padding: EdgeInsets.all(24),
        constraints: BoxConstraints(maxWidth: 500, maxHeight: 600),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.cyan.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(Icons.add_circle, color: Colors.cyan),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Tambah Atribut Baru',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              SizedBox(height: 24),
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: 'Nama Atribut (Internal)',
                  hintText: 'contoh: Temperatur, Toping',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Nama atribut tidak boleh kosong';
                  }
                  return null;
                },
              ),
              SizedBox(height: 16),
              TextFormField(
                controller: _displayNameController,
                decoration: InputDecoration(
                  labelText: 'Nama Tampilan',
                  hintText: 'contoh: Temperatur, Toping',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Nama tampilan tidak boleh kosong';
                  }
                  return null;
                },
              ),
              SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Nilai Atribut',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  TextButton.icon(
                    onPressed: _addValue,
                    icon: Icon(Icons.add, size: 18),
                    label: Text('Tambah Nilai'),
                  ),
                ],
              ),
              SizedBox(height: 8),
              Expanded(
                child:
                    _values.isEmpty
                        ? Center(
                          child: Text(
                            'Belum ada nilai atribut',
                            style: TextStyle(color: Colors.grey[500]),
                          ),
                        )
                        : ListView.builder(
                          shrinkWrap: true,
                          itemCount: _values.length,
                          itemBuilder: (context, index) {
                            final value = _values[index];
                            return Card(
                              margin: EdgeInsets.only(bottom: 8),
                              child: ListTile(
                                leading:
                                    value['color_code'] != null
                                        ? Container(
                                          width: 40,
                                          height: 40,
                                          decoration: BoxDecoration(
                                            color: _parseColor(
                                              value['color_code'],
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                            border: Border.all(
                                              color: Colors.grey[300]!,
                                            ),
                                          ),
                                        )
                                        : Icon(Icons.label_outline),
                                title: Text(value['value']),
                                trailing: IconButton(
                                  icon: Icon(Icons.delete, color: Colors.red),
                                  onPressed: () => _removeValue(index),
                                ),
                              ),
                            );
                          },
                        ),
              ),
              SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.cyan,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'Simpan Atribut',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _parseColor(String hexCode) {
    try {
      return Color(int.parse(hexCode.replaceAll('#', '0xFF')));
    } catch (e) {
      return Colors.grey;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _displayNameController.dispose();
    super.dispose();
  }
}

// ========================================
// EDIT ATTRIBUTE DIALOG
// ========================================
class EditAttributeDialog extends StatefulWidget {
  final ProductAttribute attribute;
  final VoidCallback onSuccess;

  const EditAttributeDialog({
    Key? key,
    required this.attribute,
    required this.onSuccess,
  }) : super(key: key);

  @override
  State<EditAttributeDialog> createState() => _EditAttributeDialogState();
}

class _EditAttributeDialogState extends State<EditAttributeDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _displayNameController;
  late List<Map<String, dynamic>> _values;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.attribute.name);
    _displayNameController = TextEditingController(
      text: widget.attribute.displayName,
    );

    // Load existing values
    _values =
        widget.attribute.values.map((v) {
          return {'id': v.id, 'value': v.value, 'color_code': v.colorCode};
        }).toList();
  }

  void _addValue() {
    showDialog(
      context: context,
      builder:
          (context) => AddValueDialog(
            onAdd: (value, colorCode) {
              setState(() {
                _values.add({
                  'value': value,
                  'color_code': colorCode,
                  // No 'id' means this is a new value
                });
              });
            },
          ),
    );
  }

  void _editValue(int index) {
    final currentValue = _values[index];
    showDialog(
      context: context,
      builder:
          (context) => EditValueDialog(
            initialValue: currentValue['value'],
            initialColorCode: currentValue['color_code'],
            onEdit: (value, colorCode) {
              setState(() {
                _values[index] = {
                  'id': currentValue['id'], // Preserve ID if exists
                  'value': value,
                  'color_code': colorCode,
                };
              });
            },
          ),
    );
  }

  void _removeValue(int index) {
    if (_values.length <= 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Atribut harus memiliki minimal 1 nilai'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() {
      _values.removeAt(index);
    });
  }

  Future<void> _submit() async {
    if (_formKey.currentState!.validate()) {
      if (_values.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Tambahkan minimal 1 nilai atribut'),
            backgroundColor: Colors.orange,
          ),
        );
        return;
      }

      showDialog(
        context: context,
        barrierDismissible: false,
        builder:
            (context) =>
                Center(child: CircularProgressIndicator(color: Colors.cyan)),
      );

      final result = await ProductAttributeServices().updateAttribute(
        id: widget.attribute.id,
        name: _nameController.text,
        displayName: _displayNameController.text,
        values: _values,
      );

      if (!mounted) return;
      Navigator.pop(context); // Close loading

      if (result['success']) {
        Navigator.pop(context); // Close dialog
        widget.onSuccess();
        await flushbar(
          context,
          result['message'],
          Color(0xFF10B981),
          Icons.check_circle,
        );
      } else {
        await flushbar(
          context,
          result['message'],
          Colors.red.shade600,
          Icons.error,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        padding: EdgeInsets.all(24),
        constraints: BoxConstraints(maxWidth: 500, maxHeight: 600),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.blue.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(Icons.edit, color: Colors.blue),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Edit Atribut',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              SizedBox(height: 24),
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: 'Nama Atribut (Internal)',
                  hintText: 'contoh: size, color',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Nama atribut tidak boleh kosong';
                  }
                  return null;
                },
              ),
              SizedBox(height: 16),
              TextFormField(
                controller: _displayNameController,
                decoration: InputDecoration(
                  labelText: 'Nama Tampilan',
                  hintText: 'contoh: Ukuran, Warna',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Nama tampilan tidak boleh kosong';
                  }
                  return null;
                },
              ),
              SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Nilai Atribut',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  TextButton.icon(
                    onPressed: _addValue,
                    icon: Icon(Icons.add, size: 18),
                    label: Text('Tambah Nilai'),
                  ),
                ],
              ),
              SizedBox(height: 8),
              Expanded(
                child:
                    _values.isEmpty
                        ? Center(
                          child: Text(
                            'Belum ada nilai atribut',
                            style: TextStyle(color: Colors.grey[500]),
                          ),
                        )
                        : ListView.builder(
                          shrinkWrap: true,
                          itemCount: _values.length,
                          itemBuilder: (context, index) {
                            final value = _values[index];
                            return Card(
                              margin: EdgeInsets.only(bottom: 8),
                              child: ListTile(
                                leading:
                                    value['color_code'] != null
                                        ? Container(
                                          width: 40,
                                          height: 40,
                                          decoration: BoxDecoration(
                                            color: _parseColor(
                                              value['color_code'],
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                            border: Border.all(
                                              color: Colors.grey[300]!,
                                            ),
                                          ),
                                        )
                                        : Icon(Icons.label_outline),
                                title: Text(value['value']),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: Icon(
                                        Icons.edit,
                                        color: Colors.blue,
                                        size: 20,
                                      ),
                                      onPressed: () => _editValue(index),
                                    ),
                                    IconButton(
                                      icon: Icon(
                                        Icons.delete,
                                        color: Colors.red,
                                        size: 20,
                                      ),
                                      onPressed: () => _removeValue(index),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
              ),
              SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'Simpan Perubahan',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _parseColor(String hexCode) {
    try {
      return Color(int.parse(hexCode.replaceAll('#', '0xFF')));
    } catch (e) {
      return Colors.grey;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _displayNameController.dispose();
    super.dispose();
  }
}

// ========================================
// ADD VALUE DIALOG
// ========================================
class AddValueDialog extends StatefulWidget {
  final Function(String value, String? colorCode) onAdd;

  const AddValueDialog({Key? key, required this.onAdd}) : super(key: key);

  @override
  State<AddValueDialog> createState() => _AddValueDialogState();
}

class _AddValueDialogState extends State<AddValueDialog> {
  final TextEditingController _valueController = TextEditingController();
  final TextEditingController _colorController = TextEditingController();
  bool _hasColor = false;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text('Tambah Nilai'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _valueController,
            decoration: InputDecoration(
              labelText: 'Nilai',
              hintText: 'contoh: Hot, Ice',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Batal'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_valueController.text.isNotEmpty) {
              widget.onAdd(
                _valueController.text,
                _hasColor ? _colorController.text : null,
              );
              Navigator.pop(context);
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.cyan,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: Text('Tambah'),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _valueController.dispose();
    _colorController.dispose();
    super.dispose();
  }
}

// ========================================
// EDIT VALUE DIALOG
// ========================================
class EditValueDialog extends StatefulWidget {
  final String initialValue;
  final String? initialColorCode;
  final Function(String value, String? colorCode) onEdit;

  const EditValueDialog({
    Key? key,
    required this.initialValue,
    this.initialColorCode,
    required this.onEdit,
  }) : super(key: key);

  @override
  State<EditValueDialog> createState() => _EditValueDialogState();
}

class _EditValueDialogState extends State<EditValueDialog> {
  late TextEditingController _valueController;
  late TextEditingController _colorController;
  late bool _hasColor;

  @override
  void initState() {
    super.initState();
    _valueController = TextEditingController(text: widget.initialValue);
    _colorController = TextEditingController(
      text: widget.initialColorCode ?? '',
    );
    _hasColor = widget.initialColorCode != null;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text('Edit Nilai'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _valueController,
            decoration: InputDecoration(
              labelText: 'Nilai',
              hintText: 'contoh: Hot, Ice',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Batal'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_valueController.text.isNotEmpty) {
              widget.onEdit(
                _valueController.text,
                _hasColor ? _colorController.text : null,
              );
              Navigator.pop(context);
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: Text('Simpan'),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _valueController.dispose();
    _colorController.dispose();
    super.dispose();
  }
}
