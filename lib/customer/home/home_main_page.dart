
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'home_header.dart';
import 'home_search_bar.dart';
import 'home_greeting.dart';
import 'home_banner_slider.dart';
import 'home_section_title.dart';
import '../bottombar/category_list.dart';
import 'home_product_grid.dart';

class HomeMainPage extends StatelessWidget {
  final FirebaseFirestore firestore;
  final User? user;

  final Stream<List<QueryDocumentSnapshot<Map<String, dynamic>>>>
  productsStream;

  final List<String> categories;
  final String selectedCategory;
  final String searchText;
  final TextEditingController searchController;

  final CollectionReference<Map<String, dynamic>> wishlistRef;

  final List<QueryDocumentSnapshot<Map<String, dynamic>>> Function(
      List<QueryDocumentSnapshot<Map<String, dynamic>>> products,
      ) getAllCategorySamples;

  final bool Function(
      QueryDocumentSnapshot<Map<String, dynamic>> product,
      ) matchesCategory;

  final ValueChanged<String> onSearchChanged;
  final ValueChanged<String> onCategoryTap;
  final ValueChanged<String> onBannerCategoryTap;
  final VoidCallback onProfileTap;
  final VoidCallback onViewAllTap;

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

  const HomeMainPage({
    super.key,
    required this.firestore,
    required this.user,
    required this.productsStream,
    required this.categories,
    required this.selectedCategory,
    required this.searchText,
    required this.searchController,
    required this.wishlistRef,
    required this.getAllCategorySamples,
    required this.matchesCategory,
    required this.onSearchChanged,
    required this.onCategoryTap,
    required this.onBannerCategoryTap,
    required this.onProfileTap,
    required this.onViewAllTap,
    required this.onToggleWishlist,
    required this.onAddToCart,
    required this.onProductTap,
    required this.emptyView,
    required this.errorView,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final goldColor = isDark
        ? const Color(0xFFD3BD96)
        : const Color(0xFFC6A15B);

    return StreamBuilder<
        List<QueryDocumentSnapshot<Map<String, dynamic>>>>(
      stream: productsStream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return errorView('Unable to load products.');
        }

        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return Center(
            child: CircularProgressIndicator(
              color: goldColor,
            ),
          );
        }

        final allProducts = snapshot.data ?? [];
        final query = searchText.trim().toLowerCase();

        final filteredProducts = selectedCategory == 'All'
            ? getAllCategorySamples(allProducts)
            : allProducts.where((doc) {
          final data = doc.data();

          final name =
              data['name']?.toString().toLowerCase() ?? '';

          return matchesCategory(doc) && name.contains(query);
        }).toList();

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 25),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HomeHeader(
                firestore: firestore,
                user: user,
                onProfileTap: onProfileTap,
              ),

              const SizedBox(height: 18),

              HomeSearchBar(
                controller: searchController,
                searchText: searchText,
                onChanged: onSearchChanged,
              ),

              const SizedBox(height: 25),

              HomeGreeting(
                name: user?.displayName?.trim().isNotEmpty == true
                    ? user!.displayName!.trim()
                    : 'Fashion Lover',
              ),

              const SizedBox(height: 13),

              // HOME BANNER SLIDER
              // HomeBannerSlider(
              //   firestore: firestore,
              //   categories: categories,
              //   onCategoryTap: onBannerCategoryTap,
              // ),
              // const SizedBox(height: 30),

              HomeSectionTitle(
                title: 'Categories',
                onViewAllTap: onViewAllTap,
              ),

              const SizedBox(height: 20),

              HomeCategoryList(
                categories: categories,
                selectedCategory: selectedCategory,
                onCategoryTap: onCategoryTap,
              ),

              const SizedBox(height: 30),

              if (filteredProducts.isEmpty)
                emptyView('No products found.')
              else
                HomeProductGrid(
                  products: filteredProducts,
                  wishlistRef: wishlistRef,
                  onToggleWishlist: onToggleWishlist,
                  onAddToCart: onAddToCart,
                  onProductTap: onProductTap,
                ),
            ],
          ),
        );
      },
    );
  }
}
