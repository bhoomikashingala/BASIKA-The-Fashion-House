
import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../bottombar/bottom_navigation.dart';
import '../bottombar/cart_page.dart';
import '../bottombar/categories_page.dart';
import '../bottombar/profile_page.dart';
import '../bottombar/home_wishlist_page.dart';
import '../onboarding/onboarding_screen.dart';
import '../profile_service.dart';
import '../services/auth_service.dart';
import 'home_main_page.dart';
import 'home_product_details.dart';
import 'home_status_view.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ProfileService profileService = ProfileService();
  final AuthService authService = AuthService();

  static const Color gold = Color(0xFFC6A15B);
  static const Color black = Color(0xFF171613);

  int selectedIndex = 0;
  String selectedCategory = 'All';
  String searchText = '';

  final TextEditingController searchController = TextEditingController();

  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  final FirebaseAuth auth = FirebaseAuth.instance;

  final GlobalKey _cartIconInactiveKey = GlobalKey();
  final GlobalKey _cartIconActiveKey = GlobalKey();

  List<String> categories = ['All'];

  List<Map<String, dynamic>> _activeCategories = [];

  CollectionReference<Map<String, dynamic>> get productsRef =>
      firestore.collection('products');

  final Map<String, List<QueryDocumentSnapshot<Map<String, dynamic>>>>
  _latestProductsByCategory = {};

  final Set<String> _receivedInitialProductSnapshots = {};

  final Map<String,
      StreamSubscription<QuerySnapshot<Map<String, dynamic>>>>
  _productSubscriptions = {};

  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>?
  _categorySubscription;

  late final StreamController<
      List<QueryDocumentSnapshot<Map<String, dynamic>>>>
  _productsController;

  late final Stream<List<QueryDocumentSnapshot<Map<String, dynamic>>>>
  productsStream = Stream.multi((controller) {
    final subscription = _productsController.stream.listen(
      controller.add,
      onError: controller.addError,
    );

    controller.onCancel = subscription.cancel;
  });

  bool get isDark =>
      Theme.of(context).brightness == Brightness.dark;

  Color get primaryText =>
      isDark ? Colors.white : black;

  Color get secondaryText =>
      isDark ? Colors.white70 : Colors.black54;

  Color get cardColor => Theme.of(context).cardColor;

  Color get borderColor => isDark
      ? Colors.white.withValues(alpha: 0.12)
      : const Color(0xFFE9E2D6);

  // ============================================================
  // LUXURY BACKGROUND DECORATION
  // ============================================================

  Widget buildLuxuryBackground() {
    final dark = isDark;

    return Positioned.fill(
      child: IgnorePointer(
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // Main upper-right gold circle
            Positioned(
              top: -115,
              right: -105,
              child: Container(
                width: 270,
                height: 270,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: gold.withValues(
                    alpha: dark ? 0.10 : 0.12,
                  ),
                ),
              ),
            ),

            // Secondary upper-right circle
            Positioned(
              top: 65,
              right: -155,
              child: Container(
                width: 230,
                height: 230,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: gold.withValues(
                    alpha: dark ? 0.045 : 0.055,
                  ),
                ),
              ),
            ),

            // Bottom-left subtle circle
            Positioned(
              bottom: 100,
              left: -135,
              child: Container(
                width: 220,
                height: 220,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: gold.withValues(
                    alpha: dark ? 0.035 : 0.045,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // DYNAMIC PRODUCT STREAM
  // ============================================================

  void startProductsStream() {
    _categorySubscription = firestore
        .collection('categories')
        .snapshots()
        .listen(
          (snapshot) async {
        debugPrint('========== CATEGORY DEBUG ==========');
        debugPrint(
          'Total category documents: ${snapshot.docs.length}',
        );

        final activeCategories = snapshot.docs
            .where((doc) {
          final data = doc.data();

          if (data.containsKey('isActive')) {
            return data['isActive'] == true;
          }

          return data['enabled'] == true;
        })
            .map((doc) {
          final data = doc.data();

          final folderId = (data['folderId'] ??
              data['categoryId'] ??
              doc.id)
              .toString()
              .trim();

          return {
            ...data,
            'id': doc.id,
            'folderId': folderId,
            'name': (data['name'] ?? '').toString().trim(),
          };
        })
            .where((category) {
          return category['folderId'].toString().isNotEmpty &&
              category['name'].toString().isNotEmpty;
        })
            .toList();

        for (final category in activeCategories) {
          debugPrint(
            'Active: ${category['name']} | '
                'Document ID: ${category['id']} | '
                'Folder ID: ${category['folderId']}',
          );
        }

        debugPrint('====================================');

        _activeCategories = activeCategories;

        final updatedCategories = [
          'All',
          ...activeCategories
              .map((category) => category['name'].toString())
              .toSet(),
        ];

        if (mounted) {
          setState(() {
            categories = updatedCategories;

            if (!categories.contains(selectedCategory)) {
              selectedCategory = 'All';
            }
          });
        }

        await _syncProductSubscriptions();

        _emitLatestProducts();
      },
      onError: (error) {
        debugPrint('Category stream error: $error');

        if (!_productsController.isClosed) {
          _productsController.addError(error);
        }
      },
    );
  }

  // ============================================================
  // DYNAMIC CATEGORY PRODUCT SUBSCRIPTIONS
  // ============================================================

  Future<void> _syncProductSubscriptions() async {
    final activeFolderIds = _activeCategories
        .map((category) => category['folderId'].toString())
        .where((id) => id.isNotEmpty)
        .toSet();

    final removedIds = _productSubscriptions.keys
        .where((id) => !activeFolderIds.contains(id))
        .toList();

    for (final id in removedIds) {
      await _productSubscriptions[id]?.cancel();

      _productSubscriptions.remove(id);
      _latestProductsByCategory.remove(id);
      _receivedInitialProductSnapshots.remove(id);
    }

    for (final categoryId in activeFolderIds) {
      if (_productSubscriptions.containsKey(categoryId)) {
        continue;
      }

      debugPrint('Starting product listener: $categoryId');

      final subscription = productsRef
          .doc(categoryId)
          .collection('data')
          .snapshots()
          .listen(
            (snapshot) {
          debugPrint(
            'Products received from $categoryId: '
                '${snapshot.docs.length}',
          );

          _latestProductsByCategory[categoryId] = snapshot.docs
              .where((doc) => !doc.id.startsWith('_'))
              .toList();

          _receivedInitialProductSnapshots.add(categoryId);

          _emitLatestProducts();
        },
        onError: (error) {
          debugPrint(
            'Product stream error for $categoryId: $error',
          );

          _receivedInitialProductSnapshots.add(categoryId);

          _emitLatestProducts();
        },
      );

      _productSubscriptions[categoryId] = subscription;
    }
  }

  List<QueryDocumentSnapshot<Map<String, dynamic>>>
  _collectLatestProducts() {
    final activeFolderIds = _activeCategories
        .map((category) => category['folderId'].toString())
        .where((id) => id.isNotEmpty)
        .toSet();

    final allProducts =
    <QueryDocumentSnapshot<Map<String, dynamic>>>[];

    for (final categoryId in activeFolderIds) {
      allProducts.addAll(
        _latestProductsByCategory[categoryId] ?? [],
      );
    }

    return allProducts;
  }

  // ============================================================
  // EMIT ALL ACTIVE CATEGORY PRODUCTS
  // ============================================================

  void _emitLatestProducts() {
    if (!mounted || _productsController.isClosed) return;

    final activeFolderIds = _activeCategories
        .map((category) => category['folderId'].toString())
        .where((id) => id.isNotEmpty)
        .toSet();

    final allSnapshotsReceived = activeFolderIds.every(
          (id) => _receivedInitialProductSnapshots.contains(id),
    );

    if (!allSnapshotsReceived) return;

    final allProducts = _collectLatestProducts();

    debugPrint('========== BASIKA PRODUCT DEBUG ==========');
    debugPrint('Active categories: ${_activeCategories.length}');
    debugPrint(
      'Product subscriptions: ${_productSubscriptions.length}',
    );
    debugPrint(
      'Received snapshots: '
          '${_receivedInitialProductSnapshots.length}',
    );
    debugPrint('Total products loaded: ${allProducts.length}');

    for (final category in _activeCategories) {
      final folderId = category['folderId'].toString();

      debugPrint(
        'Category: ${category['name']} | '
            'Folder: $folderId | '
            'Products: '
            '${_latestProductsByCategory[folderId]?.length ?? 0}',
      );
    }

    debugPrint('==========================================');

    _productsController.add(allProducts);
  }

  Future<void> _disposeProductsStream() async {
    await _categorySubscription?.cancel();
    _categorySubscription = null;

    await Future.wait(
      _productSubscriptions.values.map(
            (subscription) => subscription.cancel(),
      ),
    );

    _productSubscriptions.clear();

    if (!_productsController.isClosed) {
      await _productsController.close();
    }
  }

  // ============================================================
  // INIT STATE
  // ============================================================

  @override
  void initState() {
    super.initState();

    _productsController = StreamController<
        List<QueryDocumentSnapshot<Map<String, dynamic>>>>.broadcast();

    startProductsStream();
  }

  // ============================================================
  // WISHLIST AND CART REFERENCES
  // ============================================================

  CollectionReference<Map<String, dynamic>> get wishlistRef {
    final user = auth.currentUser;

    if (user == null || user.uid.trim().isEmpty) {
      throw StateError('Please login to access wishlist.');
    }

    return firestore
        .collection('users')
        .doc(user.uid)
        .collection('wishlist');
  }

  CollectionReference<Map<String, dynamic>> get cartRef {
    final user = auth.currentUser;

    if (user == null || user.uid.trim().isEmpty) {
      throw StateError('Please login to access cart.');
    }

    return firestore
        .collection('users')
        .doc(user.uid)
        .collection('cart');
  }

  // ============================================================
  // DISPOSE
  // ============================================================

  @override
  void dispose() {
    searchController.dispose();

    unawaited(_disposeProductsStream());

    super.dispose();
  }

  // ============================================================
  // LOGOUT
  // ============================================================

  Future<void> logout() async {
    try {
      await authService.logout();

      if (!mounted) return;

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (_) => const OnboardingScreen(),
        ),
            (route) => false,
      );
    } catch (e) {
      if (!mounted) return;

      showMessage('Logout failed. Please try again.');
    }
  }

  void confirmLogout() {
    final dark = isDark;

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: dark
            ? const Color(0xFF22211E)
            : const Color(0xFFFFFEFC),
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(
            color: dark
                ? Colors.white.withValues(alpha: 0.10)
                : const Color(0xFFE9E2D6),
          ),
        ),
        title: Text(
          'Logout',
          style: TextStyle(
            color: dark ? Colors.white : black,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Text(
          'Are you sure you want to logout?',
          style: TextStyle(
            color: dark ? Colors.white70 : Colors.black54,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(
              'Cancel',
              style: TextStyle(
                color: dark ? Colors.white70 : Colors.black54,
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              logout();
            },
            child: const Text(
              'Logout',
              style: TextStyle(
                color: Color(0xFFC6A15B),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // SNACKBAR
  // ============================================================

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w500,
            ),
          ),
          behavior: SnackBarBehavior.floating,
          backgroundColor: isDark
              ? const Color(0xFF33312C)
              : black,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  // ============================================================
  // WISHLIST
  // ============================================================

  Future<void> toggleWishlist(
      String productId,
      bool isFavorite,
      ) async {
    try {
      final user = auth.currentUser;

      if (user == null) {
        showMessage('Please login first.');
        return;
      }

      final reference = firestore
          .collection('users')
          .doc(user.uid)
          .collection('wishlist')
          .doc(productId);

      if (isFavorite) {
        await reference.delete();
        showMessage('Removed from wishlist');
      } else {
        await reference.set({
          'productId': productId,
          'addedAt': FieldValue.serverTimestamp(),
        });

        showMessage('Added to wishlist');
      }
    } catch (e) {
      showMessage('Unable to update wishlist.');
    }
  }

  // ============================================================
  // ADD TO CART
  // ============================================================

  Future<void> addToCart(
      String productId,
      Map<String, dynamic> product,
      ) async {
    try {
      final user = auth.currentUser;

      if (user == null) {
        showMessage('Please login first.');
        return;
      }

      final categoryId =
      (product['categoryId'] ?? 'products').toString().trim();

      final cartDocumentId = '${categoryId}_$productId';

      await firestore
          .collection('users')
          .doc(user.uid)
          .collection('cart')
          .doc(cartDocumentId)
          .set({
        'productId': productId,
        'categoryId': categoryId,
        'name': product['name'] ?? 'Product',
        'price': product['price'] ?? 0,
        'imageUrl': product['imageUrl'] ?? '',
        'categoryName':
        product['categoryName'] ??
            product['category'] ??
            categoryId,
        'quantity': FieldValue.increment(1),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      if (!mounted) return;

      animateProductToCart(
        product['imageUrl']?.toString() ?? '',
      );

      showMessage('Added to cart successfully');
    } catch (e) {
      showMessage('Unable to add product to cart.');
    }
  }

  // ============================================================
  // FLY TO CART ANIMATION
  // ============================================================

  void animateProductToCart(String imageUrl) {
    if (!mounted) return;

    final overlay = Overlay.of(context);

    final targetKey = selectedIndex == 4
        ? _cartIconActiveKey
        : _cartIconInactiveKey;

    final targetBox =
    targetKey.currentContext?.findRenderObject() as RenderBox?;

    final screenSize = MediaQuery.sizeOf(context);

    final start = Offset(
      screenSize.width * 0.50,
      screenSize.height * 0.58,
    );

    final end = targetBox != null && targetBox.hasSize
        ? targetBox.localToGlobal(
      targetBox.size.center(Offset.zero),
    )
        : Offset(
      screenSize.width - 42,
      screenSize.height - 34,
    );

    late final OverlayEntry entry;

    final flyingImage = Material(
      color: Colors.transparent,
      child: Container(
        width: 58,
        height: 58,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: isDark
              ? const Color(0xFF292722)
              : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: gold,
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.15),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(7),
          child: imageUrl.isEmpty
              ? const Icon(
            Icons.shopping_bag_outlined,
            color: gold,
          )
              : CachedNetworkImage(
            imageUrl: imageUrl,
            fit: BoxFit.contain,
            fadeInDuration: Duration.zero,
            fadeOutDuration: Duration.zero,
            placeholder: (_, __) => const Center(
              child: SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 1.5,
                  color: gold,
                ),
              ),
            ),
            errorWidget: (_, __, ___) => const Icon(
              Icons.shopping_bag_outlined,
              color: gold,
            ),
          ),
        ),
      ),
    );

    entry = OverlayEntry(
      builder: (overlayContext) {
        return TweenAnimationBuilder<Offset>(
          tween: Tween<Offset>(
            begin: start,
            end: end,
          ),
          duration: const Duration(milliseconds: 520),
          curve: Curves.easeInOutCubic,
          onEnd: () {
            if (entry.mounted) entry.remove();
          },
          child: flyingImage,
          builder: (context, position, child) {
            return Positioned(
              left: position.dx - 29,
              top: position.dy - 29,
              child: IgnorePointer(child: child),
            );
          },
        );
      },
    );

    overlay.insert(entry);
  }

  // ============================================================
  // UPDATE CART QUANTITY
  // ============================================================

  Future<void> updateCartQuantity(
      String cartDocumentId,
      int quantity,
      ) async {
    try {
      if (quantity <= 0) {
        await cartRef.doc(cartDocumentId).delete();
      } else {
        await cartRef.doc(cartDocumentId).update({
          'quantity': quantity,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
    } catch (e) {
      showMessage('Unable to update cart. Please try again.');
    }
  }

  Future<void> removeCartItem(String cartDocumentId) async {
    try {
      await cartRef.doc(cartDocumentId).delete();
      showMessage('Product removed from cart.');
    } catch (e) {
      showMessage('Unable to remove product.');
    }
  }

  // ============================================================
  // CATEGORY FILTER
  // ============================================================

  String getProductFolderId(
      QueryDocumentSnapshot<Map<String, dynamic>> product,
      ) {
    final categoryDocument = product.reference.parent.parent;

    if (categoryDocument == null) return '';

    final productsCollection = categoryDocument.parent;

    if (productsCollection.id != 'products') {
      return '';
    }

    return categoryDocument.id;
  }

  bool matchesCategory(
      QueryDocumentSnapshot<Map<String, dynamic>> product,
      ) {
    if (selectedCategory == 'All') return true;

    final selected = _activeCategories.where(
          (category) =>
      category['name'].toString() == selectedCategory,
    );

    if (selected.isEmpty) return false;

    final selectedFolderId =
    selected.first['folderId'].toString();

    return getProductFolderId(product) == selectedFolderId;
  }

  // In All, show only 2 products from each category.
  List<QueryDocumentSnapshot<Map<String, dynamic>>>
  getAllCategorySamples(
      List<QueryDocumentSnapshot<Map<String, dynamic>>> products,
      ) {
    final query = searchText.trim().toLowerCase();

    final result =
    <QueryDocumentSnapshot<Map<String, dynamic>>>[];

    for (final category in _activeCategories) {
      final folderId = category['folderId'].toString();

      final categoryProducts = products.where((doc) {
        final name = (doc.data()['name'] ?? '')
            .toString()
            .toLowerCase();

        return getProductFolderId(doc) == folderId &&
            name.contains(query);
      }).take(2);

      result.addAll(categoryProducts);
    }

    return result;
  }

  // ============================================================
  // MAIN BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    final pages = [
      buildHomePage(),
      HomeCategoriesPage(
        categories: categories,
        onCategoryTap: (category) {
          setState(() {
            selectedCategory = category;
            selectedIndex = 0;
          });
        },
      ),
      buildWishlistPage(),
      buildProfilePage(),
      buildCartPage(),
    ];

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,

      body: Stack(
        children: [
          // Decorative background circles
          buildLuxuryBackground(),

          // Existing page content
          SafeArea(
            child: IndexedStack(
              index: selectedIndex,
              children: pages,
            ),
          ),
        ],
      ),

      bottomNavigationBar: HomeBottomNavigation(
        selectedIndex: selectedIndex,
        cartRef: cartRef,
        cartIconInactiveKey: _cartIconInactiveKey,
        cartIconActiveKey: _cartIconActiveKey,
        onTap: (index) {
          setState(() {
            selectedIndex = index;
          });
        },
      ),
    );
  }

  // ============================================================
  // HOME PAGE
  // ============================================================

  Widget buildHomePage() {
    return HomeMainPage(
      firestore: firestore,
      user: auth.currentUser,
      productsStream: productsStream,
      categories: categories,
      selectedCategory: selectedCategory,
      searchText: searchText,
      searchController: searchController,
      wishlistRef: wishlistRef,
      getAllCategorySamples: getAllCategorySamples,
      matchesCategory: matchesCategory,
      onSearchChanged: (value) {
        setState(() {
          searchText = value;
        });
      },
      onCategoryTap: (category) {
        setState(() {
          selectedCategory = category;
          selectedIndex = 0;
        });
      },
      onBannerCategoryTap: (category) {
        setState(() {
          selectedCategory =
          categories.contains(category) ? category : 'All';
          selectedIndex = 0;
        });
      },
      onProfileTap: () {
        setState(() {
          selectedIndex = 3;
        });
      },
      onViewAllTap: () {
        setState(() {
          selectedIndex = 1;
        });
      },
      onToggleWishlist: toggleWishlist,
      onAddToCart: addToCart,
      onProductTap: showProductDetails,
      emptyView: emptyView,
      errorView: errorView,
    );
  }

  // ============================================================
  // PRODUCT DETAILS
  // ============================================================

  void showProductDetails(
      String productId,
      Map<String, dynamic> product,
      ) {
    HomeProductDetails.show(
      context: context,
      productId: productId,
      product: product,
      onAddToCart: addToCart,
    );
  }

  // ============================================================
  // WISHLIST PAGE
  // ============================================================

  Widget buildWishlistPage() {
    return HomeWishlistPage(
      wishlistRef: wishlistRef,
      onToggleWishlist: toggleWishlist,
      onAddToCart: addToCart,
      onProductTap: showProductDetails,
      emptyView: emptyView,
      errorView: errorView,
      onRetry: () {
        setState(() {});
      },
    );
  }

  // ============================================================
  // CART PAGE
  // ============================================================

  Widget buildCartPage() {
    return HomeCartPage(
      auth: auth,
      cartRef: cartRef,
      onUpdateQuantity: updateCartQuantity,
      onRemoveItem: removeCartItem,
      onStartShopping: () {
        debugPrint('START SHOPPING BUTTON CLICKED');

        setState(() {
          selectedIndex = 0;
        });

        debugPrint('Selected Index: $selectedIndex');
      },
    );
  }

  // ============================================================
  // PROFILE PAGE
  // ============================================================

  Widget buildProfilePage() {
    return HomeProfilePage(
      auth: auth,
      firestore: firestore,
      profileService: profileService,
      onMessage: () {
        showMessage('Profile photo updated successfully!');
      },
      onWishlistTap: () {
        setState(() {
          selectedIndex = 2;
        });
      },
      onLogout: confirmLogout,
    );
  }

  // ============================================================
  // EMPTY STATE
  // ============================================================

  Widget emptyView(String message) {
    return HomeEmptyView(message: message);
  }

  Widget errorView(String message) {
    return HomeErrorView(
      message: message,
      onRetry: () {
        setState(() {});
      },
    );
  }
}
