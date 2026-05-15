import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_multi_formatter/flutter_multi_formatter.dart';
import 'package:pos/services/outlet_services.dart';
import 'package:pos/services/pembelian_services.dart';
import 'package:pos/services/services.dart';
import 'package:pos/services/supplier_services.dart';
import 'package:pos/utils/capitalize.dart';
import 'package:pos/utils/flushbar.dart';
import 'package:pos/utils/formatter.dart';
import 'package:pos/models/Outlet.dart';
import 'package:pos/models/Supplier.dart';

class PembelianForm extends StatefulWidget {
  const PembelianForm({super.key});

  @override
  State<PembelianForm> createState() => _PembelianFormState();
}

class _PembelianFormState extends State<PembelianForm> {
  // services
  final SupplierServices supplierServices = SupplierServices();
  final OutletService outletServices = OutletService();
  final PembelianServices pembelianServices = PembelianServices();
  final MainServices services = MainServices();

  // Data lists
  List<Supplier>? suppliers;
  List<Outlet>? outlets;
  List<Map<String, dynamic>>? dataProduct;

  // Suggestions
  List<Supplier> _suggestionsSupplier = [];
  List<Map<String, dynamic>> _suggestionsData = [];

  // Controllers
  Timer? _debounce;
  final TextEditingController supplierController = TextEditingController();
  final TextEditingController outletController = TextEditingController();
  final TextEditingController invoiceNumber = TextEditingController();

  // Selected values
  int selectedSupplier = 1;
  int? selectedOutlet;
  DateTime? date;

  // Add item controllers
  List<Map<String, dynamic>> productCartItems = [];
  List<TextEditingController> id = [];
  List<TextEditingController> product = [];
  List<TextEditingController> quantity = [];
  List<TextEditingController> costPrice = [];
  List<TextEditingController> qtyPerBundling = [];
  List<TextEditingController> tipe = [];
  List<TextEditingController> unitOfMeasure = [];
  List<TextEditingController> subtotal = [];
  List<TextEditingController> isPerUnit = [];
  List<TextEditingController> isBundling = [];
  List<TextEditingController> variantId = [];
  List<TextEditingController> hasVariants = [];
  List<TextEditingController> variantName = [];

  // State variables
  bool isLoadingProduct = false;
  int? whereItem;
  bool _isAddItemOn = false;

  // Theme colors
  static const Color primaryColor = Color(0xFF00BCD4);
  static const Color primaryLight = Color(0xFFE0F7FA);
  static const Color backgroundColor = Colors.white;
  static const Color cardColor = Color(0xFFFAFAFA);

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    supplierController.dispose();
    outletController.dispose();
    invoiceNumber.dispose();
    _disposeItemControllers();
    super.dispose();
  }

  void _disposeItemControllers() {
    for (var controller in id) {
      controller.dispose();
    }
    for (var controller in product) {
      controller.dispose();
    }
    for (var controller in tipe) {
      controller.dispose();
    }
    for (var controller in unitOfMeasure) {
      controller.dispose();
    }
    for (var controller in quantity) {
      controller.dispose();
    }
    for (var controller in costPrice) {
      controller.dispose();
    }
    for (var controller in qtyPerBundling) {
      controller.dispose();
    }
    for (var controller in subtotal) {
      controller.dispose();
    }
    for (var controller in isPerUnit) {
      controller.dispose();
    }
    for (var controller in isBundling) {
      controller.dispose();
    }
    for (var controller in variantId) {
      controller.dispose();
    }
    for (var controller in hasVariants) {
      controller.dispose();
    }
    for (var controller in variantName) {
      controller.dispose();
    }

    id.clear();
    product.clear();
    tipe.clear();
    unitOfMeasure.clear();
    quantity.clear();
    costPrice.clear();
    qtyPerBundling.clear();
    subtotal.clear();
    isPerUnit.clear();
    isBundling.clear();
    variantId.clear();
    hasVariants.clear();
    variantName.clear();
  }

  // Initialize all data
  void _initializeData() {
    loadSuppliers();
    loadOutlets();
    loadProducts();
  }

  void loadSuppliers() async {
    try {
      final result = await supplierServices.getAllSupplier();
      if (mounted) {
        setState(() {
          suppliers = result;
        });
      }
      print('suppliers : $suppliers');
    } catch (e) {
      print('Error loading suppliers: $e');
    }
  }

  void loadOutlets() async {
    try {
      final List<Outlet> allOutlets = await outletServices.getAllOutlets();
      final Outlet? currentOutlet = await services.getOutlet();

      Outlet mainWarehouse = allOutlets.firstWhere(
        (o) => o.locationType == "main_warehouse",
        orElse: () => allOutlets.first,
      );

      List<Outlet> displayedOutlets;

      if (currentOutlet == null) {
        displayedOutlets = allOutlets;
      } else {
        displayedOutlets =
            allOutlets.where((o) => o.id == currentOutlet.id).toList();
      }

      if (mounted) {
        setState(() {
          selectedOutlet = mainWarehouse.id;
          outlets = displayedOutlets;
        });
      }
      print('Outlets yang ditampilkan: $outlets');
    } catch (e) {
      print('Error loading outlets: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Gagal memuat data, periksa koneksi internet anda.'),
          ),
        );
      }
    }
  }

  void loadProducts() async {
    try {
      final result = await pembelianServices.fetchProductForPembelian();
      if (mounted) {
        setState(() {
          dataProduct = result;
          isLoadingProduct = false;
        });
      }
      print('data product : $dataProduct');
    } catch (e) {
      print('Error load products: $e');
      if (mounted) {
        setState(() {
          isLoadingProduct = false;
        });
      }
    }
  }

  void _save() async {
    // Validasi outlet
    if (selectedOutlet == null) {
      flushbar(
        context,
        "Outlet harus dipilih",
        Colors.red.shade600,
        Icons.warning,
      );
      return;
    }

    // Validasi tanggal
    if (date == null) {
      flushbar(
        context,
        "Tanggal Pembelian harus diisi",
        Colors.red.shade600,
        Icons.warning,
      );
      return;
    }

    // Validasi product cart
    if (productCartItems.isEmpty) {
      flushbar(
        context,
        "Belum ada product yang dimasukkan",
        Colors.yellow.shade600,
        Icons.warning,
      );
      return;
    }

    double totalAmount = productCartItems.fold(
      0.0,
      (sum, item) => sum + (item['subtotal'] ?? 0.0),
    );

    print('=== DATA PEMBELIAN ===');
    print('Supplier: $selectedSupplier');
    print('Outlet: $selectedOutlet');
    print('Date: $date');
    print('Invoice: ${invoiceNumber.text}');
    print('Total: $totalAmount');
    print('Items:');
    for (var i = 0; i < productCartItems.length; i++) {
      print('  Item $i: ${productCartItems[i]}');
    }

    try {
      final result = await PembelianServices().saveProduct(
        selectedSupplier,
        selectedOutlet!,
        date!,
        invoiceNumber.text,
        totalAmount,
        productCartItems,
      );

      if (result) {
        await flushbar(
          context,
          "Berhasil melakukan pembelian",
          Color(0xFF10B981),
          Icons.check_circle,
        );
        if (mounted) {
          Navigator.pop(context, true);
        }
      } else {
        flushbar(
          context,
          "Gagal melakukan pembelian",
          Colors.red.shade600,
          Icons.error,
        );
      }
    } catch (e) {
      print('Error saving: $e');
      flushbar(
        context,
        "Terjadi kesalahan: $e",
        Colors.red.shade600,
        Icons.error,
      );
    }
  }

  void addNewItem() {
    setState(() {
      id.add(TextEditingController());
      product.add(TextEditingController());
      variantId.add(TextEditingController());
      hasVariants.add(TextEditingController(text: 'false'));
      variantName.add(TextEditingController());
      tipe.add(TextEditingController());
      unitOfMeasure.add(TextEditingController());
      quantity.add(TextEditingController());
      costPrice.add(TextEditingController());
      qtyPerBundling.add(TextEditingController(text: '1'));
      subtotal.add(TextEditingController(text: '0'));
      isPerUnit.add(TextEditingController(text: 'true'));
      isBundling.add(TextEditingController(text: 'false'));
    });
  }

  void _removeItem(int index) {
    setState(() {
      productCartItems.removeAt(index);
    });
  }

  void _removeAddItem(int index) {
    setState(() {
      id[index].dispose();
      product[index].dispose();
      tipe[index].dispose();
      unitOfMeasure[index].dispose();
      quantity[index].dispose();
      costPrice[index].dispose();
      qtyPerBundling[index].dispose();
      subtotal[index].dispose();
      isPerUnit[index].dispose();
      isBundling[index].dispose();
      variantId[index].dispose();
      hasVariants[index].dispose();
      variantName[index].dispose();

      id.removeAt(index);
      product.removeAt(index);
      tipe.removeAt(index);
      unitOfMeasure.removeAt(index);
      quantity.removeAt(index);
      costPrice.removeAt(index);
      qtyPerBundling.removeAt(index);
      subtotal.removeAt(index);
      isPerUnit.removeAt(index);
      isBundling.removeAt(index);
      variantId.removeAt(index);
      hasVariants.removeAt(index);
      variantName.removeAt(index);

      if (product.isEmpty) {
        _isAddItemOn = false;
      }
    });
  }

  void _onSupplierSearched(String query) {
    if (query.isEmpty) {
      setState(() {
        _suggestionsSupplier = [];
      });
      return;
    }

    if (_debounce?.isActive ?? false) _debounce!.cancel();

    final filteredSuggestions =
        suppliers?.where((supplier) {
          final name = supplier.nama.toLowerCase();
          return name.contains(query.toLowerCase());
        }).toList();

    setState(() {
      _suggestionsSupplier = filteredSuggestions ?? [];
    });

    if (suppliers == null) {
      loadSuppliers();
    }
  }

  void _onProductSearched(String query, int index) {
    if (query.isEmpty) {
      setState(() {
        _suggestionsData = [];
        whereItem = null;
      });
      return;
    }

    if (_debounce?.isActive ?? false) _debounce!.cancel();

    setState(() {
      isLoadingProduct = true;
      whereItem = index;
    });

    final filteredSuggestions =
        dataProduct?.where((product) {
          final name = (product['nama'] ?? '').toLowerCase();
          return name.contains(query.toLowerCase());
        }).toList();

    setState(() {
      _suggestionsData = filteredSuggestions ?? [];
      isLoadingProduct = false;
    });

    if (dataProduct == null) {
      loadProducts();
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final now = DateTime.now();

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate:
          date != null && date!.isAfter(now)
              ? now
              : (date ?? now), // ✅ clamp ke now
      firstDate: DateTime(2020),
      lastDate: now,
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
      setState(() {
        date = picked;
      });
    }
  }

  void _saveItems() {
    // Validasi semua item
    List<String> errors = [];

    for (var i = 0; i < product.length; i++) {
      if (product[i].text.isEmpty) {
        errors.add('Item ${i + 1}: Produk belum dipilih');
      }
      if (costPrice[i].text.isEmpty || costPrice[i].text == '0') {
        errors.add('Item ${i + 1}: Harga belum diisi');
      }
      if (quantity[i].text.isEmpty || quantity[i].text == '0') {
        errors.add('Item ${i + 1}: Quantity belum diisi');
      }
      if (unitOfMeasure[i].text.isEmpty) {
        errors.add('Item ${i + 1}: Satuan belum dipilih');
      }
    }

    if (errors.isNotEmpty) {
      flushbar(context, errors.join('\n'), Colors.red.shade600, Icons.warning);
      return;
    }

    setState(() {
      for (var i = 0; i < product.length; i++) {
        // Parse nilai dengan aman
        final harga =
            double.tryParse(costPrice[i].text.replaceAll('.', '')) ?? 0;
        final qty = double.tryParse(quantity[i].text.replaceAll('.', '')) ?? 0;
        final qty_per_bundling =
            double.tryParse(qtyPerBundling[i].text.replaceAll('.', '')) ?? 1;

        double sub_total = 0;
        double qtyFinal = qty;
        double unitCost = 0;

        if (isBundling[i].text == 'true') {
          // Mode bundling
          sub_total = harga;
          qtyFinal = qty_per_bundling * qty;
          unitCost = harga / qtyFinal;
        } else if (isPerUnit[i].text == "true") {
          // Mode per unit
          sub_total = harga * qty;
          unitCost = harga;
        } else {
          // Mode total
          sub_total = harga;
          unitCost = harga / qty;
        }

        Map<String, dynamic> productCart = {
          'id': int.tryParse(id[i].text) ?? 0,
          'variant_id':
              variantId[i].text.isNotEmpty
                  ? int.parse(variantId[i].text)
                  : null,
          'has_variants': hasVariants[i].text == 'true',
          'nama': product[i].text,
          'variant_name':
              variantName[i].text.isNotEmpty ? variantName[i].text : null,
          'tipe': tipe[i].text,
          'cost_price': harga,
          'quantity': qtyFinal,
          'unit_cost': unitCost,
          'subtotal': sub_total,
        };

        productCartItems.add(productCart);
      }

      _disposeItemControllers();
      _isAddItemOn = false;
    });

    flushbar(
      context,
      "Item berhasil ditambahkan",
      Color(0xFF10B981),
      Icons.check_circle,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: _buildAppBar(),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: _buildBody(),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: const Text(
        'Buat Pembelian',
        style: TextStyle(fontWeight: FontWeight.w600, fontSize: 20),
      ),
      actions: [
        IconButton(
          onPressed: _save,
          icon: const Icon(Icons.save),
          color: Colors.white,
        ),
        const SizedBox(width: 16),
      ],
      backgroundColor: primaryColor,
      foregroundColor: Colors.white,
      elevation: 0,
      centerTitle: true,
    );
  }

  Widget _buildBody() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          const SizedBox(height: 24),
          _buildSupplierSection(),
          const SizedBox(height: 20),
          _buildOutletSection(),
          const SizedBox(height: 20),
          _buildInvoiceSection(),
          const SizedBox(height: 20),
          _buildDateSection(),
          const SizedBox(height: 24),
          _buildItemsSection(),
          const SizedBox(height: 20),
          if (!_isAddItemOn) _buildAddItemButton(),
          if (_isAddItemOn) ...[const SizedBox(height: 16), _buildSaveButton()],
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [primaryLight, Colors.white],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: primaryColor.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: primaryColor,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.shopping_cart,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Form Pembelian Baru',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Lengkapi informasi pembelian dengan benar',
                  style: TextStyle(fontSize: 14, color: Colors.grey),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSupplierSection() {
    return _buildSection(
      title: 'Supplier',
      child: Column(
        children: [
          _buildTextFieldWithSearch(
            controller: supplierController,
            label: 'Cari Supplier',
            icon: Icons.business,
            onChanged: _onSupplierSearched,
          ),
          if (_suggestionsSupplier.isNotEmpty) _buildSupplierSuggestions(),
        ],
      ),
    );
  }

  Widget _buildOutletSection() {
    return _buildSection(
      title: 'Outlet',
      child: _buildDropdown<int>(
        value: selectedOutlet,
        hint: 'Pilih Outlet',
        icon: Icons.store,
        items:
            outlets?.map((outlet) {
              return DropdownMenuItem<int>(
                value: outlet.id,
                child: Text(outlet.outletName),
              );
            }).toList() ??
            [],
        onChanged: (value) {
          setState(() {
            selectedOutlet = value;
          });
        },
      ),
    );
  }

  Widget _buildInvoiceSection() {
    return _buildSection(
      title: 'Nomor Transaksi',
      child: _buildTextField(
        controller: invoiceNumber,
        label: 'Masukkan nomor transaksi',
        icon: Icons.receipt_long,
      ),
    );
  }

  Widget _buildDateSection() {
    return _buildSection(
      title: 'Tanggal Pembelian',
      child: _buildDateSelector(
        label: 'Pilih Tanggal',
        date: date,
        onTap: () => _selectDate(context),
      ),
    );
  }

  Widget _buildItemsSection() {
    return _buildSection(
      title: 'Item Pembelian',
      child: Column(
        children: [_isAddItemOn ? _buildAddItemsList() : _buildItemsList()],
      ),
    );
  }

  Widget _buildSection({required String title, required Widget child}) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    Function(String)? onChanged,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: primaryColor),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: primaryColor, width: 2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
      ),
    );
  }

  Widget _buildTextFieldWithSearch({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required Function(String) onChanged,
  }) {
    return _buildTextField(
      controller: controller,
      label: label,
      icon: icon,
      onChanged: onChanged,
    );
  }

  Widget _buildDropdown<T>({
    required T? value,
    required String hint,
    required IconData icon,
    required List<DropdownMenuItem<T>> items,
    required Function(T?) onChanged,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: DropdownButtonFormField<T>(
        value: value,
        hint: Row(
          children: [
            Icon(icon, color: primaryColor),
            const SizedBox(width: 12),
            Text(hint),
          ],
        ),
        items: items,
        onChanged: onChanged,
        decoration: const InputDecoration(
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
        dropdownColor: Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),
    );
  }

  Widget _buildDateSelector({
    required String label,
    required DateTime? date,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            const Icon(Icons.calendar_today, color: primaryColor),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                date != null ? '${date.day}/${date.month}/${date.year}' : label,
                style: TextStyle(
                  fontSize: 16,
                  color: date != null ? Colors.black87 : Colors.grey.shade600,
                ),
              ),
            ),
            Icon(Icons.arrow_drop_down, color: Colors.grey.shade600),
          ],
        ),
      ),
    );
  }

  Widget _buildSupplierSuggestions() {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: primaryColor.withOpacity(0.3)),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: _suggestionsSupplier.length,
        separatorBuilder:
            (context, index) => Divider(height: 1, color: Colors.grey.shade200),
        itemBuilder: (context, index) {
          final supplier = _suggestionsSupplier[index];
          return ListTile(
            leading: const Icon(Icons.business, color: primaryColor, size: 20),
            title: Text(supplier.nama, style: const TextStyle(fontSize: 14)),
            onTap: () {
              setState(() {
                supplierController.text = supplier.nama;
                selectedSupplier = supplier.id;
                _suggestionsSupplier = [];
              });
            },
          );
        },
      ),
    );
  }

  Widget _buildProductSuggestions() {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: primaryColor.withOpacity(0.3)),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: isLoadingProduct ? 1 : _suggestionsData.length,
        separatorBuilder:
            (context, index) => Divider(height: 1, color: Colors.grey.shade200),
        itemBuilder: (context, index) {
          if (isLoadingProduct) {
            return const Padding(
              padding: EdgeInsets.all(16),
              child: Row(
                children: [
                  SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  SizedBox(width: 12),
                  Text("Mencari produk..."),
                ],
              ),
            );
          }

          final product_item = _suggestionsData[index];
          final bool hasVariant = product_item['has_variants'] == true;

          // CEK APAKAH SUDAH ADA DI CART
          final String productId = product_item['id'].toString();
          final String? variantIdStr = product_item['variant_id']?.toString();

          bool isAlreadyAdded = _isProductInCart(productId, variantIdStr);
          bool isInCurrentForm = _isProductInCurrentForm(
            productId,
            variantIdStr,
          );

          return ListTile(
            leading: Icon(
              Icons.inventory_2,
              color: hasVariant ? Colors.purple : primaryColor,
              size: 20,
            ),
            title: Row(
              children: [
                Expanded(
                  child: Text(
                    (product_item['display_name'] ?? product_item['nama'])
                        .toString()
                        .capitalize(),
                    style: TextStyle(
                      fontSize: 14,
                      decoration:
                          (isAlreadyAdded || isInCurrentForm)
                              ? TextDecoration.lineThrough
                              : null,
                      color:
                          (isAlreadyAdded || isInCurrentForm)
                              ? Colors.grey
                              : Colors.black,
                    ),
                  ),
                ),
                if (hasVariant)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.purple.shade50,
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: Colors.purple.shade200),
                    ),
                    child: Text(
                      'Variant',
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.purple.shade700,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                const SizedBox(width: 8),
                if (isAlreadyAdded)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.green.shade50,
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: Colors.green.shade200),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.check_circle,
                          size: 12,
                          color: Colors.green.shade700,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Tersimpan',
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.green.shade700,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                if (isInCurrentForm && !isAlreadyAdded)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.orange.shade50,
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: Colors.orange.shade200),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.edit,
                          size: 12,
                          color: Colors.orange.shade700,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Sedang diedit',
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.orange.shade700,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            subtitle:
                hasVariant
                    ? Text(
                      'SKU: ${product_item['kode'] ?? ''}',
                      style: TextStyle(
                        fontSize: 12,
                        color:
                            (isAlreadyAdded || isInCurrentForm)
                                ? Colors.grey.shade400
                                : Colors.grey.shade600,
                      ),
                    )
                    : null,
            onTap: () {
              if (whereItem != null) {
                setState(() {
                  id[whereItem!].text = product_item['id'].toString();

                  // PERBAIKAN: Tampilkan nama lengkap dengan variant
                  String displayName = product_item['nama'];
                  if (hasVariant && product_item['variant_name'] != null) {
                    displayName =
                        '$displayName - ${product_item['variant_name']}';
                  }
                  product[whereItem!].text = displayName;

                  variantId[whereItem!].text =
                      product_item['variant_id']?.toString() ?? '';
                  hasVariants[whereItem!].text =
                      product_item['has_variants'].toString();
                  variantName[whereItem!].text =
                      product_item['variant_name'] ?? '';
                  tipe[whereItem!].text = product_item['tipe'] ?? '';
                  unitOfMeasure[whereItem!].text =
                      product_item['unit_of_measure'] ?? '';

                  _suggestionsData = [];
                  whereItem = null;
                });
              }
            },
          );
        },
      ),
    );
  }

  // Helper method untuk cek apakah produk sudah ada di cart
  bool _isProductInCart(String productId, String? variantId) {
    for (var item in productCartItems) {
      final cartProductId = item['id'].toString();
      final cartVariantId = item['variant_id']?.toString();

      if (cartProductId == productId) {
        // Jika tidak punya variant, cek product id saja
        if (variantId == null || variantId.isEmpty) {
          return true;
        }
        // Jika punya variant, cek variant id juga
        if (cartVariantId == variantId) {
          return true;
        }
      }
    }
    return false;
  }

  // Helper method untuk cek apakah produk sedang di form (belum di-save)
  bool _isProductInCurrentForm(String productId, String? variantId) {
    for (int i = 0; i < id.length; i++) {
      final formProductId = id[i].text;
      final formVariantId = variantId?[i];

      if (formProductId == productId) {
        // Jika tidak punya variant, cek product id saja
        if (variantId == null || variantId.isEmpty) {
          return true;
        }
        // Jika punya variant, cek variant id juga
        if (formVariantId == variantId) {
          return true;
        }
      }
    }
    return false;
  }

  Widget _buildItemsList() {
    if (productCartItems.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: Colors.grey.shade200,
            style: BorderStyle.solid,
          ),
        ),
        child: const Center(
          child: Column(
            children: [
              Icon(Icons.inventory_2_outlined, size: 48, color: Colors.grey),
              SizedBox(height: 8),
              Text(
                'Belum ada item yang ditambahkan',
                style: TextStyle(color: Colors.grey, fontSize: 16),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: productCartItems.length,
      separatorBuilder: (context, index) => const SizedBox(height: 8),
      itemBuilder: (context, index) => _buildItemCard(index),
    );
  }

  Widget _buildItemCard(int index) {
    final bool hasVariant = productCartItems[index]['has_variants'] == true;
    final String displayName =
        hasVariant
            ? '${productCartItems[index]['nama']}'
            : productCartItems[index]['nama'];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.shopping_bag,
                color: hasVariant ? Colors.purple : primaryColor,
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            displayName.capitalize(),
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 15,
                            ),
                          ),
                        ),
                        if (hasVariant)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.purple.shade50,
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(color: Colors.purple.shade200),
                            ),
                            child: Text(
                              'Variant',
                              style: TextStyle(
                                fontSize: 10,
                                color: Colors.purple.shade700,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Subtotal: Rp${formatter(productCartItems[index]['subtotal'])}',
                      style: const TextStyle(fontSize: 13),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => _removeItem(index),
                icon: const Icon(Icons.delete_outline, color: Colors.red),
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAddItemsList() {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: product.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) => _buildAddItemCard(index),
    );
  }

  Widget _buildAddItemCard(int index) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.inventory_2, color: primaryColor, size: 20),
              const SizedBox(width: 8),
              Text(
                'Item ${index + 1}',
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
              const Spacer(),
              IconButton(
                onPressed: () => _removeAddItem(index),
                icon: const Icon(Icons.delete_outline, color: Colors.red),
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: product[index],
            onChanged: (value) => _onProductSearched(value, index),
            decoration: InputDecoration(
              hintText: "Nama Product / Bahan Baku",
              prefixIcon: const Icon(Icons.search, color: primaryColor),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: primaryColor),
              ),
              filled: true,
              fillColor: Colors.grey.shade50,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 14,
              ),
            ),
          ),
          if (_suggestionsData.isNotEmpty && whereItem == index)
            _buildProductSuggestions(),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                flex: 2,
                child: TextFormField(
                  controller: costPrice[index],
                  keyboardType: TextInputType.number,
                  onChanged: (value) {
                    setState(() {
                      _calculateSubtotal(index);
                    });
                  },
                  inputFormatters: [
                    CurrencyInputFormatter(
                      thousandSeparator: ThousandSeparator.Period,
                      mantissaLength: 0,
                      trailingSymbol: '',
                    ),
                  ],
                  decoration: InputDecoration(
                    hintText: "Harga",
                    prefixIcon: const Icon(
                      Icons.attach_money,
                      color: primaryColor,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: Colors.grey.shade300),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: primaryColor),
                    ),
                    filled: true,
                    fillColor: Colors.grey.shade50,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 14,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 1,
                child: TextField(
                  controller: quantity[index],
                  keyboardType: TextInputType.number,
                  onChanged: (value) {
                    setState(() {
                      _calculateSubtotal(index);
                    });
                  },
                  inputFormatters: [
                    CurrencyInputFormatter(
                      thousandSeparator: ThousandSeparator.Period,
                      mantissaLength: 0,
                      trailingSymbol: '',
                    ),
                  ],
                  decoration: InputDecoration(
                    hintText:
                        unitOfMeasure[index].text.isNotEmpty
                            ? unitOfMeasure[index].text
                            : 'Qty',
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: Colors.grey.shade300),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: primaryColor),
                    ),
                    filled: true,
                    fillColor: Colors.grey.shade50,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 14,
                    ),
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(
              top: 16,
              bottom: 6,
              left: 4,
              right: 4,
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      flex: 5,
                      child: TextField(
                        controller: qtyPerBundling[index],
                        keyboardType: TextInputType.number,
                        readOnly:
                            isBundling[index].text == "true" ? false : true,
                        onChanged: (value) {
                          setState(() {
                            _calculateSubtotal(index);
                          });
                        },
                        inputFormatters: [
                          CurrencyInputFormatter(
                            thousandSeparator: ThousandSeparator.Period,
                            mantissaLength: 0,
                            trailingSymbol: '',
                          ),
                        ],
                        decoration: InputDecoration(
                          hintText: "Isi / Bundling",
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(color: Colors.grey.shade300),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide:
                                isBundling[index].text == "true"
                                    ? const BorderSide(color: primaryColor)
                                    : BorderSide(color: Colors.grey.shade400),
                          ),
                          filled: true,
                          fillColor:
                              isBundling[index].text == "true"
                                  ? Colors.grey.shade50
                                  : Colors.grey.shade300,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 14,
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 6,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                isBundling[index].text =
                                    isBundling[index].text == "true"
                                        ? "false"
                                        : "true";
                                _calculateSubtotal(index);
                              });
                            },
                            child: Row(
                              children: [
                                Icon(
                                  isBundling[index].text == "true"
                                      ? Icons.check_box
                                      : Icons.check_box_outline_blank_outlined,
                                  color: Colors.cyan,
                                  size: 16,
                                ),
                                Text(
                                  'Bundling',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.cyan[600],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 4),
                          GestureDetector(
                            onTap: () {
                              showTooltipDialog(
                                context,
                                "Gunakan centang Bundling jika produk yang dimasukkan memiliki beberapa item per bundlingnya, yang mana merupakan satuan barangnya.\n\nContoh anda membeli baju dengan quantity 2 (bundling) dengan harga total Rp1.000.000, dan isi per bundling nya 5,\n\nMaka harga per satuannya = \nharga / (jumlah isi per bundling x quantity barang)\n\nHarga per satuannya = \n1.000.000 / (5 * 2) = 100.000\n\nJika tidak dicentang, sistem akan menganggap quantity yang dimasukkan adalah quantity satuan per barangnya.",
                              );
                            },
                            child: const Icon(
                              Icons.info,
                              size: 19,
                              color: Colors.cyan,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Per ${unitOfMeasure[index].text.isNotEmpty ? unitOfMeasure[index].text : "unit"}: Rp${formatter(double.tryParse(subtotal[index].text) ?? 0)}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[600],
                      ),
                    ),
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              if (isBundling[index].text == 'true') return;

                              isPerUnit[index].text =
                                  isPerUnit[index].text == "true"
                                      ? "false"
                                      : "true";
                              _calculateSubtotal(index);
                            });
                          },
                          child: Row(
                            children: [
                              Icon(
                                isPerUnit[index].text == "true"
                                    ? Icons.check_box
                                    : Icons.check_box_outline_blank_outlined,
                                color: Colors.cyan,
                                size: 16,
                              ),
                              Text(
                                'Unit',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.cyan[600],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 4),
                        GestureDetector(
                          onTap: () {
                            showTooltipDialog(
                              context,
                              "Gunakan centang Unit jika harga yang dimasukkan sudah per satuan barang.\n\nJika tidak dicentang, sistem akan menganggap harga yang dimasukkan adalah total dari semua barang dan akan membaginya sesuai quantity agar menjadi harga per satuan nya.",
                            );
                          },
                          child: const Icon(
                            Icons.info,
                            size: 19,
                            color: Colors.cyan,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _calculateSubtotal(int index) {
    final cost_price =
        double.tryParse(costPrice[index].text.replaceAll('.', '')) ?? 0;
    final kuantitas =
        double.tryParse(quantity[index].text.replaceAll('.', '')) ?? 0;
    final kuantitasPerBundling =
        double.tryParse(qtyPerBundling[index].text.replaceAll('.', '')) ?? 1;

    double hitung = cost_price;

    if (isBundling[index].text == 'true') {
      if (kuantitas > 0 && kuantitasPerBundling > 0) {
        hitung = cost_price / (kuantitas * kuantitasPerBundling);
      }
    } else {
      if (isPerUnit[index].text == 'false') {
        if (kuantitas > 0) {
          hitung = cost_price / kuantitas;
        }
      }
    }

    subtotal[index].text = hitung.toString();
  }

  Widget _buildAddItemButton() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: primaryColor.withOpacity(0.3),
          width: 2,
          style: BorderStyle.solid,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            setState(() {
              _isAddItemOn = true;
            });
            addNewItem();
          },
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  child: const Icon(Icons.add, color: primaryColor),
                ),
                const SizedBox(width: 6),
                const Text(
                  'Tambah Item Baru',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: primaryColor,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSaveButton() {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: _saveItems,
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.save, size: 20),
            SizedBox(width: 8),
            Text(
              "Simpan Item",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }

  void showTooltipDialog(BuildContext context, String message) {
    showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 8,
          backgroundColor: Colors.black87,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              message,
              style: const TextStyle(color: Colors.white, fontSize: 16),
            ),
          ),
        );
      },
    );
  }
}
