
import 'dart:convert';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;

// -------------- UPLOAD PRODUCT FROM ADMIN -------------------

class AdminAddProductScreen extends StatefulWidget {
  final bool embedded;

  const AdminAddProductScreen({
    super.key,
    this.embedded = false,
  });

  @override
  State<AdminAddProductScreen> createState() =>
      _AdminAddProductScreenState();
}

class _AdminAddProductScreenState extends State<AdminAddProductScreen> {
  static const String cloudName = 'dya2nw85';
  static const String uploadPreset = 'product_images';

  // BASIKA WHITE / CREAM / GOLD THEME
  static const Color ink = Color(0xFF29271F);
  static const Color inkSoft = Colors.white;
  static const Color gold = Color(0xFFC6A15B);
  static const Color goldLight = Color(0xFFB18A43);
  static const Color paper = Color(0xFF29271F);
  static const Color muted = Color(0xFF858074);

  static const Color cream = Color(0xFFF6F3EC);
  static const Color lightCream = Color(0xFFFAF8F2);
  static const Color borderColor = Color(0xFFE8E1D3);

  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get categoriesCollection =>
      firestore.collection('categories');

  final nameController = TextEditingController();
  final descriptionController = TextEditingController();
  final priceController = TextEditingController();
  final originalPriceController = TextEditingController();
  final stockController = TextEditingController();
  final colorController = TextEditingController();

  final ImagePicker picker = ImagePicker();

  XFile? selectedImage;
  Uint8List? selectedImageBytes;

  bool uploading = false;

  String? selectedCategoryId;

  final List<String> selectedSizes = [];

  // Dynamic category cache.
  Map<String, Map<String, dynamic>> loadedCategories = {};

  Map<String, dynamic>? get selectedCategoryData {
    if (selectedCategoryId == null) return null;
    return loadedCategories[selectedCategoryId!];
  }

  String? get selectedCategoryName {
    return selectedCategoryData?['name']?.toString();
  }

  bool get hasSizeSelection {
    final sizes = selectedCategoryData?['sizes'];
    return sizes is List && sizes.isNotEmpty;
  }

  List<String> get currentSizeOptions {
    final sizes = selectedCategoryData?['sizes'];

    if (sizes is List) {
      return sizes.map((e) => e.toString()).toList();
    }

    return [];
  }

  @override
  void dispose() {
    nameController.dispose();
    descriptionController.dispose();
    priceController.dispose();
    originalPriceController.dispose();
    stockController.dispose();
    colorController.dispose();
    super.dispose();
  }

  // --------------------------------------------------
  // CATEGORY NORMALIZATION
  // SUPPORTS OLD + NEW CATEGORY STRUCTURES
  // --------------------------------------------------

  Map<String, dynamic> normalizeCategory(
      String documentId,
      Map<String, dynamic> raw,
      ) {
    final data = Map<String, dynamic>.from(raw);

    final categoryId = (
        data['categoryId'] ??
            data['id'] ??
            data['slug'] ??
            documentId
    ).toString().trim();

    final folderId = (
        data['folderId'] ??
            data['categoryId'] ??
            data['id'] ??
            data['slug'] ??
            documentId
    ).toString().trim();

    final idPrefix = (
        data['idPrefix'] ??
            data['categoryId'] ??
            data['id'] ??
            data['slug'] ??
            documentId
    ).toString().trim();

    final name = (data['name'] ?? '').toString().trim();

    // New categories use isActive.
    // Old categories use enabled.
    bool isActive = true;

    if (data['isActive'] is bool) {
      isActive = data['isActive'] as bool;
    } else if (data['enabled'] is bool) {
      isActive = data['enabled'] as bool;
    }

    final rawSizes = data['sizes'];

    final sizes = rawSizes is List
        ? rawSizes.map((e) => e.toString()).toList()
        : <String>[];

    return {
      ...data,
      'documentId': documentId,
      'name': name,
      'categoryId': categoryId,
      'folderId': folderId,
      'idPrefix': idPrefix,
      'isActive': isActive,
      'sizes': sizes,
    };
  }

  // --------------------------------------------------
  // IMAGE PICKER
  // --------------------------------------------------

  Future<void> pickImage() async {
    try {
      final image = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 90,
        maxWidth: 1800,
      );

      if (image == null) return;

      final bytes = await image.readAsBytes();

      if (!mounted) return;

      setState(() {
        selectedImage = image;
        selectedImageBytes = bytes;
      });
    } catch (e) {
      if (!mounted) return;
      showMessage('Unable to select image: $e', isError: true);
    }
  }

  // --------------------------------------------------
  // SNACKBAR
  // --------------------------------------------------


  void showMessage(String message, {bool isError = false}) {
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


  // --------------------------------------------------
  // CLOUDINARY IMAGE UPLOAD
  // --------------------------------------------------

  Future<Map<String, dynamic>> uploadImage() async {
    final category = selectedCategoryData;

    if (selectedImage == null || category == null) {
      throw Exception('Please select a category and product image.');
    }

    final folderId = category['folderId'].toString();

    final bytes =
        selectedImageBytes ?? await selectedImage!.readAsBytes();

    final uri = Uri.parse(
      'https://api.cloudinary.com/v1_1/$cloudName/image/upload',
    );

    final request = http.MultipartRequest('POST', uri);

    request.fields['upload_preset'] = uploadPreset;
    request.fields['folder'] = folderId;

    request.files.add(
      http.MultipartFile.fromBytes(
        'file',
        bytes,
        filename: selectedImage!.name,
      ),
    );

    final response = await request.send();
    final responseBody = await response.stream.bytesToString();

    final dynamic decoded = jsonDecode(responseBody);

    if (decoded is! Map<String, dynamic>) {
      throw Exception('Invalid Cloudinary response.');
    }

    if (response.statusCode != 200) {
      final error = decoded['error'];

      throw Exception(
        error is Map
            ? error['message'] ?? 'Cloudinary image upload failed.'
            : 'Cloudinary image upload failed.',
      );
    }

    final imageUrl = decoded['secure_url'];
    final publicId = decoded['public_id'];

    if (imageUrl == null || publicId == null) {
      throw Exception('Cloudinary did not return image details.');
    }

    return {
      'imageUrl': imageUrl.toString(),
      'publicId': publicId.toString(),
    };
  }

  // --------------------------------------------------
  // EXISTING PRODUCT NUMBER
  // --------------------------------------------------

  Future<int> getExistingHighestNumber({
    required CollectionReference<Map<String, dynamic>> dataCollection,
    required String idPrefix,
  }) async {
    final snapshot = await dataCollection.get();

    int highestNumber = 0;
    final prefix = '${idPrefix}_';

    for (final document in snapshot.docs) {
      if (!document.id.startsWith(prefix)) continue;

      final number = int.tryParse(
        document.id.substring(prefix.length),
      );

      if (number != null && number > highestNumber) {
        highestNumber = number;
      }
    }

    return highestNumber;
  }

  // --------------------------------------------------
  // SAVE PRODUCT WITH AUTO ID
  // --------------------------------------------------

  Future<String> saveProductWithAutoId({
    required String folderId,
    required String categoryId,
    required String categoryName,
    required String idPrefix,
    required String imageUrl,
    required String publicId,
    required double price,
    required double originalPrice,
    required int stock,
    required String color,
    required List<String> sizes,
  }) async {
    final dataCollection = firestore
        .collection('products')
        .doc(folderId)
        .collection('data');

    final counterRef = dataCollection.doc('_product_id_counter');

    final existingHighestNumber = await getExistingHighestNumber(
      dataCollection: dataCollection,
      idPrefix: idPrefix,
    );

    String generatedProductId = '';

    await firestore.runTransaction((transaction) async {
      final counterSnapshot = await transaction.get(counterRef);

      final savedNumber =
      counterSnapshot.data()?['lastProductNumber'];

      final counterNumber =
      savedNumber is num ? savedNumber.toInt() : 0;

      final lastNumber = counterNumber > existingHighestNumber
          ? counterNumber
          : existingHighestNumber;

      final nextNumber = lastNumber + 1;

      generatedProductId =
      '${idPrefix}_${nextNumber.toString().padLeft(3, '0')}';

      final productRef = dataCollection.doc(generatedProductId);

      transaction.set(
        counterRef,
        {'lastProductNumber': nextNumber},
        SetOptions(merge: true),
      );

      transaction.set(productRef, {
        'id': generatedProductId,
        'productId': generatedProductId,
        'name': nameController.text.trim(),
        'description': descriptionController.text.trim(),
        'brand': 'BASIKA',
        'color': color,
        'originalPrice': originalPrice,
        'price': price,
        'stock': stock,
        'rating': 4.1,
        'sizes': sizes,
        'category': categoryName,
        'categoryName': categoryName,
        'categoryId': categoryId,
        'folderId': folderId,
        'imageUrl': imageUrl,
        'publicId': publicId,
        'isFeatured': false,
        'isActive': true,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });

    return generatedProductId;
  }

  // --------------------------------------------------
  // REVALIDATE CATEGORY BEFORE SAVING
  // SUPPORTS OLD + NEW CATEGORY STRUCTURES
  // --------------------------------------------------


  Future<Map<String, dynamic>> verifySelectedCategory() async {
    final documentId = selectedCategoryId;

    if (documentId == null) {
      throw Exception('Please select a product category.');
    }

    final categorySnapshot =
    await categoriesCollection.doc(documentId).get();

    if (!categorySnapshot.exists) {
      throw Exception('Selected category no longer exists.');
    }

    final rawData = categorySnapshot.data();

    if (rawData == null) {
      throw Exception('Invalid category data.');
    }

    final category = normalizeCategory(documentId, rawData);

    // Missing isActive means active.
    // Only explicitly false categories are inactive.
    if (category['isActive'] == false) {
      throw Exception('Selected category is inactive.');
    }

    for (final field in [
      'name',
      'categoryId',
      'folderId',
      'idPrefix',
    ]) {
      final value = category[field];

      if (value is! String || value.trim().isEmpty) {
        throw Exception(
          'Category has invalid $field information.',
        );
      }
    }

    // Refresh cache with latest Firestore data.
    loadedCategories[documentId] = category;

    return category;
  }

  // --------------------------------------------------
  // SAVE PRODUCT
  // --------------------------------------------------

  Future<void> saveProduct() async {
    if (nameController.text.trim().isEmpty ||
        descriptionController.text.trim().isEmpty ||
        priceController.text.trim().isEmpty ||
        stockController.text.trim().isEmpty ||
        colorController.text.trim().isEmpty ||
        selectedCategoryId == null ||
        selectedImage == null) {
      showMessage(
        'Please complete all required fields and select an image.',
        isError: true,
      );
      return;
    }

    final price = double.tryParse(priceController.text.trim());

    final originalPriceText = originalPriceController.text.trim();

    final originalPrice = originalPriceText.isEmpty
        ? price
        : double.tryParse(originalPriceText);

    final stock = int.tryParse(stockController.text.trim());

    if (price == null ||
        price <= 0 ||
        originalPrice == null ||
        originalPrice <= 0 ||
        stock == null ||
        stock < 0) {
      showMessage(
        'Enter valid selling price, original price and stock.',
        isError: true,
      );
      return;
    }

    if (originalPrice < price) {
      showMessage(
        'Original price cannot be less than selling price.',
        isError: true,
      );
      return;
    }

    setState(() => uploading = true);

    try {
      // Get the latest category information.
      final category = await verifySelectedCategory();

      final categoryName = category['name'].toString();
      final folderId = category['folderId'].toString();
      final categoryId = category['categoryId'].toString();
      final idPrefix = category['idPrefix'].toString();

      final availableSizes = category['sizes'] is List
          ? (category['sizes'] as List)
          .map((e) => e.toString())
          .toList()
          : <String>[];

      // Only save sizes that belong to this category.
      final productSizes = availableSizes.isNotEmpty
          ? selectedSizes
          .where((size) => availableSizes.contains(size))
          .toList()
          : <String>[];

      final finalSizes =
      productSizes.isNotEmpty ? productSizes : <String>['Free Size'];

      final imageResult = await uploadImage();

      final productId = await saveProductWithAutoId(
        folderId: folderId,
        categoryId: categoryId,
        categoryName: categoryName,
        idPrefix: idPrefix,
        imageUrl: imageResult['imageUrl'] as String,
        publicId: imageResult['publicId'] as String,
        price: price,
        originalPrice: originalPrice,
        stock: stock,
        color: colorController.text.trim(),
        sizes: finalSizes,
      );

      if (!mounted) return;

      showMessage('Product uploaded successfully • $productId');

      nameController.clear();
      descriptionController.clear();
      priceController.clear();
      originalPriceController.clear();
      stockController.clear();
      colorController.clear();

      setState(() {
        selectedImage = null;
        selectedImageBytes = null;
        selectedCategoryId = null;
        selectedSizes.clear();
      });
    } catch (e) {
      if (!mounted) return;

      showMessage(
        'Upload failed: ${e.toString().replaceFirst('Exception: ', '')}',
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() => uploading = false);
      }
    }
  }

  // --------------------------------------------------
  // FIELD DECORATION
  // --------------------------------------------------

  InputDecoration fieldDecoration(
      String label, {
        String? hint,
        IconData? icon,
      }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: icon == null
          ? null
          : Icon(icon, size: 19, color: gold),
      labelStyle: const TextStyle(
        color: muted,
        fontSize: 13,
      ),
      hintStyle: const TextStyle(
        color: Color(0xFFAAA497),
        fontSize: 13,
      ),
      filled: true,
      fillColor: lightCream,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 17,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(color: borderColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(color: borderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(
          color: gold,
          width: 1.5,
        ),
      ),
    );
  }

  // --------------------------------------------------
  // TEXT FIELD
  // --------------------------------------------------

  Widget buildField({
    required String label,
    required TextEditingController controller,
    String? hint,
    IconData? icon,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      enabled: !uploading,
      keyboardType: keyboardType,
      maxLines: maxLines,
      style: const TextStyle(
        color: ink,
        fontSize: 14,
        height: 1.45,
      ),
      decoration: fieldDecoration(
        label,
        hint: hint,
        icon: icon,
      ),
    );
  }

  // --------------------------------------------------
  // SECTION HEADING
  // --------------------------------------------------

  Widget sectionHeading(
      String number,
      String title,
      String subtitle,
      ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 36,
          height: 36,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: gold.withOpacity(0.12),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: gold.withOpacity(0.35),
            ),
          ),
          child: Text(
            number,
            style: const TextStyle(
              color: gold,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: ink,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: const TextStyle(
                  color: muted,
                  fontSize: 11.5,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // --------------------------------------------------
  // IMAGE PANEL
  // --------------------------------------------------

  Widget buildImagePanel() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.035),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'PRODUCT VISUAL',
            style: TextStyle(
              color: gold,
              fontSize: 10,
              letterSpacing: 2.2,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 14),
          AspectRatio(
            aspectRatio: 0.88,
            child: Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: const Color(0xFFFAF8F2),
                borderRadius: BorderRadius.circular(17),
                border: Border.all(
                  color: const Color(0xFFE8E1D3),
                ),
              ),
              child: selectedImageBytes != null
                  ? Image.memory(
                selectedImageBytes!,
                fit: BoxFit.contain,
              )
                  : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 74,
                    height: 74,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: gold.withOpacity(0.10),
                      border: Border.all(
                        color: gold.withOpacity(0.35),
                      ),
                    ),
                    child: const Icon(
                      Icons.add_photo_alternate_outlined,
                      color: gold,
                      size: 32,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Your product image',
                    style: TextStyle(
                      color: Color(0xFF29271F),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'A clean image makes it shine',
                    style: TextStyle(
                      color: Color(0xFF858074),
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton.icon(
              onPressed: uploading ? null : pickImage,
              icon: const Icon(
                Icons.cloud_upload_outlined,
                size: 18,
              ),
              label: Text(
                selectedImage == null
                    ? 'CHOOSE PRODUCT IMAGE'
                    : 'CHANGE IMAGE',
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: goldLight,
                side: const BorderSide(color: gold, width: 1),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                textStyle: const TextStyle(
                  fontSize: 10.5,
                  letterSpacing: 1.1,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          if (selectedImage != null) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(
                  Icons.check_circle,
                  color: Color(0xFF82B78C),
                  size: 16,
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: Text(
                    selectedImage!.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFF9BC7A1),
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: gold.withOpacity(0.07),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: gold.withOpacity(0.18),
              ),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.tips_and_updates_outlined,
                  color: gold,
                  size: 17,
                ),
                SizedBox(width: 9),
                Expanded(
                  child: Text(
                    'For a premium storefront, use a bright, clear product photo with a simple background.',
                    style: TextStyle(
                      color: Color(0xFF858074),
                      fontSize: 11,
                      height: 1.45,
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

  // --------------------------------------------------
  // LIVE FIRESTORE CATEGORY DROPDOWN
  // SUPPORTS OLD + NEW CATEGORIES
  // --------------------------------------------------

  Widget buildCategoryDropdown() {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      // IMPORTANT:
      // Do not filter only by isActive.
      // Old categories use "enabled".
      stream: categoriesCollection.snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return InputDecorator(
            decoration: fieldDecoration(
              'Product category',
              icon: Icons.category_outlined,
            ),
            child: Text(
              'Unable to load categories: ${snapshot.error}',
              style: const TextStyle(
                color: Colors.red,
                fontSize: 12,
              ),
            ),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return InputDecorator(
            decoration: fieldDecoration(
              'Product category',
              icon: Icons.category_outlined,
            ),
            child: const Row(
              children: [
                SizedBox(
                  height: 17,
                  width: 17,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: gold,
                  ),
                ),
                SizedBox(width: 10),
                Text('Loading categories...'),
              ],
            ),
          );
        }

        final docs = snapshot.data?.docs ?? [];

        final categoriesMap = <String, Map<String, dynamic>>{};

        for (final doc in docs) {
          final category = normalizeCategory(doc.id, doc.data());

          // Skip categories without a name.
          if (category['name'].toString().trim().isEmpty) {
            continue;
          }

          // Skip inactive categories.
          if (category['isActive'] != true) {
            continue;
          }

          // Skip incomplete category details.
          if (category['categoryId'].toString().isEmpty ||
              category['folderId'].toString().isEmpty ||
              category['idPrefix'].toString().isEmpty) {
            continue;
          }

          categoriesMap[doc.id] = category;
        }

        final validDocs = docs
            .where((doc) => categoriesMap.containsKey(doc.id))
            .toList();

        validDocs.sort((a, b) {
          final nameA =
          categoriesMap[a.id]!['name'].toString().toLowerCase();

          final nameB =
          categoriesMap[b.id]!['name'].toString().toLowerCase();

          return nameA.compareTo(nameB);
        });

        // Replace cache safely.
        loadedCategories = categoriesMap;

        // Reset selection if selected category was deleted or disabled.
        if (selectedCategoryId != null &&
            !categoriesMap.containsKey(selectedCategoryId)) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;

            setState(() {
              selectedCategoryId = null;
              selectedSizes.clear();
            });
          });
        }

        if (validDocs.isEmpty) {
          return InputDecorator(
            decoration: fieldDecoration(
              'Product category',
              icon: Icons.category_outlined,
            ),
            child: const Text(
              'No active categories found. Please add a category first.',
              style: TextStyle(
                color: muted,
                fontSize: 12,
              ),
            ),
          );
        }

        return DropdownButtonFormField<String>(
          value: categoriesMap.containsKey(selectedCategoryId)
              ? selectedCategoryId
              : null,
          isExpanded: true,
          dropdownColor: Colors.white,
          style: const TextStyle(
            color: ink,
            fontSize: 14,
          ),
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: gold,
          ),
          decoration: fieldDecoration(
            'Product category',
            hint: 'Choose the right category',
            icon: Icons.category_outlined,
          ),
          items: validDocs.map((doc) {
            final category = categoriesMap[doc.id]!;

            return DropdownMenuItem<String>(
              value: doc.id,
              child: Text(
                category['name'].toString(),
                style: const TextStyle(color: ink),
              ),
            );
          }).toList(),
          onChanged: uploading
              ? null
              : (value) {
            setState(() {
              selectedCategoryId = value;
              selectedSizes.clear();
            });
          },
        );
      },
    );
  }

  // --------------------------------------------------
  // SIZE SELECTOR
  // --------------------------------------------------

  Widget buildSizeSelector() {
    if (!hasSizeSelection) {
      return const SizedBox.shrink();
    }

    final options = currentSizeOptions;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Available sizes',
          style: TextStyle(
            color: paper,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 5),
        const Text(
          'Optional · Select all sizes available for this product',
          style: TextStyle(
            color: muted,
            fontSize: 11,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 9,
          runSpacing: 9,
          children: options.map((size) {
            final isSelected = selectedSizes.contains(size);

            return FilterChip(
              label: Text(size),
              selected: isSelected,
              onSelected: uploading
                  ? null
                  : (selected) {
                setState(() {
                  if (selected) {
                    if (!selectedSizes.contains(size)) {
                      selectedSizes.add(size);
                    }
                  } else {
                    selectedSizes.remove(size);
                  }
                });
              },
              showCheckmark: false,
              backgroundColor: lightCream,
              selectedColor: gold,
              side: BorderSide(
                color: isSelected ? gold : borderColor,
              ),
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : ink,
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(9),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  // --------------------------------------------------
  // PRODUCT FORM PANEL
  // --------------------------------------------------

  Widget buildFormPanel() {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.035),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          sectionHeading(
            '01',
            'Product details',
            'Give your product a name and a clear description.',
          ),

          const SizedBox(height: 20),

          buildCategoryDropdown(),

          const SizedBox(height: 14),

          buildField(
            label: 'Product name',
            controller: nameController,
            hint: 'e.g. Classic Everyday Tote Bag',
            icon: Icons.shopping_bag_outlined,
          ),

          const SizedBox(height: 14),

          buildField(
            label: 'Product description',
            controller: descriptionController,
            hint: 'Describe the material, style and key features...',
            icon: Icons.notes_rounded,
            maxLines: 4,
          ),

          const SizedBox(height: 14),

          buildField(
            label: 'Colour',
            controller: colorController,
            hint: 'e.g. Black, Beige, Grey',
            icon: Icons.palette_outlined,
          ),

          if (hasSizeSelection) ...[
            const SizedBox(height: 20),
            buildSizeSelector(),
          ],

          const SizedBox(height: 25),

          Container(
            height: 1,
            color: borderColor,
          ),

          const SizedBox(height: 22),

          sectionHeading(
            '02',
            'Pricing & inventory',
            'Set your selling price and available stock.',
          ),

          const SizedBox(height: 20),

          LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxWidth < 420;

              final fields = [
                buildField(
                  label: 'Selling price (₹)',
                  controller: priceController,
                  hint: '0.00',
                  icon: Icons.currency_rupee_rounded,
                  keyboardType:
                  const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                ),
                buildField(
                  label: 'Original price (₹)',
                  controller: originalPriceController,
                  hint: 'Optional',
                  icon: Icons.sell_outlined,
                  keyboardType:
                  const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                ),
              ];

              if (compact) {
                return Column(
                  children: [
                    fields[0],
                    const SizedBox(height: 13),
                    fields[1],
                  ],
                );
              }

              return Row(
                children: [
                  Expanded(child: fields[0]),
                  const SizedBox(width: 12),
                  Expanded(child: fields[1]),
                ],
              );
            },
          ),

          const SizedBox(height: 13),

          buildField(
            label: 'Stock quantity',
            controller: stockController,
            hint: 'Available units',
            icon: Icons.inventory_2_outlined,
            keyboardType: TextInputType.number,
          ),

          const SizedBox(height: 24),

          Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: const Color(0xFFF5F3EB),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: borderColor,
              ),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.verified_user_outlined,
                  color: gold,
                  size: 18,
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Your product will be saved in its selected category collection.',
                    style: TextStyle(
                      color: muted,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          SizedBox(
            width: double.infinity,
            height: 55,
            child: ElevatedButton(
              onPressed: uploading ? null : saveProduct,
              style: ElevatedButton.styleFrom(
                backgroundColor: gold,
                disabledBackgroundColor: const Color(0xFF8D7B55),
                foregroundColor: ink,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                ),
              ),
              child: uploading
                  ? const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 19,
                    height: 19,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: ink,
                    ),
                  ),
                  SizedBox(width: 12),
                  Text(
                    'UPLOADING PRODUCT...',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1,
                    ),
                  ),
                ],
              )
                  : const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.auto_awesome_outlined,
                    size: 19,
                  ),
                  SizedBox(width: 10),
                  Text(
                    'PUBLISH PRODUCT',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.25,
                      fontSize: 12,
                    ),
                  ),
                  SizedBox(width: 8),
                  Icon(
                    Icons.arrow_forward_rounded,
                    size: 18,
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 10),

          const Center(
            child: Text(
              'BASIKA  ·  ADMIN PRODUCT STUDIO',
              style: TextStyle(
                color: Color(0xFF77736B),
                fontSize: 9,
                letterSpacing: 1.7,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // MAIN BUILD
  // --------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final pageBody = Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFFAF8F2),
            Color(0xFFF6F3EC),
          ],
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 900;

          return SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: constraints.maxWidth < 600 ? 14 : 28,
              vertical: 22,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1180),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'CREATE SOMETHING BEAUTIFUL',
                      style: TextStyle(
                        color: gold,
                        fontSize: 10,
                        letterSpacing: 2.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),

                    const SizedBox(height: 8),

                    const Text(
                      'Bring your next bestseller to life.',
                      style: TextStyle(
                        color: ink,
                        fontSize: 25,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.5,
                      ),
                    ),

                    const SizedBox(height: 7),

                    const Text(
                      'Add the details below and publish it to your BASIKA storefront.',
                      style: TextStyle(
                        color: muted,
                        fontSize: 12,
                        height: 1.5,
                      ),
                    ),

                    const SizedBox(height: 24),

                    if (wide)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: 330,
                            child: buildImagePanel(),
                          ),
                          const SizedBox(width: 20),
                          Expanded(
                            child: buildFormPanel(),
                          ),
                        ],
                      )
                    else
                      Column(
                        children: [
                          buildImagePanel(),
                          const SizedBox(height: 16),
                          buildFormPanel(),
                        ],
                      ),

                    const SizedBox(height: 25),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );

    if (widget.embedded) {
      return pageBody;
    }

    return Scaffold(
      backgroundColor: ink,
      appBar: AppBar(
        backgroundColor: ink,
        foregroundColor: paper,
        elevation: 0,
        centerTitle: false,
        titleSpacing: 8,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Add New Product',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: paper,
              ),
            ),
            SizedBox(height: 2),
            Text(
              'BASIKA  /  PRODUCT STUDIO',
              style: TextStyle(
                fontSize: 9,
                color: gold,
                letterSpacing: 1.8,
              ),
            ),
          ],
        ),
      ),
      body: pageBody,
    );
  }
}
