
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../utils/app_colors.dart';
import 'checkout_screen.dart';

class HomeCartPage extends StatelessWidget {
  final FirebaseAuth auth;
  final CollectionReference<Map<String, dynamic>> cartRef;
  final Future<void> Function(String cartDocumentId, int quantity)
  onUpdateQuantity;
  final Future<void> Function(String cartDocumentId) onRemoveItem;
  final VoidCallback onStartShopping;

  const HomeCartPage({
    super.key,
    required this.auth,
    required this.cartRef,
    required this.onUpdateQuantity,
    required this.onRemoveItem,
    required this.onStartShopping,
  });

  double _toPrice(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }

  int _toQuantity(dynamic value) {
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 1;
  }

  bool _isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  Color _primaryText(BuildContext context) =>
      _isDark(context) ? Colors.white : AppColors.textPrimary;

  Color _secondaryText(BuildContext context) =>
      _isDark(context) ? Colors.white70 : AppColors.textSecondary;

  Color _accent(BuildContext context) =>
      _isDark(context) ? AppColors.champagneGold : AppColors.darkGold;

  Color _surface(BuildContext context) =>
      _isDark(context) ? const Color(0xFF211F1B) : AppColors.cardBackground;

  Color _softSurface(BuildContext context) =>
      _isDark(context) ? const Color(0xFF302C25) : AppColors.cream;

  Color _border(BuildContext context) => _isDark(context)
      ? Colors.white.withValues(alpha: 0.12)
      : AppColors.border;

  Color _gold(BuildContext context) =>
      _isDark(context) ? AppColors.champagneGold : AppColors.gold;

  Color _buttonBackground(BuildContext context) =>
      _isDark(context) ? AppColors.champagneGold : AppColors.primaryButton;

  Color _buttonForeground(BuildContext context) => _isDark(context)
      ? const Color(0xFF171613)
      : AppColors.primaryButtonText;

  @override
  Widget build(BuildContext context) {
    if (auth.currentUser == null) {
      return _emptyView(context, 'Please login to view your cart.');
    }

    return Container(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: cartRef.orderBy('updatedAt', descending: true).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return _errorView(context, 'Unable to load your cart.');
          }

          if (!snapshot.hasData) {
            return Center(
              child: CircularProgressIndicator(
                color: _gold(context),
              ),
            );
          }

          final cartItems = snapshot.data!.docs;

          if (cartItems.isEmpty) {
            return _emptyCart(context);
          }

          double subtotal = 0;
          int totalQuantity = 0;

          for (final doc in cartItems) {
            final data = doc.data();
            final price = _toPrice(data['price']);
            final quantity = _toQuantity(data['quantity']);

            subtotal += price * quantity;
            totalQuantity += quantity;
          }

          const double freeDeliveryMinimum = 999;
          const double standardDeliveryCharge = 49;

          final deliveryCharge = subtotal >= freeDeliveryMinimum
              ? 0.0
              : standardDeliveryCharge;

          const double discount = 0;

          final grandTotal = subtotal + deliveryCharge - discount;

          final amountForFreeDelivery =
          (freeDeliveryMinimum - subtotal)
              .clamp(0, freeDeliveryMinimum)
              .toDouble();

          return Column(
            children: [
              _buildHeader(context, totalQuantity),

              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(17, 5, 17, 22),
                  itemCount: cartItems.length + 2,
                  separatorBuilder: (_, __) =>
                  const SizedBox(height: 13),
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return _buildCollectionLabel(context);
                    }

                    if (index == cartItems.length + 1) {
                      return _priceSummary(
                        context: context,
                        subtotal: subtotal,
                        totalQuantity: totalQuantity,
                        deliveryCharge: deliveryCharge,
                        discount: discount,
                        grandTotal: grandTotal,
                        amountForFreeDelivery: amountForFreeDelivery,
                        freeDeliveryMinimum: freeDeliveryMinimum,
                        standardDeliveryCharge: standardDeliveryCharge,
                      );
                    }

                    final doc = cartItems[index - 1];
                    final item = doc.data();

                    return _cartItem(
                      context: context,
                      docId: doc.id,
                      imageUrl: item['imageUrl']?.toString() ?? '',
                      name: item['name']?.toString() ?? 'Product',
                      category: item['categoryName']?.toString() ?? '',
                      price: _toPrice(item['price']),
                      quantity: _toQuantity(item['quantity']),
                    );
                  },
                ),
              ),

              _bottomCheckout(
                context,
                subtotal,
                deliveryCharge,
                discount,
                grandTotal,
              ),
            ],
          );
        },
      ),
    );
  }

  // HEADER

  Widget _buildHeader(BuildContext context, int totalQuantity) {
    final isDark = _isDark(context);

    return Container(
      color: isDark ? const Color(0xFF211F1B) : AppColors.cream,
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 17),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'YOUR SELECTION',
                      style: TextStyle(
                        color: _gold(context),
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2.2,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'My Cart',
                      style: TextStyle(
                        color: _primaryText(context),
                        fontSize: 29,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -.8,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 11,
                ),
                decoration: BoxDecoration(
                  color: _surface(context),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: _border(context)),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.shopping_bag_outlined,
                      size: 17,
                      color: _gold(context),
                    ),
                    const SizedBox(width: 7),
                    Text(
                      '$totalQuantity ${totalQuantity == 1 ? 'ITEM' : 'ITEMS'}',
                      style: TextStyle(
                        color: _primaryText(context),
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: .6,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          Row(
            children: [
              Container(
                width: 35,
                height: 1,
                color: _gold(context),
              ),
              const SizedBox(width: 9),
              Text(
                'TIMELESS ELEGANCE • BASIKA',
                style: TextStyle(
                  color: _secondaryText(context),
                  fontSize: 9,
                  letterSpacing: 1.2,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCollectionLabel(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 2, top: 5),
      child: Row(
        children: [
          Text(
            'YOUR CURATED PICKS',
            style: TextStyle(
              color: _secondaryText(context),
              fontSize: 10,
              letterSpacing: 1.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          const Spacer(),
          Text(
            'EDIT QUANTITY',
            style: TextStyle(
              color: _gold(context),
              fontSize: 9,
              letterSpacing: 1,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  // PRODUCT CARD

  Widget _cartItem({
    required BuildContext context,
    required String docId,
    required String imageUrl,
    required String name,
    required String category,
    required double price,
    required int quantity,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: _surface(context),
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: _border(context)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(
              alpha: _isDark(context) ? .12 : .035,
            ),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(11),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Container(
                width: 103,
                height: 125,
                color: _softSurface(context),
                child: imageUrl.isEmpty
                    ? Icon(
                  Icons.image_outlined,
                  color: _gold(context),
                  size: 35,
                )
                    : CachedNetworkImage(
                  imageUrl: imageUrl,
                  fit: BoxFit.contain,
                  placeholder: (_, __) => Center(
                    child: CircularProgressIndicator(
                      strokeWidth: 1.5,
                      color: _gold(context),
                    ),
                  ),
                  errorWidget: (_, __, ___) => Icon(
                    Icons.image_not_supported_outlined,
                    color: _gold(context),
                    size: 30,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (category.isNotEmpty) ...[
                    Text(
                      category.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: _accent(context),
                        fontSize: 9,
                        letterSpacing: 1.2,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                  ],
                  Text(
                    name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: _primaryText(context),
                      fontSize: 14,
                      height: 1.3,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 9),
                  Text(
                    '₹${price.toStringAsFixed(0)}',
                    style: TextStyle(
                      color: _primaryText(context),
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 11),
                  Row(
                    children: [
                      _quantityButton(
                        context: context,
                        icon: Icons.remove,
                        onTap: () {
                          if (quantity > 1) {
                            onUpdateQuantity(docId, quantity - 1);
                          } else {
                            onRemoveItem(docId);
                          }
                        },
                      ),
                      SizedBox(
                        width: 37,
                        child: Center(
                          child: Text(
                            '$quantity',
                            style: TextStyle(
                              color: _primaryText(context),
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      _quantityButton(
                        context: context,
                        icon: Icons.add,
                        onTap: () {
                          onUpdateQuantity(docId, quantity + 1);
                        },
                      ),
                      const Spacer(),
                      InkWell(
                        onTap: () => onRemoveItem(docId),
                        borderRadius: BorderRadius.circular(9),
                        child: Container(
                          padding: const EdgeInsets.all(7),
                          decoration: BoxDecoration(
                            color: _softSurface(context),
                            borderRadius: BorderRadius.circular(9),
                            border: Border.all(color: _border(context)),
                          ),
                          child: const Icon(
                            Icons.delete_outline_rounded,
                            size: 19,
                            color: AppColors.error,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _quantityButton({
    required BuildContext context,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Material(
      color: _softSurface(context),
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          width: 29,
          height: 29,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: _border(context)),
          ),
          child: Icon(
            icon,
            size: 16,
            color: _primaryText(context),
          ),
        ),
      ),
    );
  }

  // PRICE SUMMARY

  Widget _priceSummary({
    required BuildContext context,
    required double subtotal,
    required int totalQuantity,
    required double deliveryCharge,
    required double discount,
    required double grandTotal,
    required double amountForFreeDelivery,
    required double freeDeliveryMinimum,
    required double standardDeliveryCharge,
  }) {
    final isFreeDelivery = deliveryCharge == 0;

    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: _surface(context),
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: _border(context)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(
              alpha: _isDark(context) ? .12 : .035,
            ),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 37,
                height: 37,
                decoration: BoxDecoration(
                  color: _softSurface(context),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(
                  Icons.local_shipping_outlined,
                  color: _gold(context),
                  size: 20,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Text(
                  'Delivery Benefits',
                  style: TextStyle(
                    color: _primaryText(context),
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              if (isFreeDelivery)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: _softSurface(context),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'UNLOCKED',
                    style: TextStyle(
                      color: AppColors.success,
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                      letterSpacing: .5,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            isFreeDelivery
                ? 'Congratulations! Your delivery is on us.'
                : 'Add ₹${amountForFreeDelivery.toStringAsFixed(0)} more to unlock FREE delivery.',
            style: TextStyle(
              color: isFreeDelivery
                  ? AppColors.success
                  : _secondaryText(context),
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (!isFreeDelivery) ...[
            const SizedBox(height: 11),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: (subtotal / freeDeliveryMinimum)
                    .clamp(0.0, 1.0)
                    .toDouble(),
                minHeight: 7,
                backgroundColor: _softSurface(context),
                valueColor: AlwaysStoppedAnimation<Color>(
                  _gold(context),
                ),
              ),
            ),
            const SizedBox(height: 5),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                'FREE DELIVERY ABOVE ₹999',
                style: TextStyle(
                  color: _secondaryText(context),
                  fontSize: 8,
                  letterSpacing: .8,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
          const SizedBox(height: 20),
          Divider(color: _border(context), height: 1),
          const SizedBox(height: 17),
          Text(
            'PRICE DETAILS',
            style: TextStyle(
              color: _accent(context),
              fontSize: 10,
              letterSpacing: 1.5,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          _priceDetailRow(
            context,
            'Price ($totalQuantity ${totalQuantity == 1 ? 'item' : 'items'})',
            '₹${subtotal.toStringAsFixed(0)}',
          ),
          const SizedBox(height: 12),
          _priceDetailRow(
            context,
            'Delivery charge',
            isFreeDelivery
                ? 'FREE'
                : '₹${deliveryCharge.toStringAsFixed(0)}',
            valueColor: isFreeDelivery ? AppColors.success : null,
          ),
          const SizedBox(height: 12),
          _priceDetailRow(
            context,
            'Discount',
            discount > 0
                ? '-₹${discount.toStringAsFixed(0)}'
                : '₹0',
            valueColor: AppColors.success,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Divider(color: _border(context), height: 1),
          ),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Total Amount',
                  style: TextStyle(
                    color: _primaryText(context),
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Text(
                '₹${grandTotal.toStringAsFixed(0)}',
                style: TextStyle(
                  color: _accent(context),
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          if (isFreeDelivery) ...[
            const SizedBox(height: 12),
            const Row(
              children: [
                Icon(
                  Icons.check_circle_rounded,
                  size: 15,
                  color: AppColors.success,
                ),
                SizedBox(width: 6),
                Text(
                  'You saved ₹49 on delivery!',
                  style: TextStyle(
                    color: AppColors.success,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _priceDetailRow(
      BuildContext context,
      String label,
      String value, {
        Color? valueColor,
      }) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              color: _secondaryText(context),
              fontSize: 12,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: valueColor ?? _primaryText(context),
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  // CHECKOUT FOOTER

  Widget _bottomCheckout(
      BuildContext context,
      double subtotal,
      double deliveryCharge,
      double discount,
      double grandTotal,
      ) {
    return Container(
      padding: const EdgeInsets.fromLTRB(19, 14, 19, 15),
      decoration: BoxDecoration(
        color: _surface(context),
        border: Border(
          top: BorderSide(color: _border(context)),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(
              alpha: _isDark(context) ? .20 : .06,
            ),
            blurRadius: 16,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              flex: 4,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'TOTAL PAYABLE',
                    style: TextStyle(
                      color: _secondaryText(context),
                      fontSize: 9,
                      letterSpacing: 1.3,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '₹${grandTotal.toStringAsFixed(0)}',
                    style: TextStyle(
                      color: _primaryText(context),
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 6,
              child: SizedBox(
                height: 51,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _buttonBackground(context),
                    foregroundColor: _buttonForeground(context),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => CheckoutScreen(
                          subtotal: subtotal,
                          deliveryCharge: deliveryCharge,
                          discount: discount,
                          grandTotal: grandTotal,
                        ),
                      ),
                    );
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'CONTINUE',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                        ),
                      ),
                      const SizedBox(width: 9),
                      Icon(
                        Icons.arrow_forward_rounded,
                        size: 17,
                        color: _isDark(context)
                            ? const Color(0xFF171613)
                            : AppColors.gold,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // EMPTY CART

  Widget _emptyCart(BuildContext context) {
    return Container(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(30),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 116,
                height: 116,
                decoration: BoxDecoration(
                  color: _surface(context),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: _gold(context),
                    width: 1.2,
                  ),
                ),
                child: Icon(
                  Icons.shopping_bag_outlined,
                  size: 48,
                  color: _gold(context),
                ),
              ),
              const SizedBox(height: 25),
              Text(
                'A LITTLE SPACE FOR STYLE',
                style: TextStyle(
                  color: _accent(context),
                  fontSize: 10,
                  letterSpacing: 2,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 9),
              Text(
                'Your cart is empty',
                style: TextStyle(
                  color: _primaryText(context),
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 9),
              Text(
                'Discover something beautiful and make it yours.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: _secondaryText(context),
                  fontSize: 12,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 25),
              SizedBox(
                height: 49,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _buttonBackground(context),
                    foregroundColor: _buttonForeground(context),
                    padding: const EdgeInsets.symmetric(horizontal: 27),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: onStartShopping,
                  child: const Text(
                    'EXPLORE COLLECTION',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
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

  // LOGIN EMPTY VIEW

  Widget _emptyView(BuildContext context, String message) {
    return Container(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(30),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.shopping_bag_outlined,
                size: 58,
                color: _gold(context),
              ),
              const SizedBox(height: 17),
              Text(
                message,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: _primaryText(context),
                  fontSize: 15,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 22),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: _buttonBackground(context),
                  foregroundColor: _buttonForeground(context),
                ),
                onPressed: onStartShopping,
                child: const Text('START SHOPPING'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ERROR VIEW

  Widget _errorView(BuildContext context, String message) {
    return Container(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              color: AppColors.error,
              size: 48,
            ),
            const SizedBox(height: 13),
            Text(
              message,
              style: TextStyle(
                color: _primaryText(context),
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () {},
              style: OutlinedButton.styleFrom(
                foregroundColor: _primaryText(context),
                side: BorderSide(color: _gold(context)),
              ),
              child: const Text('PLEASE TRY AGAIN'),
            ),
          ],
        ),
      ),
    );
  }
}
