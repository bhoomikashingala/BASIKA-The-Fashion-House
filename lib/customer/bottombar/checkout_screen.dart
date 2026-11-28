
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../order/order_success_screen.dart';
import '../utils/app_colors.dart';
import '../utils/app_snackbar.dart';

class CheckoutScreen extends StatefulWidget {
  final double subtotal;
  final double deliveryCharge;
  final double discount;
  final double grandTotal;

  const CheckoutScreen({
    super.key,
    required this.subtotal,
    required this.deliveryCharge,
    required this.discount,
    required this.grandTotal,
  });

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _pincodeController = TextEditingController();
  final _addressController = TextEditingController();
  final _landmarkController = TextEditingController();
  final _cityController = TextEditingController();
  final _stateController = TextEditingController();

  String _paymentMethod = 'Cash on Delivery';
  bool _saving = false;

  // THEME COLORS

  bool get _isDark =>
      Theme.of(context).brightness == Brightness.dark;

  Color get _background =>
      _isDark ? const Color(0xFF151513) : AppColors.background;

  Color get _cardColor =>
      _isDark ? const Color(0xFF211F1B) : AppColors.cardBackground;

  Color get _surfaceColor =>
      _isDark ? const Color(0xFF292720) : AppColors.cream;

  Color get _primaryText =>
      _isDark ? Colors.white : AppColors.black;

  Color get _secondaryText =>
      _isDark ? Colors.white70 : AppColors.textSecondary;

  Color get _accent =>
      _isDark ? AppColors.champagneGold : AppColors.darkGold;

  Color get _gold =>
      _isDark ? AppColors.champagneGold : AppColors.gold;

  Color get _borderColor => _isDark
      ? Colors.white.withValues(alpha: 0.12)
      : AppColors.border;

  Color get _inputBackground =>
      _isDark ? const Color(0xFF292720) : AppColors.inputBackground;

  Color get _selectedBackground => _isDark
      ? AppColors.champagneGold.withValues(alpha: 0.12)
      : AppColors.lightGold.withValues(alpha: 0.30);

  @override
  void initState() {
    super.initState();
    _loadSavedAddress();
  }

  // LOAD SAVED ADDRESS

  Future<void> _loadSavedAddress() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('addresses')
          .doc('default')
          .get();

      if (!mounted || !doc.exists) return;

      final data = doc.data() ?? {};

      _nameController.text = (data['name'] ?? '').toString();
      _phoneController.text = (data['phone'] ?? '').toString();
      _pincodeController.text = (data['pincode'] ?? '').toString();
      _addressController.text = (data['address'] ?? '').toString();
      _landmarkController.text = (data['landmark'] ?? '').toString();
      _cityController.text = (data['city'] ?? '').toString();
      _stateController.text = (data['state'] ?? '').toString();

      setState(() {});
    } catch (e) {
      debugPrint('Address loading failed: $e');
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _pincodeController.dispose();
    _addressController.dispose();
    _landmarkController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    super.dispose();
  }

  // INPUT VALIDATION

  String? _validateName(String? value) {
    final text = value?.trim() ?? '';

    if (text.isEmpty) {
      return 'Please enter your full name';
    }

    if (text.length < 2) {
      return 'Name must have at least 2 characters';
    }

    if (!RegExp(r"^[a-zA-Z][a-zA-Z\s'.-]*$").hasMatch(text)) {
      return 'Please enter a valid name';
    }

    return null;
  }

  String? _validatePhone(String? value) {
    final text = value?.trim() ?? '';

    if (text.isEmpty) {
      return 'Please enter mobile number';
    }

    if (!RegExp(r'^[6-9][0-9]{9}$').hasMatch(text)) {
      return 'Enter a valid 10-digit mobile number';
    }

    return null;
  }

  String? _validatePincode(String? value) {
    final text = value?.trim() ?? '';

    if (text.isEmpty) {
      return 'Please enter PIN code';
    }

    if (!RegExp(r'^[0-9]{6}$').hasMatch(text)) {
      return 'PIN code must be exactly 6 digits';
    }

    return null;
  }

  String? _validateAddress(String? value) {
    final text = value?.trim() ?? '';

    if (text.isEmpty) {
      return 'Please enter your address';
    }

    if (text.length < 10) {
      return 'Please enter a complete address';
    }

    if (text.length > 200) {
      return 'Address cannot exceed 200 characters';
    }

    return null;
  }

  String? _validateLocation(String? value, String label) {
    final text = value?.trim() ?? '';

    if (text.isEmpty) {
      return 'Please enter $label';
    }

    if (text.length < 2) {
      return '$label must have at least 2 characters';
    }

    if (!RegExp(r"^[a-zA-Z][a-zA-Z\s'.-]*$").hasMatch(text)) {
      return 'Please enter a valid $label';
    }

    return null;
  }

  String? _validateLandmark(String? value) {
    final text = value?.trim() ?? '';

    if (text.length > 100) {
      return 'Landmark cannot exceed 100 characters';
    }

    return null;
  }

  double _toPrice(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }

  // SAVE AND PLACE ORDER

  Future<void> _saveAndContinue() async {
    if (_saving) return;

    if (!_formKey.currentState!.validate()) return;

    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      AppSnackbar.error(context, 'Please login to continue.');
      return;
    }

    if (_paymentMethod != 'Cash on Delivery') {
      AppSnackbar.info(
        context,
        'Online payment is coming soon. Please select Cash on Delivery.',
      );
      return;
    }

    setState(() => _saving = true);

    try {
      final firestore = FirebaseFirestore.instance;

      final cartRef = firestore
          .collection('users')
          .doc(user.uid)
          .collection('cart');

      final cartSnapshot = await cartRef.get();

      if (cartSnapshot.docs.isEmpty) {
        if (mounted) {
          AppSnackbar.info(
            context,
            'Your cart is empty. Add products before placing an order.',
          );
        }
        return;
      }

      // PREPARE PRODUCT REFERENCES

      final productRefs =
      <DocumentReference<Map<String, dynamic>>>[];

      final cartProductIds = <String>[];
      final cartCategoryIds = <String>[];

      for (final doc in cartSnapshot.docs) {
        final data = doc.data();

        final productId =
        (data['productId'] ?? '').toString().trim();

        final categoryId =
        (data['categoryId'] ?? '').toString().trim();

        if (productId.isEmpty) {
          throw Exception(
            'A cart item has an invalid product ID. Please update your cart.',
          );
        }

        if (categoryId.isEmpty || categoryId == 'products') {
          throw Exception(
            'Category information is missing for '
                '${data['name'] ?? 'a product'}. '
                'Please remove this product and add it to your cart again.',
          );
        }

        // products/{categoryId}/data/{productId}

        final productRef = firestore
            .collection('products')
            .doc(categoryId)
            .collection('data')
            .doc(productId);

        cartProductIds.add(productId);
        cartCategoryIds.add(categoryId);
        productRefs.add(productRef);
      }

      // CUSTOMER DETAILS

      final customer = {
        'name': _nameController.text.trim(),
        'phone': _phoneController.text.trim(),
        'pincode': _pincodeController.text.trim(),
        'address': _addressController.text.trim(),
        'landmark': _landmarkController.text.trim(),
        'city': _cityController.text.trim(),
        'state': _stateController.text.trim(),
      };

      final orderRef = firestore.collection('orders').doc();

      final addressRef = firestore
          .collection('users')
          .doc(user.uid)
          .collection('addresses')
          .doc('default');

      // FIRESTORE TRANSACTION

      final actualTotal = await firestore.runTransaction<double>(
            (transaction) async {
          final latestCartData = <Map<String, dynamic>>[];
          final latestProductData = <Map<String, dynamic>>[];

          // 1. READ CART DOCUMENTS

          for (final cartDoc in cartSnapshot.docs) {
            final snapshot =
            await transaction.get(cartDoc.reference);

            if (!snapshot.exists) {
              throw Exception(
                'Your cart changed. Please go back and try again.',
              );
            }

            latestCartData.add(snapshot.data() ?? {});
          }

          // 2. READ PRODUCT DOCUMENTS

          for (final productRef in productRefs) {
            final snapshot = await transaction.get(productRef);

            if (!snapshot.exists) {
              throw Exception(
                'A product is no longer available. '
                    'Please remove it from your cart and try again.',
              );
            }

            latestProductData.add(snapshot.data() ?? {});
          }

          // 3. VALIDATE STOCK AND PREPARE ITEMS

          final items = <Map<String, dynamic>>[];
          final stockUpdates = <Map<String, dynamic>>[];

          double calculatedSubtotal = 0;

          for (int i = 0; i < latestCartData.length; i++) {
            final cartData = latestCartData[i];
            final productData = latestProductData[i];

            final quantityValue = cartData['quantity'];

            final quantity = quantityValue is num
                ? quantityValue.toInt()
                : int.tryParse(
              quantityValue?.toString() ?? '',
            ) ??
                0;

            final price = _toPrice(productData['price']);

            if (quantity < 1 || price <= 0) {
              throw Exception(
                'Invalid product quantity or price in cart.',
              );
            }

            // STOCK VALIDATION

            final stockValue = productData['stock'];

            if (stockValue is! num) {
              throw Exception(
                'Stock information is missing for '
                    '${productData['name'] ?? 'a product'}.',
              );
            }

            final availableStock = stockValue.toInt();

            if (availableStock < quantity) {
              final productName = (
                  productData['name'] ??
                      cartData['name'] ??
                      'Product'
              ).toString();

              throw Exception(
                'Insufficient stock for $productName. '
                    'Available: $availableStock, requested: $quantity.',
              );
            }

            final lineTotal = price * quantity;

            calculatedSubtotal += lineTotal;

            final productId = cartProductIds[i];
            final categoryId = cartCategoryIds[i];

            items.add({
              'productId': productId,
              'categoryId': categoryId,
              'name': (
                  productData['name'] ??
                      cartData['name'] ??
                      'Product'
              ).toString(),
              'imageUrl': (
                  productData['imageUrl'] ??
                      cartData['imageUrl'] ??
                      ''
              ).toString(),
              'categoryName': (
                  productData['categoryName'] ??
                      productData['category'] ??
                      cartData['categoryName'] ??
                      ''
              ).toString(),
              'price': price,
              'quantity': quantity,
              'lineTotal': lineTotal,
            });

            stockUpdates.add({
              'productPath':
              'products/$categoryId/data/$productId',
              'quantity': quantity,
            });
          }

          // 4. CALCULATE DELIVERY AND TOTAL

          const freeDeliveryMinimum = 999.0;
          const standardDeliveryCharge = 49.0;

          final actualDelivery =
          calculatedSubtotal >= freeDeliveryMinimum
              ? 0.0
              : standardDeliveryCharge;

          const actualDiscount = 0.0;

          final total =
              calculatedSubtotal + actualDelivery - actualDiscount;

          // ALL READS COMPLETE. START WRITES.

          // 5. SAVE DEFAULT ADDRESS

          transaction.set(
            addressRef,
            {
              ...customer,
              'updatedAt': FieldValue.serverTimestamp(),
            },
            SetOptions(merge: true),
          );

          // 6. CREATE ORDER

          transaction.set(orderRef, {
            'orderId': orderRef.id,
            'userId': user.uid,
            'customer': customer,
            'items': items,
            'stockUpdates': stockUpdates,
            'itemCount': items.fold<int>(
              0,
                  (sum, item) =>
              sum + (item['quantity'] as int),
            ),
            'pricing': {
              'subtotal': calculatedSubtotal,
              'deliveryCharge': actualDelivery,
              'discount': actualDiscount,
              'grandTotal': total,
              'currency': 'INR',
            },
            'paymentMethod': 'Cash on Delivery',
            'paymentStatus': 'Pending',
            'orderStatus': 'Pending',
            'createdAt': FieldValue.serverTimestamp(),
            'updatedAt': FieldValue.serverTimestamp(),
          });

          // 7. DEDUCT PRODUCT STOCK

          for (int i = 0; i < latestCartData.length; i++) {
            final productData = latestProductData[i];

            final quantity = items[i]['quantity'] as int;

            final availableStock =
            (productData['stock'] as num).toInt();

            transaction.update(
              productRefs[i],
              {
                'stock': availableStock - quantity,
                'updatedAt': FieldValue.serverTimestamp(),
                'lastStockOrderId': orderRef.id,
              },
            );
          }

          // 8. CLEAR CART

          for (final cartDoc in cartSnapshot.docs) {
            transaction.delete(cartDoc.reference);
          }

          return total;
        },
      );

      if (!mounted) return;

      // 9. ORDER SUCCESS

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => OrderSuccessScreen(
            orderId: orderRef.id,
            total: actualTotal,
          ),
        ),
      );
    } catch (e, stackTrace) {
      debugPrint('BASIKA place order failed: $e');
      debugPrint('BASIKA order stack trace: $stackTrace');

      if (mounted) {
        AppSnackbar.error(
          context,
          'Order failed: '
              '${e.toString().replaceFirst('Exception: ', '')}',
        );
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  // MAIN UI

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: _isDark
            ? const Color(0xFF1D1C19)
            : AppColors.cream,
        foregroundColor: _primaryText,
        elevation: 0,
        centerTitle: false,
        titleSpacing: 20,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'BASIKA',
              style: TextStyle(
                color: _accent,
                fontSize: 10,
                letterSpacing: 3,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              'Checkout',
              style: TextStyle(
                color: _primaryText,
                fontSize: 21,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            height: 1,
            color: _borderColor,
          ),
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 20, 18, 28),
            children: [
              _buildTopBanner(),
              const SizedBox(height: 25),

              _sectionTitle(
                '01',
                Icons.location_on_outlined,
                'Delivery Address',
                'Where should we deliver your order?',
              ),

              const SizedBox(height: 14),
              _buildAddressCard(),
              const SizedBox(height: 26),

              _sectionTitle(
                '02',
                Icons.account_balance_wallet_outlined,
                'Payment Method',
                'Choose your preferred payment option',
              ),

              const SizedBox(height: 14),

              _paymentTile(
                'Cash on Delivery',
                'Pay when your order arrives',
                Icons.payments_outlined,
                true,
              ),

              const SizedBox(height: 10),

              _paymentTile(
                'UPI',
                'Google Pay, PhonePe, Paytm',
                Icons.account_balance_wallet_outlined,
                false,
              ),

              const SizedBox(height: 10),

              _paymentTile(
                'Credit / Debit Card',
                'Visa, Mastercard and more',
                Icons.credit_card_outlined,
                false,
              ),

              const SizedBox(height: 10),

              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _surfaceColor,
                  borderRadius: BorderRadius.circular(11),
                  border: Border.all(color: _borderColor),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      color: _accent,
                      size: 17,
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        'Online payment is coming soon. '
                            'Currently, Cash on Delivery is available.',
                        style: TextStyle(
                          color: _secondaryText,
                          fontSize: 11,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 26),

              _sectionTitle(
                '03',
                Icons.receipt_long_outlined,
                'Order Summary',
                'Review your order amount',
              ),

              const SizedBox(height: 14),
              _buildOrderSummary(),
              const SizedBox(height: 20),
              _buildTrustNote(),
              const SizedBox(height: 20),
              _buildPlaceOrderButton(),
              const SizedBox(height: 15),

              Center(
                child: Text(
                  'TIMELESS ELEGANCE • BASIKA',
                  style: TextStyle(
                    color: _accent,
                    fontSize: 9,
                    letterSpacing: 1.8,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // TOP BANNER

  Widget _buildTopBanner() {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: _isDark
            ? const Color(0xFF292720)
            : AppColors.black,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _gold.withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: _gold.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: _gold.withValues(alpha: 0.4),
              ),
            ),
            child: Icon(
              Icons.lock_outline_rounded,
              color: _gold,
              size: 22,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'COMPLETE YOUR ORDER',
                  style: TextStyle(
                    color: _gold,
                    fontSize: 10,
                    letterSpacing: 1.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'A beautiful choice is almost yours.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // SECTION TITLE

  Widget _sectionTitle(
      String number,
      IconData icon,
      String title,
      String subtitle,
      ) {
    return Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: _gold.withValues(alpha: 0.13),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: _gold.withValues(alpha: 0.2),
            ),
          ),
          child: Icon(
            icon,
            color: _accent,
            size: 21,
          ),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    number,
                    style: TextStyle(
                      color: _accent,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(width: 7),
                  Text(
                    title,
                    style: TextStyle(
                      color: _primaryText,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: TextStyle(
                  color: _secondaryText,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ADDRESS CARD

  Widget _buildAddressCard() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: _cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _borderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(
              alpha: _isDark ? 0.12 : 0.025,
            ),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          _field(
            _nameController,
            'Full Name',
            Icons.person_outline_rounded,
            keyboard: TextInputType.name,
            formatters: [
              FilteringTextInputFormatter.allow(
                RegExp(r"[a-zA-Z\s'.-]"),
              ),
              LengthLimitingTextInputFormatter(50),
            ],
            validator: _validateName,
          ),

          _field(
            _phoneController,
            'Mobile Number',
            Icons.phone_outlined,
            keyboard: TextInputType.phone,
            formatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(10),
            ],
            validator: _validatePhone,
          ),

          _field(
            _pincodeController,
            'PIN Code',
            Icons.markunread_mailbox_outlined,
            keyboard: TextInputType.number,
            formatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(6),
            ],
            validator: _validatePincode,
          ),

          _field(
            _addressController,
            'House No., Building, Street, Area',
            Icons.home_outlined,
            keyboard: TextInputType.streetAddress,
            maxLines: 2,
            formatters: [
              LengthLimitingTextInputFormatter(200),
            ],
            validator: _validateAddress,
          ),

          _field(
            _landmarkController,
            'Landmark (Optional)',
            Icons.place_outlined,
            keyboard: TextInputType.streetAddress,
            formatters: [
              LengthLimitingTextInputFormatter(100),
            ],
            validator: _validateLandmark,
          ),

          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _field(
                  _cityController,
                  'City',
                  Icons.location_city_outlined,
                  keyboard: TextInputType.name,
                  formatters: [
                    FilteringTextInputFormatter.allow(
                      RegExp(r"[a-zA-Z\s'.-]"),
                    ),
                    LengthLimitingTextInputFormatter(40),
                  ],
                  validator: (v) =>
                      _validateLocation(v, 'city'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _field(
                  _stateController,
                  'State',
                  Icons.map_outlined,
                  keyboard: TextInputType.name,
                  formatters: [
                    FilteringTextInputFormatter.allow(
                      RegExp(r"[a-zA-Z\s'.-]"),
                    ),
                    LengthLimitingTextInputFormatter(40),
                  ],
                  validator: (v) =>
                      _validateLocation(v, 'state'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // INPUT FIELD

  Widget _field(
      TextEditingController controller,
      String label,
      IconData icon, {
        TextInputType? keyboard,
        List<TextInputFormatter>? formatters,
        String? Function(String?)? validator,
        int maxLines = 1,
      }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboard,
        inputFormatters: formatters,
        validator: validator,
        maxLines: maxLines,
        textCapitalization: TextCapitalization.words,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        style: TextStyle(
          color: _primaryText,
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
        decoration: InputDecoration(
          prefixIcon: Icon(
            icon,
            size: 19,
            color: _accent,
          ),
          labelText: label,
          labelStyle: TextStyle(
            color: _secondaryText,
            fontSize: 12,
          ),
          filled: true,
          fillColor: _inputBackground,
          errorStyle: const TextStyle(
            color: AppColors.error,
            fontSize: 10,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(11),
            borderSide: BorderSide(color: _borderColor),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(11),
            borderSide: BorderSide(color: _borderColor),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(11),
            borderSide: BorderSide(
              color: _gold,
              width: 1.4,
            ),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(11),
            borderSide: const BorderSide(
              color: AppColors.error,
            ),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(11),
            borderSide: const BorderSide(
              color: AppColors.error,
              width: 1.2,
            ),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 14,
          ),
        ),
      ),
    );
  }

  // PAYMENT TILE

  Widget _paymentTile(
      String method,
      String subtitle,
      IconData icon,
      bool enabled,
      ) {
    final selected = _paymentMethod == method;

    return InkWell(
      onTap: enabled
          ? () => setState(() => _paymentMethod = method)
          : () {
        AppSnackbar.info(
          context,
          'This payment option is coming soon.',
        );
      },
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: selected ? _selectedBackground : _cardColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? _gold : _borderColor,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: _gold.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(
                icon,
                color: _accent,
                size: 21,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    method,
                    style: TextStyle(
                      color: _primaryText,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    enabled ? subtitle : '$subtitle • Coming soon',
                    style: TextStyle(
                      color: _secondaryText,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              selected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_off_rounded,
              color: selected ? _accent : _secondaryText,
              size: 21,
            ),
          ],
        ),
      ),
    );
  }

  // ORDER SUMMARY

  Widget _buildOrderSummary() {
    final isFreeDelivery = widget.deliveryCharge == 0;

    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: _cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _borderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(
              alpha: _isDark ? 0.12 : 0.025,
            ),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'PRICE DETAILS',
                  style: TextStyle(
                    color: _accent,
                    fontSize: 10,
                    letterSpacing: 1.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Icon(
                Icons.receipt_long_outlined,
                color: _gold,
                size: 19,
              ),
            ],
          ),

          const SizedBox(height: 18),

          _summaryRow('Item total', widget.subtotal),

          const SizedBox(height: 13),

          _summaryRow(
            'Delivery charge',
            widget.deliveryCharge,
            free: isFreeDelivery,
          ),

          const SizedBox(height: 13),

          _summaryRow(
            'Discount',
            -widget.discount,
            discount: widget.discount > 0,
          ),

          Padding(
            padding: const EdgeInsets.symmetric(vertical: 17),
            child: Divider(
              color: _borderColor,
              height: 1,
            ),
          ),

          Row(
            children: [
              Expanded(
                child: Text(
                  'Total Payable',
                  style: TextStyle(
                    color: _primaryText,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Text(
                '₹${widget.grandTotal.toStringAsFixed(0)}',
                style: TextStyle(
                  color: _accent,
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          if (isFreeDelivery) ...[
            const SizedBox(height: 13),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.success.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(9),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.check_circle_outline_rounded,
                    color: AppColors.success,
                    size: 16,
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Congratulations! Your delivery is FREE.',
                      style: TextStyle(
                        color: AppColors.success,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _summaryRow(
      String label,
      double amount, {
        bool free = false,
        bool discount = false,
      }) {
    final value = free
        ? 'FREE'
        : '${discount && amount < 0 ? '-' : ''}₹${amount.abs().toStringAsFixed(0)}';

    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              color: _secondaryText,
              fontSize: 12,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: free || discount
                ? AppColors.success
                : _primaryText,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  // TRUST NOTE

  Widget _buildTrustNote() {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: _surfaceColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _borderColor),
      ),
      child: Row(
        children: [
          Icon(
            Icons.verified_user_outlined,
            color: _accent,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Your order details are securely saved. '
                  'Pay only when your order is delivered.',
              style: TextStyle(
                color: _secondaryText,
                fontSize: 11,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // PLACE ORDER BUTTON

  Widget _buildPlaceOrderButton() {
    return SizedBox(
      height: 55,
      child: ElevatedButton(
        onPressed: _saving ? null : _saveAndContinue,
        style: ElevatedButton.styleFrom(
          backgroundColor: _isDark
              ? AppColors.champagneGold
              : AppColors.primaryButton,
          foregroundColor: _isDark
              ? const Color(0xFF171613)
              : AppColors.primaryButtonText,
          disabledBackgroundColor: _secondaryText,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(13),
            side: BorderSide(
              color: _gold,
              width: 1,
            ),
          ),
        ),
        child: _saving
            ? SizedBox(
          width: 22,
          height: 22,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: _isDark
                ? const Color(0xFF171613)
                : AppColors.gold,
          ),
        )
            : Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.lock_outline_rounded,
              color: _isDark
                  ? const Color(0xFF171613)
                  : AppColors.gold,
              size: 17,
            ),
            const SizedBox(width: 10),
            const Text(
              'PLACE ORDER',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 12,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              Icons.arrow_forward_rounded,
              color: _isDark
                  ? const Color(0xFF171613)
                  : AppColors.gold,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }
}
