import 'package:pos/services/product_services.dart';
import 'package:flutter/material.dart';
import 'package:pos/services/services.dart';
import 'package:pos/utils/capitalize.dart';
import 'package:pos/utils/flushbar.dart';
import 'package:pos/models/RawMaterial.dart';
import 'package:pos/models/Recipe.dart';
import 'package:pos/models/RecipeIngredient.dart';
import 'package:pos/services/resep_services.dart';

class ResepForm extends StatefulWidget {
  final Recipe? recipe;

  const ResepForm({Key? key, this.recipe}) : super(key: key);

  @override
  _ResepFormState createState() => _ResepFormState();
}

class _ResepFormState extends State<ResepForm> {
  final MainServices services = MainServices();

  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _productSearchController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  int? selectedProductId;
  String? selectedProductType;
  int? selectedVariantId;
  String? selectedProductName;
  bool isActive = true;
  List<RecipeIngredientForm> ingredients = [];

  bool isLoading = false;
  bool isLoadingProducts = false;
  bool isLoadingRawMaterials = false;

  List<Map<String, dynamic>> availableProducts = [];
  List<RawMaterial> availableRawMaterials = [];

  static const Color primaryColor = Colors.cyan;

  @override
  void initState() {
    super.initState();
    _initializeData();
    _loadInitialData();
  }

  void _initializeData() {
    if (widget.recipe != null) {
      _nameController.text = widget.recipe!.name ?? '';
      _descriptionController.text = widget.recipe!.description ?? '';

      if (widget.recipe!.variantId != null) {
        selectedProductType = 'variant';
        selectedProductId = widget.recipe!.variantId;
        selectedVariantId = widget.recipe!.variantId;
      } else {
        selectedProductType = 'product';
        selectedProductId = widget.recipe!.product?.id;
      }

      isActive = widget.recipe!.isActive;

      if (widget.recipe!.ingredients != null &&
          widget.recipe!.ingredients!.isNotEmpty) {
        ingredients =
            widget.recipe!.ingredients!
                .map(
                  (ing) => RecipeIngredientForm(
                    rawMaterialId: ing.rawMaterialId,
                    quantityNeeded: ing.quantityNeeded,
                    rawMaterial: ing.rawMaterial,
                  ),
                )
                .toList();
      }
    }

    if (ingredients.isEmpty) {
      ingredients.add(RecipeIngredientForm());
    }
  }

  void _loadInitialData() {
    loadProducts();
    loadRawMaterials();
  }

  Future<void> loadProducts() async {
    if (!mounted) return;
    setState(() => isLoadingProducts = true);
    try {
      final products = await ProductServices().getProducibleProducts();
      if (!mounted) return;
      setState(() {
        availableProducts = products;
        isLoadingProducts = false;

        // Set nama produk yang sudah dipilih
        if (selectedProductId != null && selectedProductType != null) {
          final selected = products.firstWhere(
            (p) =>
                p['id'] == selectedProductId &&
                p['type'] == selectedProductType,
            orElse: () => {},
          );
          if (selected.isNotEmpty) {
            selectedProductName = selected['name'];
            _productSearchController.text = selectedProductName ?? '';
          }
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => isLoadingProducts = false);
      _showErrorMessage('Gagal memuat produk: $e');
    }
  }

  Future<void> loadRawMaterials() async {
    if (!mounted) return;
    setState(() => isLoadingRawMaterials = true);
    try {
      final materials = await ResepServices.getRawMaterials();
      if (!mounted) return;
      setState(() {
        availableRawMaterials = materials;
        isLoadingRawMaterials = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => isLoadingRawMaterials = false);
      _showErrorMessage('Gagal memuat bahan baku: $e');
    }
  }

  void _showErrorMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void addIngredient() {
    if (!mounted) return;
    setState(() {
      ingredients.add(RecipeIngredientForm());
    });
  }

  void removeIngredient(int index) {
    if (ingredients.length > 1) {
      if (!mounted) return;
      setState(() {
        ingredients.removeAt(index);
      });
    }
  }

  Future<void> saveRecipe() async {
    if (selectedProductId == null || selectedProductType == null) {
      _showErrorMessage('Pilih produk terlebih dahulu');
      return;
    }

    for (int i = 0; i < ingredients.length; i++) {
      if (ingredients[i].rawMaterialId == null ||
          ingredients[i].quantityNeeded <= 0) {
        _showErrorMessage('Lengkapi semua bahan baku pada baris ${i + 1}');
        return;
      }
    }

    if (!mounted) return;
    setState(() => isLoading = true);

    try {
      final outlet = await services.getOutlet();

      int productIdToUse = selectedProductId!;
      if (selectedProductType == 'variant') {
        final variantProduct = availableProducts.firstWhere(
          (p) => p['id'] == selectedProductId && p['type'] == 'variant',
          orElse: () => {},
        );
        if (variantProduct.isNotEmpty && variantProduct['product_id'] != null) {
          productIdToUse = variantProduct['product_id'];
        }
      }

      final recipe = Recipe(
        productId: productIdToUse,
        variantId: selectedProductType == 'variant' ? selectedVariantId : null,
        outletId: outlet?.id ?? 1,
        name:
            _nameController.text.trim().isEmpty
                ? null
                : _nameController.text.trim(),
        description:
            _descriptionController.text.trim().isEmpty
                ? null
                : _descriptionController.text.trim(),
        isActive: isActive,
        ingredients:
            ingredients
                .map(
                  (ing) => RecipeIngredient(
                    rawMaterialId: ing.rawMaterialId!,
                    quantityNeeded: ing.quantityNeeded,
                    createdAt: DateTime.now(),
                    updatedAt: DateTime.now(),
                  ),
                )
                .toList(),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      bool result = false;
      if (widget.recipe == null) {
        result = await ResepServices.createRecipe(recipe);
        if (result && mounted) {
          await flushbar(
            context,
            "Resep berhasil dibuat",
            Color(0xFF10B981),
            Icons.check_circle,
          );
          if (mounted) Navigator.pop(context, true);
        } else if (mounted) {
          flushbar(
            context,
            "Resep gagal dibuat",
            Colors.red.shade600,
            Icons.error,
          );
        }
      } else {
        result = await ResepServices.updateRecipe(widget.recipe!.id!, recipe);

        if (result && mounted) {
          await flushbar(
            context,
            "Resep berhasil diperbarui",
            Color(0xFF10B981),
            Icons.check_circle,
          );
          if (mounted) Navigator.pop(context, true);
        } else if (mounted) {
          flushbar(
            context,
            "Resep gagal diperbarui",
            Colors.red.shade600,
            Icons.error,
          );
        }
      }
    } catch (e) {
      _showErrorMessage('Gagal menyimpan resep: $e');
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text(widget.recipe == null ? 'Buat Resep Baru' : 'Edit Resep'),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        actions: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child:
                isLoading
                    ? const Center(
                      child: SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      ),
                    )
                    : TextButton.icon(
                      onPressed: saveRecipe,
                      icon: const Icon(Icons.save, color: Colors.white),
                      label: const Text(
                        'SIMPAN',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildProductSelection(),
            const SizedBox(height: 16),
            _buildRecipeDetails(),
            const SizedBox(height: 16),
            _buildIngredientsSection(),
            const SizedBox(height: 24),
            _buildSaveButton(),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildProductSelection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Produk / Variant',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            isLoadingProducts
                ? const Center(child: CircularProgressIndicator())
                : Autocomplete<Map<String, dynamic>>(
                  initialValue: TextEditingValue(
                    text: _productSearchController.text,
                  ),
                  optionsBuilder: (TextEditingValue textEditingValue) {
                    if (textEditingValue.text.isEmpty) {
                      return availableProducts;
                    }
                    return availableProducts.where((product) {
                      final name =
                          (product['name'] ?? '').toString().toLowerCase();
                      final search = textEditingValue.text.toLowerCase();
                      return name.contains(search);
                    });
                  },
                  displayStringForOption: (product) => product['name'] ?? '',
                  fieldViewBuilder: (
                    context,
                    controller,
                    focusNode,
                    onFieldSubmitted,
                  ) {
                    if (_productSearchController.text.isNotEmpty &&
                        controller.text.isEmpty) {
                      controller.text = _productSearchController.text;
                    }
                    return TextField(
                      controller: controller,
                      focusNode: focusNode,
                      decoration: InputDecoration(
                        hintText: 'Cari produk atau variant...',
                        border: const OutlineInputBorder(),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 12,
                        ),
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon:
                            controller.text.isNotEmpty
                                ? IconButton(
                                  icon: const Icon(Icons.clear),
                                  onPressed: () {
                                    controller.clear();
                                    _productSearchController.clear();
                                    if (mounted) {
                                      setState(() {
                                        selectedProductId = null;
                                        selectedProductType = null;
                                        selectedVariantId = null;
                                        selectedProductName = null;
                                      });
                                    }
                                  },
                                )
                                : null,
                      ),
                    );
                  },
                  optionsViewBuilder: (context, onSelected, options) {
                    return Align(
                      alignment: Alignment.topLeft,
                      child: Material(
                        elevation: 4,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            maxHeight: 300,
                            maxWidth: 400,
                          ),
                          child: ListView.builder(
                            padding: EdgeInsets.zero,
                            shrinkWrap: true,
                            itemCount: options.length,
                            itemBuilder: (context, index) {
                              final product = options.elementAt(index);
                              final name = product['name'] ?? 'Unknown';
                              final type = product['type'] ?? 'product';
                              final isVariant = type == 'variant';

                              return ListTile(
                                leading:
                                    isVariant
                                        ? Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 6,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: primaryColor.withOpacity(
                                              0.2,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              4,
                                            ),
                                          ),
                                          child: const Text(
                                            'V',
                                            style: TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        )
                                        : const Icon(
                                          Icons.inventory_2_outlined,
                                          size: 20,
                                        ),
                                title: Text(name.toString().capitalize()),
                                onTap: () {
                                  onSelected(product);
                                },
                              );
                            },
                          ),
                        ),
                      ),
                    );
                  },
                  onSelected: (product) {
                    final id = product['id'] as int?;
                    final type = product['type'] as String?;
                    final name = product['name'] as String?;

                    if (id != null && type != null && mounted) {
                      setState(() {
                        selectedProductId = id;
                        selectedProductType = type;
                        selectedVariantId = type == 'variant' ? id : null;
                        selectedProductName = name;
                        _productSearchController.text = name ?? '';
                      });
                    }
                  },
                ),
            if (selectedProductType == 'variant') ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: primaryColor.withOpacity(0.3)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.info_outline, size: 18),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Anda membuat resep untuk variant produk',
                        style: TextStyle(fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildRecipeDetails() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Detail Resep',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Nama Resep',
                hintText: 'Masukkan nama resep (opsional)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: 'Deskripsi',
                hintText: 'Masukkan deskripsi resep (opsional)',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Status Resep', style: TextStyle(fontSize: 14)),
                Row(
                  children: [
                    Text(
                      isActive ? 'Aktif' : 'Tidak Aktif',
                      style: TextStyle(
                        fontSize: 14,
                        color: isActive ? Colors.green : Colors.grey,
                      ),
                    ),
                    Switch(
                      value: isActive,
                      onChanged: (value) {
                        if (mounted) {
                          setState(() {
                            isActive = value;
                          });
                        }
                      },
                      activeColor: primaryColor,
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIngredientsSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Bahan Baku',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                ElevatedButton.icon(
                  onPressed: addIngredient,
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Tambah'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (ingredients.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Text('Belum ada bahan baku'),
                ),
              )
            else
              ...List.generate(ingredients.length, (index) {
                return _buildIngredientCard(ingredients[index], index);
              }),
          ],
        ),
      ),
    );
  }

  Widget _buildIngredientCard(RecipeIngredientForm ingredient, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(8),
        color: Colors.white,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Bahan ${index + 1}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              if (ingredients.length > 1)
                IconButton(
                  onPressed: () => removeIngredient(index),
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  iconSize: 20,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
            ],
          ),
          const SizedBox(height: 12),
          isLoadingRawMaterials
              ? const Center(child: CircularProgressIndicator())
              : Autocomplete<RawMaterial>(
                initialValue: TextEditingValue(
                  text: ingredient.rawMaterial?.namaBahanBaku ?? '',
                ),
                optionsBuilder: (TextEditingValue textEditingValue) {
                  if (textEditingValue.text.isEmpty) {
                    return availableRawMaterials;
                  }
                  return availableRawMaterials.where((material) {
                    final name = material.namaBahanBaku.toLowerCase();
                    final search = textEditingValue.text.toLowerCase();
                    return name.contains(search);
                  });
                },
                displayStringForOption: (material) => material.namaBahanBaku,
                fieldViewBuilder: (
                  context,
                  controller,
                  focusNode,
                  onFieldSubmitted,
                ) {
                  if (ingredient.rawMaterial != null &&
                      controller.text.isEmpty) {
                    controller.text = ingredient.rawMaterial!.namaBahanBaku;
                  }
                  return TextField(
                    controller: controller,
                    focusNode: focusNode,
                    decoration: InputDecoration(
                      labelText: 'Bahan Baku',
                      hintText: 'Cari bahan baku...',
                      border: const OutlineInputBorder(),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon:
                          controller.text.isNotEmpty
                              ? IconButton(
                                icon: const Icon(Icons.clear),
                                onPressed: () {
                                  controller.clear();
                                  if (mounted) {
                                    setState(() {
                                      ingredient.rawMaterialId = null;
                                      ingredient.rawMaterial = null;
                                    });
                                  }
                                },
                              )
                              : null,
                    ),
                  );
                },
                optionsViewBuilder: (context, onSelected, options) {
                  return Align(
                    alignment: Alignment.topLeft,
                    child: Material(
                      elevation: 4,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxHeight: 300,
                          maxWidth: 400,
                        ),
                        child: ListView.builder(
                          padding: EdgeInsets.zero,
                          shrinkWrap: true,
                          itemCount: options.length,
                          itemBuilder: (context, index) {
                            final material = options.elementAt(index);
                            return ListTile(
                              leading: const Icon(Icons.inventory, size: 20),
                              title: Text(material.namaBahanBaku),
                              subtitle: Text(material.unitOfMeasure),
                              onTap: () {
                                onSelected(material);
                              },
                            );
                          },
                        ),
                      ),
                    ),
                  );
                },
                onSelected: (material) {
                  if (mounted) {
                    setState(() {
                      ingredient.rawMaterialId = material.id;
                      ingredient.rawMaterial = material;
                    });
                  }
                },
              ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                flex: 2,
                child: TextField(
                  controller: TextEditingController(
                    text:
                        ingredient.quantityNeeded > 0
                            ? ingredient.quantityNeeded.toString()
                            : '',
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Jumlah',
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                  ),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  onChanged: (value) {
                    ingredient.quantityNeeded = double.tryParse(value) ?? 0;
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 1,
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(4),
                    color: Colors.grey.shade100,
                  ),
                  child: Text(
                    ingredient.rawMaterial?.unitOfMeasure ?? 'Satuan',
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSaveButton() {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton(
        onPressed: isLoading ? null : saveRecipe,
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          disabledBackgroundColor: Colors.grey,
        ),
        child:
            isLoading
                ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
                : Text(
                  widget.recipe == null ? 'BUAT RESEP' : 'PERBARUI RESEP',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _productSearchController.dispose();
    super.dispose();
  }
}

class RecipeIngredientForm {
  int? rawMaterialId;
  double quantityNeeded;
  RawMaterial? rawMaterial;

  RecipeIngredientForm({
    this.rawMaterialId,
    this.quantityNeeded = 0,
    this.rawMaterial,
  });
}
