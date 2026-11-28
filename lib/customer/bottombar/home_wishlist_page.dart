
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../home/home_product_grid.dart';
import '../utils/app_colors.dart';
import '../utils/app_snackbar.dart';

class HomeWishlistPage extends StatefulWidget {
  final CollectionReference<Map<String, dynamic>> wishlistRef;

  final Future<void> Function(String productId, bool isFavorite)
  onToggleWishlist;

  final Future<void> Function(
      String productId,
      Map<String, dynamic> product,
      ) onAddToCart;

  final void Function(
      String productId,
      Map<String, dynamic> product,
      ) onProductTap;

  final Widget Function(String message) emptyView;
  final Widget Function(String message) errorView;

  final VoidCallback onRetry;

  const HomeWishlistPage({
    super.key,
    required this.wishlistRef,
    required this.onToggleWishlist,
    required this.onAddToCart,
    required this.onProductTap,
    required this.emptyView,
    required this.errorView,
    required this.onRetry,
  });

  @override
  State<HomeWishlistPage> createState() => _HomeWishlistPageState();
}

class _HomeWishlistPageState extends State<HomeWishlistPage> {
  final CollectionReference<Map<String, dynamic>> _productsRef =
  FirebaseFirestore.instance.collection('products');

  Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>>?
  _productsFuture;

  String _lastIdsKey = '';

  bool get _isDark =>
      Theme.of(context).brightness == Brightness.dark;

  Color get _backgroundColor =>
      _isDark ? const Color(0xFF171613) : AppColors.cream;

  Color get _cardColor =>
      _isDark ? const Color(0xFF22211E) : AppColors.cardBackground;

  Color get _primaryText =>
      _isDark ? AppColors.white : AppColors.black;

  Color get _secondaryText =>
      _isDark ? const Color(0xFFBDB8AE) : AppColors.textSecondary;

  Color get _accentColor =>
      _isDark ? AppColors.champagneGold : AppColors.darkGold;

  Color get _goldColor =>
      _isDark ? AppColors.champagneGold : AppColors.gold;

  Color get _borderColor =>
      _isDark
          ? AppColors.champagneGold.withValues(alpha: 0.22)
          : AppColors.border;

  // NORMALIZE PRODUCT ID

  String _normalizeProductId(
      dynamic value, {
        required String fallback,
      }) {
    String productId;

    if (value is DocumentReference) {
      productId = value.id;
    } else if (value is String && value.trim().isNotEmpty) {
      productId = value.trim();
    } else {
      productId = fallback.trim();
    }

    if (productId.contains('/')) {
      productId = productId.split('/').last;
    }

    return productId.trim();
  }

  // GET WISHLIST PRODUCT IDS

  List<String> _getWishlistIds(
      List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
      ) {
    final Set<String> uniqueIds = {};

    for (final doc in docs) {
      final data = doc.data();

      final dynamic savedId =
          data['productId'] ??
              data['id'] ??
              data['product_id'] ??
              data['productRef'] ??
              doc.id;

      final productId = _normalizeProductId(
        savedId,
        fallback: doc.id,
      );

      if (productId.isNotEmpty) {
        uniqueIds.add(productId);
      }

      debugPrint(
        'WISHLIST DOC: ${doc.id} | DATA: $data | PRODUCT ID: $productId',
      );
    }

    return uniqueIds.toList();
  }

  // FETCH ONLY WISHLIST PRODUCTS

  Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>>
  _fetchWishlistProducts(List<String> wishlistIds) async {
    if (wishlistIds.isEmpty) {
      debugPrint('WISHLIST IS EMPTY');
      return [];
    }

    final uniqueIds = wishlistIds
        .map((id) => id.trim())
        .where((id) => id.isNotEmpty)
        .toSet()
        .toList();

    debugPrint('FETCHING WISHLIST PRODUCTS: $uniqueIds');

    final Map<String, QueryDocumentSnapshot<Map<String, dynamic>>>
    productsMap = {};

    // Group product IDs by category.
    final Map<String, List<String>> categoryProducts = {};

    for (final id in uniqueIds) {
      final match = RegExp(r'_(\d+)$').firstMatch(id);

      if (match == null) {
        debugPrint('INVALID PRODUCT ID FORMAT: $id');
        continue;
      }

      final categoryId = id.substring(0, match.start);

      categoryProducts.putIfAbsent(categoryId, () => []).add(id);
    }

    debugPrint('CATEGORY PRODUCT GROUPS: $categoryProducts');

    bool fetchFailed = false;

    // Fetch products from products/{categoryId}/data.
    for (final entry in categoryProducts.entries) {
      final categoryId = entry.key;
      final productIds = entry.value;

      debugPrint('FETCHING CATEGORY: $categoryId');
      debugPrint('PRODUCT IDS: $productIds');

      try {
        final productsRef =
        _productsRef.doc(categoryId).collection('data');

        // Query 1: Match Firestore document IDs.
        final snapshot = await productsRef
            .where(FieldPath.documentId, whereIn: productIds)
            .get();

        debugPrint(
          'CATEGORY $categoryId PRODUCTS FOUND: ${snapshot.docs.length}',
        );

        for (final doc in snapshot.docs) {
          final data = doc.data();

          debugPrint('PRODUCT FOUND: ${doc.id} | $data');

          productsMap[doc.id] = doc;

          final internalId = data['id']?.toString();

          if (internalId != null && internalId.isNotEmpty) {
            productsMap[internalId] = doc;
          }
        }

        // Query 2: Fallback to internal product ID.
        final missingIds = productIds
            .where((id) => !productsMap.containsKey(id))
            .toList();

        if (missingIds.isNotEmpty) {
          final idSnapshot = await productsRef
              .where('id', whereIn: missingIds)
              .get();

          debugPrint(
            'INTERNAL ID PRODUCTS FOUND: ${idSnapshot.docs.length}',
          );

          for (final doc in idSnapshot.docs) {
            final data = doc.data();

            debugPrint('INTERNAL ID PRODUCT: ${doc.id} | $data');

            productsMap[doc.id] = doc;

            final internalId = data['id']?.toString();

            if (internalId != null && internalId.isNotEmpty) {
              productsMap[internalId] = doc;
            }
          }
        }
      } catch (e) {
        fetchFailed = true;

        debugPrint(
          'WISHLIST PRODUCT FETCH ERROR ($categoryId): $e',
        );
      }
    }

    // Preserve wishlist order.
    final List<QueryDocumentSnapshot<Map<String, dynamic>>> result = [];

    for (final id in uniqueIds) {
      final product = productsMap[id];

      if (product != null) {
        result.add(product);
      } else {
        debugPrint('PRODUCT NOT FOUND: $id');
      }
    }

    debugPrint('TOTAL WISHLIST PRODUCTS FETCHED: ${result.length}');

    // Show custom error snackbar if fetching failed.
    if (fetchFailed && mounted) {
      AppSnackbar.error(
        context,
        'Unable to load some wishlist products. Please try again.',
      );
    }

    return result;
  }

  // CACHE FETCH FUTURE

  Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>>
  _getProductsFuture(List<String> ids) {
    final idsKey = ids.join('|');

    if (_productsFuture == null || _lastIdsKey != idsKey) {
      _lastIdsKey = idsKey;
      _productsFuture = _fetchWishlistProducts(ids);
    }

    return _productsFuture!;
  }

  // RETRY

  void _retry() {
    setState(() {
      _productsFuture = null;
      _lastIdsKey = '';
    });

    AppSnackbar.info(
      context,
      'Refreshing your wishlist...',
    );

    widget.onRetry();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: widget.wishlistRef.snapshots(),
      builder: (context, wishlistSnapshot) {
        if (wishlistSnapshot.hasError) {
          debugPrint(
            'WISHLIST STREAM ERROR: ${wishlistSnapshot.error}',
          );

          return widget.errorView('Unable to load wishlist.');
        }

        if (wishlistSnapshot.connectionState == ConnectionState.waiting) {
          return _buildLoading();
        }

        final wishlistDocs = wishlistSnapshot.data?.docs ?? [];

        debugPrint(
          'WISHLIST COLLECTION PATH: ${widget.wishlistRef.path}',
        );

        final wishlistIds = _getWishlistIds(wishlistDocs);

        debugPrint('NORMALIZED WISHLIST IDS: $wishlistIds');

        if (wishlistIds.isEmpty) {
          _productsFuture = null;
          _lastIdsKey = '';

          return widget.emptyView('Your wishlist is empty.');
        }

        final productsFuture = _getProductsFuture(wishlistIds);

        return FutureBuilder<
            List<QueryDocumentSnapshot<Map<String, dynamic>>>>(
          future: productsFuture,
          builder: (context, productSnapshot) {
            if (productSnapshot.hasError) {
              debugPrint(
                'WISHLIST FUTURE ERROR: ${productSnapshot.error}',
              );

              return widget.errorView(
                'Unable to load wishlist products. Please try again.',
              );
            }

            if (productSnapshot.connectionState ==
                ConnectionState.waiting) {
              return _buildLoading();
            }

            final products = productSnapshot.data ?? [];

            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 30),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(wishlistIds.length),

                  const SizedBox(height: 24),

                  if (products.isEmpty)
                    _buildUnavailableView()
                  else ...[
                    _buildCollectionLabel(products.length),

                    const SizedBox(height: 17),

                    HomeProductGrid(
                      products: products,
                      wishlistRef: widget.wishlistRef,
                      onToggleWishlist: widget.onToggleWishlist,
                      onAddToCart: widget.onAddToCart,
                      onProductTap: widget.onProductTap,
                    ),

                    const SizedBox(height: 25),

                    _buildFooter(),
                  ],
                ],
              ),
            );
          },
        );
      },
    );
  }

  // LOADING VIEW

  Widget _buildLoading() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 30,
            height: 30,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: _goldColor,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'CURATING YOUR COLLECTION...',
            style: TextStyle(
              color: _secondaryText,
              fontSize: 10,
              letterSpacing: 1.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // WISHLIST HEADER

  Widget _buildHeader(int count) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _isDark
            ? const Color(0xFF22211E)
            : AppColors.black,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: _goldColor.withValues(alpha: 0.45),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 49,
            height: 49,
            decoration: BoxDecoration(
              color: _goldColor.withValues(alpha: 0.13),
              borderRadius: BorderRadius.circular(13),
              border: Border.all(
                color: _goldColor.withValues(alpha: 0.4),
              ),
            ),
            child: Icon(
              Icons.favorite_border_rounded,
              color: _goldColor,
              size: 25,
            ),
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'YOUR PERSONAL COLLECTION',
                  style: TextStyle(
                    color: _goldColor,
                    fontSize: 9,
                    letterSpacing: 1.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  'My Wishlist',
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 23,
                    fontWeight: FontWeight.w700,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  '$count ${count == 1 ? 'beautiful piece' : 'beautiful pieces'} saved for you',
                  style: TextStyle(
                    color: _isDark
                        ? AppColors.champagneGold
                        : AppColors.lightGold,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),

          Icon(
            Icons.auto_awesome_outlined,
            color: _goldColor,
            size: 21,
          ),
        ],
      ),
    );
  }

  // COLLECTION LABEL

  Widget _buildCollectionLabel(int count) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'SAVED WITH LOVE',
                style: TextStyle(
                  color: _goldColor,
                  fontSize: 9,
                  letterSpacing: 1.8,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 5),

              Text(
                'Your Favourite Styles',
                style: TextStyle(
                  color: _primaryText,
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),

        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 8,
          ),
          decoration: BoxDecoration(
            color: _goldColor.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: _borderColor,
            ),
          ),
          child: Text(
            '$count ITEMS',
            style: TextStyle(
              color: _accentColor,
              fontSize: 9,
              letterSpacing: 1,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  // UNAVAILABLE PRODUCTS VIEW

  Widget _buildUnavailableView() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 25,
        vertical: 38,
      ),
      decoration: BoxDecoration(
        color: _cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _borderColor,
        ),
      ),
      child: Column(
        children: [
          Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(
              color: _goldColor.withValues(alpha: 0.10),
              shape: BoxShape.circle,
              border: Border.all(
                color: _goldColor.withValues(alpha: 0.45),
              ),
            ),
            child: Icon(
              Icons.inventory_2_outlined,
              color: _goldColor,
              size: 33,
            ),
          ),

          const SizedBox(height: 19),

          Text(
            'PRODUCTS UNAVAILABLE',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: _primaryText,
              fontSize: 13,
              letterSpacing: 1.2,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            'Your saved products are currently unavailable. '
                'Please check again later.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: _secondaryText,
              fontSize: 12,
              height: 1.6,
            ),
          ),

          const SizedBox(height: 19),

          OutlinedButton.icon(
            onPressed: _retry,
            icon: const Icon(
              Icons.refresh_rounded,
              size: 17,
            ),
            label: const Text(
              'TRY AGAIN',
              style: TextStyle(
                fontSize: 10,
                letterSpacing: 1,
                fontWeight: FontWeight.bold,
              ),
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: _accentColor,
              side: BorderSide(
                color: _goldColor,
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 12,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // FOOTER

  Widget _buildFooter() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 17,
      ),
      decoration: BoxDecoration(
        color: _cardColor,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(
          color: _borderColor,
        ),
      ),
      child: Column(
        children: [
          Icon(
            Icons.auto_awesome_outlined,
            color: _goldColor,
            size: 21,
          ),

          const SizedBox(height: 9),

          Text(
            'A LITTLE LOVE FOR YOUR STYLE',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: _accentColor,
              fontSize: 9,
              letterSpacing: 1.5,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 5),

          Text(
            'The pieces you love, all in one place.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: _secondaryText,
              fontSize: 11,
            ),
          ),

          const SizedBox(height: 10),

          Text(
            'TIMELESS ELEGANCE • BASIKA',
            style: TextStyle(
              color: _accentColor,
              fontSize: 8,
              letterSpacing: 1.7,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
