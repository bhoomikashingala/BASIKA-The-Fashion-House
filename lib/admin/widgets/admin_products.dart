
import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

//---------------- SHOW PRODUCT ON ADMIN PANEL ------------------------------

class AdminProductsScreen extends StatefulWidget {
  final VoidCallback? onAddProduct;

  const AdminProductsScreen({super.key, this.onAddProduct});

  @override
  State<AdminProductsScreen> createState() => _AdminProductsScreenState();
}

class _AdminProductsScreenState extends State<AdminProductsScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final TextEditingController _searchController = TextEditingController();

  static const Color _black = Color(0xFF171717);
  static const Color _gold = Color(0xFFC6A15B);
  static const Color _cream = Color(0xFFF6F3EC);
  static const Color _white = Colors.white;
  static const Color _muted = Color(0xFF888888);
  static const Color _border = Color(0xFFE9E2D6);

  // Legacy category mapping. Do not change existing product folders.
  static const Map<String, List<String>> _legacyCategoryFolderIds = {
    'men_footwear': ['mens_shoes', 'men_footwear'],
    'men_clothing': ['mens_tshirt', 'men_clothing'],
    'wallets': ['mens_wallet', 'wallets'],
    'mens_watches': ['mens_watch', 'mens_watches'],
    'sunglasses': ['sunglasses'],
    'women_bag': ['women_bag', 'womens_bags'],
    'women_clothing': ['womens_tshirt', 'women_clothing'],
    'womens_watches': ['womens_watches', 'womens_watch'],
    'jewellery': ['jewellery'],
  };

  final List<StreamSubscription<QuerySnapshot<Map<String, dynamic>>>>
  _productSubscriptions = [];

  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>?
  _categorySubscription;

  final Map<String, List<_ProductItem>> _productsByFolder = {};
  final Set<String> _loadedFolders = {};

  List<Map<String, String>> _categories = [
    {
      'id': 'all',
      'categoryId': 'all',
      'folderId': 'all',
      'name': 'All Products',
    },
  ];

  String _selectedCategory = 'all';
  bool _isLoading = false;
  bool _isEditing = false;

  List<_ProductItem> _products = [];
  double _maxPrice = 100000.0;

  @override
  void initState() {
    super.initState();
    _listenToCategories();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _categorySubscription?.cancel();

    for (final subscription in _productSubscriptions) {
      subscription.cancel();
    }

    _productSubscriptions.clear();

    super.dispose();
  }

  // Get folder IDs directly from the selected category.
  List<String> _foldersForCategory(String categoryId) {
    final folders = <String>{};

    final matchingCategories = _categories.where(
          (category) => category['id'] == categoryId,
    );

    if (matchingCategories.isEmpty) {
      final legacy = _legacyCategoryFolderIds[categoryId];

      if (legacy != null) {
        folders.addAll(legacy);
      }

      return folders.toList();
    }

    final category = matchingCategories.first;

    final id = (category['id'] ?? '').trim();
    final actualCategoryId = (category['categoryId'] ?? '').trim();
    final folderId = (category['folderId'] ?? '').trim();

    if (id.isNotEmpty && id != 'all') {
      folders.add(id);
    }

    if (actualCategoryId.isNotEmpty && actualCategoryId != 'all') {
      folders.add(actualCategoryId);
    }

    if (folderId.isNotEmpty && folderId != 'all') {
      folders.add(folderId);
    }

    final legacyById = _legacyCategoryFolderIds[id];

    if (legacyById != null) {
      folders.addAll(legacyById);
    }

    final legacyByCategoryId =
    _legacyCategoryFolderIds[actualCategoryId];

    if (legacyByCategoryId != null) {
      folders.addAll(legacyByCategoryId);
    }

    return folders
        .where((folder) => folder.trim().isNotEmpty)
        .toList();
  }

  // Listen to Firestore categories.
  void _listenToCategories() {
    _categorySubscription?.cancel();

    _categorySubscription = _firestore
        .collection('categories')
        .snapshots()
        .listen(
          (snapshot) {
        if (!mounted) return;

        final newCategories = <Map<String, String>>[
          {
            'id': 'all',
            'categoryId': 'all',
            'folderId': 'all',
            'name': 'All Products',
          },
        ];

        for (final doc in snapshot.docs) {
          final data = doc.data();

          // Missing isActive means active.
          if (data['isActive'] == false) continue;

          final categoryId =
          (data['categoryId'] ?? doc.id).toString().trim();

          final name = (data['name'] ?? doc.id).toString().trim();

          final folderId =
          (data['folderId'] ?? '').toString().trim();

          newCategories.add({
            'id': doc.id,
            'categoryId': categoryId.isEmpty ? doc.id : categoryId,
            'folderId': folderId.isEmpty ? doc.id : folderId,
            'name': name.isEmpty ? doc.id : name,
          });
        }

        newCategories.sort((a, b) {
          if (a['id'] == 'all') return -1;
          if (b['id'] == 'all') return 1;

          return (a['name'] ?? '')
              .toLowerCase()
              .compareTo((b['name'] ?? '').toLowerCase());
        });

        setState(() {
          _categories = newCategories;

          if (!_categories.any(
                (category) => category['id'] == _selectedCategory,
          )) {
            _selectedCategory = 'all';
          }
        });

        _listenToProducts();
      },
      onError: (error) {
        debugPrint('CATEGORY LOAD ERROR: $error');

        _showMessage(
          'Unable to load categories: $error',
          isError: true,
        );
      },
    );
  }

  String _categoryName(String folderId) {
    for (final category in _categories) {
      final categoryId = category['id'];

      if (categoryId == null || categoryId == 'all') continue;

      if (_foldersForCategory(categoryId).contains(folderId)) {
        return category['name'] ?? folderId;
      }
    }

    return folderId;
  }

  bool _matchesCategory(_ProductItem product, String categoryId) {
    if (categoryId == 'all') return true;

    final selectedCategories = _categories.where(
          (category) => category['id'] == categoryId,
    );

    if (selectedCategories.isEmpty) return false;

    final selectedCategory = selectedCategories.first;

    final actualCategoryId =
    (selectedCategory['categoryId'] ?? categoryId)
        .trim()
        .toLowerCase();

    final storedCategoryId =
    (product.data['categoryId'] ?? '')
        .toString()
        .trim()
        .toLowerCase();

    final productFolder = product.folderId.trim().toLowerCase();

    final allowedFolders = _foldersForCategory(categoryId)
        .map((folder) => folder.toLowerCase())
        .toSet();

    if (allowedFolders.contains(productFolder)) return true;

    if (storedCategoryId == categoryId.toLowerCase() ||
        storedCategoryId == actualCategoryId) {
      return true;
    }

    if (allowedFolders.contains(storedCategoryId)) return true;

    return false;
  }

  // Load products from all known legacy and dynamic folders.
  void _listenToProducts() {
    for (final subscription in _productSubscriptions) {
      subscription.cancel();
    }

    _productSubscriptions.clear();

    final folderIds = <String>{};

    // Always include legacy folders.
    for (final folders in _legacyCategoryFolderIds.values) {
      folderIds.addAll(folders);
    }

    // Add folders from Firestore categories.
    for (final category in _categories) {
      final categoryId = category['id'];

      if (categoryId == null || categoryId == 'all') continue;

      folderIds.addAll(_foldersForCategory(categoryId));
    }

    folderIds.removeWhere((folder) => folder.trim().isEmpty);

    if (mounted) {
      setState(() {
        _isLoading = true;
        _products = [];
        _productsByFolder.clear();
        _loadedFolders.clear();
      });
    }

    if (folderIds.isEmpty) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }

      return;
    }

    for (final folderId in folderIds) {
      final subscription = _firestore
          .collection('products')
          .doc(folderId)
          .collection('data')
          .snapshots()
          .listen(
            (snapshot) {
          if (!mounted) return;

          final items = snapshot.docs
              .where((doc) => doc.id != '_product_id_counter')
              .map(
                (doc) => _ProductItem(
              documentId: doc.id,
              folderId: folderId,
              data: doc.data(),
            ),
          )
              .toList();

          _productsByFolder[folderId] = items;
          _loadedFolders.add(folderId);

          _refreshProducts(folderIds.length);
        },
        onError: (error) {
          if (!mounted) return;

          _loadedFolders.add(folderId);

          debugPrint('PRODUCT LOAD ERROR [$folderId]: $error');

          _refreshProducts(folderIds.length);

          _showMessage(
            '$folderId load nahi hua. Console error check karein.',
            isError: true,
          );
        },
      );

      _productSubscriptions.add(subscription);
    }
  }

  void _refreshProducts(int totalFolders) {
    final allProducts = _productsByFolder.values
        .expand((items) => items)
        .toList();

    allProducts.sort(
          (a, b) => a.name.toLowerCase().compareTo(
        b.name.toLowerCase(),
      ),
    );

    if (!mounted) return;

    setState(() {
      _products = allProducts;
      _isLoading = _loadedFolders.length < totalFolders;
    });
  }

  double _priceOf(_ProductItem product) {
    final price = product.data['price'];

    if (price is num) return price.toDouble();

    return double.tryParse(price?.toString() ?? '') ?? 0.0;
  }

  int _stockOf(_ProductItem product) {
    final stock = product.data['stock'];

    return stock is num
        ? stock.toInt()
        : int.tryParse(stock?.toString() ?? '') ?? 0;
  }

  List<_ProductItem> get _filteredProducts {
    final search = _searchController.text.trim().toLowerCase();

    return _products.where((product) {
      final matchesCategory =
      _matchesCategory(product, _selectedCategory);

      final matchesSearch = search.isEmpty ||
          product.name.toLowerCase().contains(search) ||
          product.documentId.toLowerCase().contains(search) ||
          product.folderId.toLowerCase().contains(search) ||
          product.brand.toLowerCase().contains(search);

      final matchesPrice = _priceOf(product) <= _maxPrice;

      return matchesCategory && matchesSearch && matchesPrice;
    }).toList();
  }


  void _showMessage(String message, {bool isError = false}) {
    if (!mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();

    messenger.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: Colors.transparent,
        elevation: 0,
        padding: EdgeInsets.zero,
        duration: const Duration(seconds: 3),
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 18),
        content: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
          decoration: BoxDecoration(
            color: const Color(0xFF171717),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isError
                  ? const Color(0xFFE57373)
                  : const Color(0xFFC6A15B),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.18),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                height: 34,
                width: 34,
                decoration: BoxDecoration(
                  color: isError
                      ? Colors.red.withOpacity(0.13)
                      : const Color(0xFFC6A15B).withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  isError
                      ? Icons.error_outline_rounded
                      : Icons.check_circle_outline_rounded,
                  color: isError
                      ? Colors.red.shade300
                      : const Color(0xFFC6A15B),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      isError ? 'ACTION FAILED' : 'BASIKA SUCCESS',
                      style: TextStyle(
                        color: isError
                            ? Colors.red.shade300
                            : const Color(0xFFC6A15B),
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      message,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.auto_awesome,
                color: const Color(0xFFC6A15B).withOpacity(0.8),
                size: 16,
              ),
            ],
          ),
        ),
      ),
    );
  }


  // EDIT PRODUCT
  Future<void> _editProduct(_ProductItem product) async {
    if (_isEditing) return;

    _isEditing = true;

    final nameController = TextEditingController(text: product.name);

    final priceController = TextEditingController(
      text: product.data['price']?.toString() ?? '',
    );

    final originalPriceController = TextEditingController(
      text: product.data['originalPrice']?.toString() ?? '',
    );

    final colorController = TextEditingController(text: product.color);

    final stockController = TextEditingController(
      text: product.data['stock']?.toString() ?? '0',
    );

    final descriptionController = TextEditingController(
      text: product.data['description']?.toString() ?? '',
    );

    // Existing sizes can be edited, added or deleted.
    final rawSizes = product.data['sizes'];

    final sizesController = TextEditingController(
      text: rawSizes is List
          ? rawSizes.map((size) => size.toString()).join(', ')
          : rawSizes?.toString() ?? '',
    );

    try {
      final formKey = GlobalKey<FormState>();

      final shouldSave = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          return Dialog(
            backgroundColor: _white,
            insetPadding: const EdgeInsets.symmetric(horizontal: 18),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Form(
                  key: formKey,
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'BASIKA',
                          style: TextStyle(
                            color: _gold,
                            fontSize: 11,
                            letterSpacing: 2,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 5),
                        const Text(
                          'Edit Product',
                          style: TextStyle(
                            color: _black,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 20),

                        _editField(
                          'Product Name',
                          nameController,
                        ),

                        _editField(
                          'Selling Price',
                          priceController,
                          isNumber: true,
                        ),

                        _editField(
                          'Original Price',
                          originalPriceController,
                          isNumber: true,
                        ),

                        _editField(
                          'Color',
                          colorController,
                        ),

                        _editField(
                          'Stock Quantity',
                          stockController,
                          isNumber: true,
                          isInteger: true,
                        ),

                        _editField(
                          'Description',
                          descriptionController,
                          maxLines: 4,
                        ),

                        // SIZES FIELD
                        _editField(
                          'Sizes (comma separated)',
                          sizesController,
                          isOptional: true,
                          maxLines: 2,
                        ),

                        const Padding(
                          padding: EdgeInsets.only(
                            left: 4,
                            bottom: 12,
                          ),
                          child: Text(
                            'Example: S, M, L, XL, XXL',
                            style: TextStyle(
                              color: _muted,
                              fontSize: 10,
                            ),
                          ),
                        ),

                        const SizedBox(height: 8),

                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () =>
                                    Navigator.pop(dialogContext, false),
                                child: const Text('CANCEL'),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: _black,
                                  foregroundColor: _gold,
                                ),
                                onPressed: () {
                                  if (formKey.currentState?.validate() ??
                                      false) {
                                    Navigator.pop(dialogContext, true);
                                  }
                                },
                                child: const Text('SAVE CHANGES'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      );

      if (shouldSave == true) {
        final price = double.tryParse(priceController.text.trim());

        final originalPrice =
        double.tryParse(originalPriceController.text.trim());

        final stock = int.tryParse(stockController.text.trim());

        // Convert comma-separated sizes into List<String>.
        final updatedSizes = sizesController.text
            .split(',')
            .map((size) => size.trim())
            .where((size) => size.isNotEmpty)
            .toSet()
            .toList();

        if (price == null || originalPrice == null || stock == null) {
          _showMessage(
            'Please enter valid price and stock values.',
            isError: true,
          );
        } else {
          try {
            await _firestore
                .collection('products')
                .doc(product.folderId)
                .collection('data')
                .doc(product.documentId)
                .update({
              'name': nameController.text.trim(),
              'price': price,
              'originalPrice': originalPrice,
              'color': colorController.text.trim(),
              'stock': stock,
              'description': descriptionController.text.trim(),
              'sizes': updatedSizes,
            });

            _showMessage('Product updated successfully.');
          } catch (e) {
            _showMessage('Update failed: $e', isError: true);
          }
        }
      }
    } finally {
      nameController.dispose();
      priceController.dispose();
      originalPriceController.dispose();
      colorController.dispose();
      stockController.dispose();
      descriptionController.dispose();
      sizesController.dispose();

      _isEditing = false;
    }
  }

  Widget _editField(
      String label,
      TextEditingController controller, {
        bool isNumber = false,
        bool isInteger = false,
        bool isOptional = false,
        int maxLines = 1,
      }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: isNumber
            ? TextInputType.numberWithOptions(decimal: !isInteger)
            : TextInputType.text,
        validator: (value) {
          final text = value?.trim() ?? '';

          if (!isOptional && text.isEmpty) {
            return '$label is required';
          }

          if (isOptional && text.isEmpty) {
            return null;
          }

          if (isNumber && double.tryParse(text) == null) {
            return 'Enter a valid number';
          }

          if (isInteger && int.tryParse(text) == null) {
            return 'Enter a whole number';
          }

          return null;
        },
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: _cream,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 13,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  // DELETE PRODUCT
  Future<void> _deleteProduct(_ProductItem product) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: _white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: const Text(
            'Delete Product?',
            style: TextStyle(
              color: _black,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            'Are you sure you want to delete "${product.name}"? '
                'This action cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('CANCEL'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: _white,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('DELETE'),
            ),
          ],
        );
      },
    );

    if (confirm != true) return;

    try {
      await _firestore
          .collection('products')
          .doc(product.folderId)
          .collection('data')
          .doc(product.documentId)
          .delete();

      _showMessage('Product deleted successfully.');
    } catch (e) {
      _showMessage('Delete failed: $e', isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFF8F8F7),
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isDesktop = constraints.maxWidth >= 1050;

            final isTablet =
                constraints.maxWidth >= 700 &&
                    constraints.maxWidth < 1050;

            if (isDesktop) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    width: 205,
                    child: _buildFilterPanel(),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildProductContent(
                      isDesktop: true,
                      isTablet: false,
                    ),
                  ),
                ],
              );
            }

            return _buildProductContent(
              isDesktop: false,
              isTablet: isTablet,
            );
          },
        ),
      ),
    );
  }

  Widget _buildFilterPanel() {
    final safeMaxPrice = (_maxPrice.isFinite ? _maxPrice : 100000.0)
        .clamp(0.0, 100000.0)
        .toDouble();

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 12),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: _white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Expanded(
                child: Text(
                  'Categories',
                  style: TextStyle(
                    color: _black,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Icon(
                Icons.keyboard_arrow_down_rounded,
                color: _muted,
                size: 18,
              ),
            ],
          ),
          const SizedBox(height: 13),
          Expanded(
            child: ListView(
              children: _categories.map((category) {
                final categoryId = category['id'] ?? 'all';
                final selected = _selectedCategory == categoryId;

                final count = categoryId == 'all'
                    ? _products.length
                    : _products
                    .where((p) => _matchesCategory(p, categoryId))
                    .length;

                return InkWell(
                  onTap: () {
                    setState(() => _selectedCategory = categoryId);
                  },
                  borderRadius: BorderRadius.circular(7),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 9,
                      horizontal: 3,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          selected
                              ? Icons.check_box
                              : Icons.check_box_outline_blank,
                          size: 15,
                          color: selected ? _gold : _muted,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            category['name'] ?? '',
                            style: TextStyle(
                              color: selected ? _black : _muted,
                              fontSize: 10,
                              fontWeight: selected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                          ),
                        ),
                        Text(
                          '$count',
                          style: const TextStyle(
                            color: _muted,
                            fontSize: 9,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const Divider(color: _border),
          const Text(
            'Product Price',
            style: TextStyle(
              color: _black,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Up to ₹${safeMaxPrice.round()}',
            style: const TextStyle(
              color: _gold,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: _gold,
              inactiveTrackColor: _border,
              thumbColor: _gold,
              overlayColor: _gold.withOpacity(0.12),
              trackHeight: 3,
            ),
            child: Slider(
              min: 0,
              max: 100000,
              divisions: 100,
              value: safeMaxPrice,
              onChanged: (value) {
                setState(() => _maxPrice = value);
              },
            ),
          ),
          OutlinedButton(
            onPressed: () {
              setState(() {
                _selectedCategory = 'all';
                _maxPrice = 100000;
                _searchController.clear();
              });
            },
            style: OutlinedButton.styleFrom(
              foregroundColor: _black,
              side: const BorderSide(color: _gold),
              minimumSize: const Size(double.infinity, 36),
            ),
            child: const Text(
              'RESET FILTERS',
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductContent({
    required bool isDesktop,
    required bool isTablet,
  }) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        isDesktop ? 0 : 14,
        isDesktop ? 12 : 14,
        14,
        12,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildPageHeader(isDesktop),
          const SizedBox(height: 15),
          if (!isDesktop) ...[
            _buildMobileCategoryList(),
            const SizedBox(height: 12),
          ],
          _buildToolbar(isDesktop),
          const SizedBox(height: 13),
          Expanded(
            child: _isLoading
                ? const Center(
              child: CircularProgressIndicator(color: _gold),
            )
                : _filteredProducts.isEmpty
                ? _buildEmptyState()
                : LayoutBuilder(
              builder: (context, constraints) {
                final columns =
                isDesktop ? 4 : (isTablet ? 3 : 2);

                return GridView.builder(
                  itemCount: _filteredProducts.length,
                  padding: const EdgeInsets.only(bottom: 8),
                  gridDelegate:
                  SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columns,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 13,
                    childAspectRatio: columns == 4
                        ? 0.76
                        : (columns == 3 ? 0.78 : 0.72),
                  ),
                  itemBuilder: (context, index) =>
                      _buildProductCard(_filteredProducts[index]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPageHeader(bool isDesktop) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'PRODUCT MANAGEMENT',
                style: TextStyle(
                  color: _gold,
                  fontSize: 9,
                  letterSpacing: 2,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Product Grid',
                style: TextStyle(
                  color: _black,
                  fontSize: isDesktop ? 23 : 21,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 3),
              const Text(
                'View and manage all BASIKA products easily.',
                style: TextStyle(color: _muted, fontSize: 10),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 11,
            vertical: 8,
          ),
          decoration: BoxDecoration(
            color: _white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: _border),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.inventory_2_outlined,
                color: _gold,
                size: 15,
              ),
              const SizedBox(width: 6),
              Text(
                '${_products.length} Products',
                style: const TextStyle(
                  color: _black,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMobileCategoryList() {
    return SizedBox(
      height: 37,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 7),
        itemBuilder: (context, index) {
          final category = _categories[index];
          final categoryId = category['id'] ?? 'all';
          final selected = _selectedCategory == categoryId;

          return InkWell(
            onTap: () {
              setState(() => _selectedCategory = categoryId);
            },
            borderRadius: BorderRadius.circular(8),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected ? _black : _white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: selected ? _black : _border,
                ),
              ),
              child: Text(
                category['name'] ?? '',
                style: TextStyle(
                  color: selected ? _gold : _muted,
                  fontSize: 10,
                  fontWeight:
                  selected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildToolbar(bool isDesktop) {
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 43,
            child: TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              style: const TextStyle(
                color: _black,
                fontSize: 11,
              ),
              decoration: InputDecoration(
                hintText: 'Search product...',
                hintStyle: const TextStyle(
                  color: _muted,
                  fontSize: 11,
                ),
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  color: _muted,
                  size: 19,
                ),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                  onPressed: () {
                    _searchController.clear();
                    setState(() {});
                  },
                  icon: const Icon(Icons.close, size: 16),
                )
                    : null,
                filled: true,
                fillColor: _white,
                contentPadding:
                const EdgeInsets.symmetric(vertical: 9),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(9),
                  borderSide: const BorderSide(color: _border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(9),
                  borderSide: const BorderSide(color: _border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(9),
                  borderSide: const BorderSide(color: _gold),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Container(
          height: 42,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: _white,
            borderRadius: BorderRadius.circular(9),
            border: Border.all(color: _border),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.filter_list_rounded,
                size: 16,
                color: _black,
              ),
              const SizedBox(width: 4),
              Text(
                '${_filteredProducts.length}',
                style: const TextStyle(
                  color: _black,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        if (isDesktop) ...[
          const SizedBox(width: 8),
          SizedBox(
            height: 42,
            child: ElevatedButton.icon(
              onPressed: widget.onAddProduct,
              style: ElevatedButton.styleFrom(
                backgroundColor: _gold,
                foregroundColor: _white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 13),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(9),
                ),
              ),
              icon: const Icon(Icons.add, size: 17),
              label: const Text(
                'Create Product',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildProductCard(_ProductItem product) {
    final imageUrl = product.data['imageUrl']?.toString() ?? '';
    final stock = _stockOf(product);
    final lowStock = stock <= 5;

    return Container(
      decoration: BoxDecoration(
        color: _white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.035),
            blurRadius: 7,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 6,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Container(
                  color: const Color(0xFFF1F0ED),
                  child: imageUrl.isEmpty
                      ? const Center(
                    child: Icon(
                      Icons.image_outlined,
                      color: _muted,
                      size: 32,
                    ),
                  )
                      : Image.network(
                    imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const Center(
                      child: Icon(
                        Icons.broken_image_outlined,
                        color: _muted,
                        size: 30,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 7,
                  left: 7,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: _black.withOpacity(0.88),
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Text(
                      _categoryName(product.folderId).toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: _gold,
                        fontSize: 7,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 7,
                  right: 7,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: lowStock
                          ? Colors.red.shade800
                          : const Color(0xFF243C2C),
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Text(
                      'STOCK $stock',
                      style: const TextStyle(
                        color: _white,
                        fontSize: 7,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 4,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(9, 7, 9, 7),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name.isEmpty
                        ? 'Unnamed Product'
                        : product.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: _black,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    product.data['description']?.toString() ?? '',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: _muted,
                      fontSize: 8,
                      height: 1.2,
                    ),
                  ),
                  const Spacer(),
                  Row(
                    children: [
                      const Text(
                        '₹',
                        style: TextStyle(
                          color: _gold,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 2),
                      Expanded(
                        child: Text(
                          product.data['price']?.toString() ?? '0',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: _black,
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 27,
                          child: ElevatedButton.icon(
                            onPressed: () => _editProduct(product),
                            icon: const Icon(
                              Icons.edit_outlined,
                              size: 11,
                            ),
                            label: const Text(
                              'EDIT',
                              style: TextStyle(
                                fontSize: 8,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _black,
                              foregroundColor: _gold,
                              elevation: 0,
                              padding: EdgeInsets.zero,
                              minimumSize: Size.zero,
                              tapTargetSize:
                              MaterialTapTargetSize.shrinkWrap,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 5),
                      SizedBox(
                        height: 27,
                        width: 30,
                        child: OutlinedButton(
                          onPressed: () => _deleteProduct(product),
                          style: OutlinedButton.styleFrom(
                            padding: EdgeInsets.zero,
                            foregroundColor: Colors.red.shade700,
                            side: BorderSide(
                              color: Colors.red.shade200,
                            ),
                            minimumSize: Size.zero,
                            tapTargetSize:
                            MaterialTapTargetSize.shrinkWrap,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                          child: const Icon(
                            Icons.delete_outline_rounded,
                            size: 15,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            height: 70,
            width: 70,
            decoration: BoxDecoration(
              color: _black,
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Icon(
              Icons.inventory_2_outlined,
              size: 32,
              color: _gold,
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'No Products Found',
            style: TextStyle(
              color: _black,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Try another search or category.',
            style: TextStyle(color: _muted, fontSize: 11),
          ),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: () {
              _searchController.clear();

              setState(() {
                _selectedCategory = 'all';
                _maxPrice = 100000;
              });
            },
            icon: const Icon(
              Icons.refresh_rounded,
              color: _gold,
            ),
            label: const Text(
              'CLEAR FILTERS',
              style: TextStyle(
                color: _black,
                fontWeight: FontWeight.bold,
              ),
            ),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: _gold),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProductItem {
  final String documentId;
  final String folderId;
  final Map<String, dynamic> data;

  const _ProductItem({
    required this.documentId,
    required this.folderId,
    required this.data,
  });

  String get name => data['name']?.toString() ?? '';

  String get color => data['color']?.toString() ?? '';

  String get brand => data['brand']?.toString() ?? '';
}
