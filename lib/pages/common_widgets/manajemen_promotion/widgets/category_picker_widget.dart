import 'package:flutter/material.dart';
import 'package:pos/services/product_services.dart';

class CategoryPickerWidget extends StatefulWidget {
  final List<int> initialSelectedCategories;
  final Function(List<int>) onCategoriesSelected;

  const CategoryPickerWidget({
    Key? key,
    required this.initialSelectedCategories,
    required this.onCategoriesSelected,
  }) : super(key: key);

  @override
  State<CategoryPickerWidget> createState() => _CategoryPickerWidgetState();
}

class _CategoryPickerWidgetState extends State<CategoryPickerWidget> {
  final ProductServices _productServices = ProductServices();

  List<CategoryItem> _categories = [];
  List<int> _selectedCategoryIds = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _selectedCategoryIds = List.from(widget.initialSelectedCategories);
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    setState(() => _isLoading = true);

    try {
      final products = await _productServices.fetchProducts('for-kasir');

      // Extract unique categories with their IDs
      final categoryMap = <int, CategoryItem>{};

      for (var product in products) {
        if (product.category != null && product.categoryId != null) {
          if (!categoryMap.containsKey(product.categoryId)) {
            // Count products in category
            final productCount =
                products
                    .where((p) => p.categoryId == product.categoryId)
                    .length;

            categoryMap[product.categoryId!] = CategoryItem(
              id: product.categoryId!,
              name: product.category?.name ?? "Kategori",
              productCount: productCount,
            );
          }
        }
      }

      setState(() {
        _categories =
            categoryMap.values.toList()
              ..sort((a, b) => a.name.compareTo(b.name));
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      _showError('Gagal memuat kategori: $e');
    }
  }

  void _toggleCategory(int categoryId) {
    setState(() {
      if (_selectedCategoryIds.contains(categoryId)) {
        _selectedCategoryIds.remove(categoryId);
      } else {
        _selectedCategoryIds.add(categoryId);
      }
      widget.onCategoriesSelected(_selectedCategoryIds);
    });
  }

  void _selectAll() {
    setState(() {
      _selectedCategoryIds = _categories.map((c) => c.id).toList();
      widget.onCategoriesSelected(_selectedCategoryIds);
    });
  }

  void _deselectAll() {
    setState(() {
      _selectedCategoryIds.clear();
      widget.onCategoriesSelected(_selectedCategoryIds);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header with actions
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Pilih Kategori',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            Row(
              children: [
                TextButton(
                  onPressed:
                      _selectedCategoryIds.length == _categories.length
                          ? _deselectAll
                          : _selectAll,
                  child: Text(
                    _selectedCategoryIds.length == _categories.length
                        ? 'Batal Semua'
                        : 'Pilih Semua',
                  ),
                ),
              ],
            ),
          ],
        ),

        const SizedBox(height: 12),

        // Selected Summary
        if (_selectedCategoryIds.isNotEmpty)
          Container(
            padding: const EdgeInsets.all(12),
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: Colors.blue[50],
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.blue[200]!),
            ),
            child: Row(
              children: [
                Icon(Icons.check_circle, color: Colors.blue[700]),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${_selectedCategoryIds.length} kategori dipilih',
                    style: TextStyle(
                      color: Colors.blue[900],
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),

        // Categories List
        if (_isLoading)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(32.0),
              child: CircularProgressIndicator(),
            ),
          )
        else if (_categories.isEmpty)
          Center(
            child: Padding(
              padding: const EdgeInsets.all(32.0),
              child: Column(
                children: [
                  Icon(
                    Icons.category_outlined,
                    size: 64,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Belum ada kategori',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
          )
        else
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _categories.length,
            itemBuilder: (context, index) {
              final category = _categories[index];
              final isSelected = _selectedCategoryIds.contains(category.id);

              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: CheckboxListTile(
                  value: isSelected,
                  onChanged: (_) => _toggleCategory(category.id),
                  title: Text(
                    category.name,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text('${category.productCount} produk'),
                  secondary: CircleAvatar(
                    backgroundColor:
                        isSelected ? Colors.blue : Colors.grey[300],
                    child: Icon(
                      Icons.category,
                      color: isSelected ? Colors.white : Colors.grey[600],
                    ),
                  ),
                ),
              );
            },
          ),
      ],
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }
}

class CategoryItem {
  final int id;
  final String name;
  final int productCount;

  CategoryItem({
    required this.id,
    required this.name,
    required this.productCount,
  });
}
