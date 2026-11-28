
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../basika_luxury_background.dart';
import '../utils/app_colors.dart';
import '../utils/app_snackbar.dart';

class MyOrdersScreen extends StatefulWidget {
  const MyOrdersScreen({super.key});

  @override
  State<MyOrdersScreen> createState() => _MyOrdersScreenState();
}

class _MyOrdersScreenState extends State<MyOrdersScreen> {
  bool _errorSnackbarShown = false;

  bool get _isDark =>
      Theme.of(context).brightness == Brightness.dark;

  Color get _primaryText =>
      Theme.of(context).colorScheme.onSurface;

  Color get _secondaryText => _isDark
      ? Theme.of(context).colorScheme.onSurfaceVariant
      : AppColors.textSecondary;

  Color get _accent =>
      _isDark ? AppColors.champagneGold : AppColors.darkGold;

  Color get _gold =>
      _isDark ? AppColors.champagneGold : AppColors.gold;

  Color get _cardColor =>
      Theme.of(context).colorScheme.surface;

  Color get _borderColor => _isDark
      ? Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.45)
      : AppColors.border;

  Color get _softBackground => _isDark
      ? const Color(0xFF302C25)
      : AppColors.cream;

  String _money(dynamic value) {
    final amount = value is num
        ? value.toDouble()
        : double.tryParse('$value') ?? 0;

    return '₹${amount.toStringAsFixed(0)}';
  }

  String _date(dynamic value) {
    DateTime? date;

    if (value is Timestamp) {
      date = value.toDate();
    } else if (value is DateTime) {
      date = value;
    }

    if (date == null) return 'Date not available';

    final d = date.toLocal();

    return '${d.day.toString().padLeft(2, '0')}/'
        '${d.month.toString().padLeft(2, '0')}/'
        '${d.year}  '
        '${d.hour.toString().padLeft(2, '0')}:'
        '${d.minute.toString().padLeft(2, '0')}';
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'delivered':
        return AppColors.success;
      case 'cancelled':
        return AppColors.error;
      case 'shipped':
        return _accent;
      case 'confirmed':
        return AppColors.success;
      default:
        return AppColors.warning;
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return Scaffold(
        backgroundColor: Colors.transparent,
        body: BASIKALuxuryBackground(
          child: SafeArea(
            child: Center(
              child: Text(
                'Please login to view your orders.',
                style: TextStyle(
                  color: _secondaryText,
                  fontSize: 14,
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: BASIKALuxuryBackground(
        child: SafeArea(
          child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: FirebaseFirestore.instance
                .collection('orders')
                .where('userId', isEqualTo: user.uid)
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                _showErrorSnackbar();
                return _buildErrorState();
              }

              if (snapshot.connectionState == ConnectionState.waiting &&
                  !snapshot.hasData) {
                return Center(
                  child: CircularProgressIndicator(
                    color: _gold,
                    strokeWidth: 2,
                  ),
                );
              }

              if (!snapshot.hasData) {
                return _buildEmptyState();
              }

              final docs = [...snapshot.data!.docs];

              docs.sort((a, b) {
                final av = a.data()['createdAt'];
                final bv = b.data()['createdAt'];

                final ad = av is Timestamp
                    ? av.millisecondsSinceEpoch
                    : 0;

                final bd = bv is Timestamp
                    ? bv.millisecondsSinceEpoch
                    : 0;

                return bd.compareTo(ad);
              });

              if (docs.isEmpty) {
                return _buildEmptyState();
              }

              return ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: docs.length,
                separatorBuilder: (_, __) =>
                const SizedBox(height: 16),
                itemBuilder: (context, index) {
                  final doc = docs[index];
                  final data = doc.data();

                  final customer = Map<String, dynamic>.from(
                    data['customer'] ?? {},
                  );

                  final pricing = Map<String, dynamic>.from(
                    data['pricing'] ?? {},
                  );

                  final rawItems = data['items'];

                  final items = rawItems is List
                      ? rawItems
                      .whereType<Map>()
                      .map((e) => Map<String, dynamic>.from(e))
                      .toList()
                      : <Map<String, dynamic>>[];

                  final status =
                  (data['orderStatus'] ?? 'Pending').toString();

                  final statusColor = _statusColor(status);

                  final orderId =
                  (data['orderId'] ?? doc.id).toString();

                  final shortOrderId = orderId.length > 10
                      ? orderId.substring(0, 10)
                      : orderId;

                  final address = [
                    customer['address'],
                    customer['landmark'],
                    customer['city'],
                    customer['state'],
                    customer['pincode'],
                  ]
                      .where((e) =>
                  e != null && '$e'.trim().isNotEmpty)
                      .join(', ');

                  return _buildOrderCard(
                    data: data,
                    customer: customer,
                    pricing: pricing,
                    items: items,
                    status: status,
                    statusColor: statusColor,
                    shortOrderId: shortOrderId,
                    address: address,
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }

  // ORDER CARD

  Widget _buildOrderCard({
    required Map<String, dynamic> data,
    required Map<String, dynamic> customer,
    required Map<String, dynamic> pricing,
    required List<Map<String, dynamic>> items,
    required String status,
    required Color statusColor,
    required String shortOrderId,
    required String address,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: _cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _borderColor),
        boxShadow: [
          BoxShadow(
            color: _primaryText.withValues(
              alpha: _isDark ? 0.07 : 0.035,
            ),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ORDER HEADER

            Row(
              children: [
                Expanded(
                  child: Text(
                    'Order #$shortOrderId',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: _primaryText,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    status,
                    style: TextStyle(
                      color: statusColor,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 8),

            Row(
              children: [
                Icon(
                  Icons.calendar_today_outlined,
                  size: 13,
                  color: _accent,
                ),
                const SizedBox(width: 7),
                Text(
                  _date(data['createdAt']),
                  style: TextStyle(
                    fontSize: 12,
                    color: _secondaryText,
                  ),
                ),
              ],
            ),

            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Divider(height: 1, color: _borderColor),
            ),

            // ORDER ITEMS

            if (items.isEmpty)
              Text(
                'Product details are not available for this order.',
                style: TextStyle(
                  fontSize: 13,
                  color: _secondaryText,
                ),
              ),

            ...items.map((item) {
              final qty = item['quantity'] ?? 1;
              final quantity = qty is num ? qty : 1;

              final image = (item['imageUrl'] ?? '').toString();
              final price = item['price'] ?? 0;

              final lineTotal = item['lineTotal'] ??
                  ((price is num ? price : 0) * quantity);

              return Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(9),
                      child: SizedBox(
                        width: 65,
                        height: 70,
                        child: image.isEmpty
                            ? _imagePlaceholder()
                            : Image.network(
                          image,
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) =>
                              _imagePlaceholder(),
                        ),
                      ),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            (item['name'] ?? 'Product').toString(),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: _primaryText,
                            ),
                          ),

                          const SizedBox(height: 6),

                          Text(
                            'Qty: $quantity',
                            style: TextStyle(
                              fontSize: 12,
                              color: _secondaryText,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(width: 8),

                    Text(
                      _money(lineTotal),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: _primaryText,
                      ),
                    ),
                  ],
                ),
              );
            }),

            Divider(height: 18, color: _borderColor),

            // PRICE DETAILS

            _row(
              'Item total',
              _money(pricing['subtotal']),
            ),

            const SizedBox(height: 9),

            _row(
              'Delivery charge',
              (pricing['deliveryCharge'] ?? 0) == 0
                  ? 'FREE'
                  : _money(pricing['deliveryCharge']),
            ),

            const SizedBox(height: 9),

            _row(
              'Discount',
              _money(pricing['discount'] ?? 0),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(vertical: 13),
              child: Divider(height: 1, color: _borderColor),
            ),

            _row(
              'Total paid / payable',
              _money(pricing['grandTotal']),
              bold: true,
            ),

            const SizedBox(height: 14),

            // PAYMENT DETAILS

            Container(
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(
                color: _softBackground,
                borderRadius: BorderRadius.circular(9),
                border: Border.all(
                  color: _borderColor,
                  width: 0.6,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.payment_outlined,
                    size: 17,
                    color: _accent,
                  ),

                  const SizedBox(width: 8),

                  Expanded(
                    child: Text(
                      'Payment: ${(data['paymentMethod'] ?? 'Not specified').toString()}',
                      style: TextStyle(
                        fontSize: 11,
                        color: _secondaryText,
                      ),
                    ),
                  ),

                  Text(
                    (data['paymentStatus'] ?? 'Pending').toString(),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: _primaryText,
                    ),
                  ),
                ],
              ),
            ),

            // DELIVERY ADDRESS

            if (address.isNotEmpty) ...[
              const SizedBox(height: 15),

              Text(
                'DELIVERY ADDRESS',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                  color: _accent,
                ),
              ),

              const SizedBox(height: 9),

              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.location_on_outlined,
                    size: 18,
                    color: _accent,
                  ),

                  const SizedBox(width: 8),

                  Expanded(
                    child: Text(
                      '${customer['name'] ?? ''} • ${customer['phone'] ?? ''}\n$address',
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.6,
                        color: _secondaryText,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  // IMAGE PLACEHOLDER

  Widget _imagePlaceholder() {
    return Container(
      color: _softBackground,
      child: Icon(
        Icons.image_not_supported_outlined,
        color: _accent,
        size: 25,
      ),
    );
  }

  // EMPTY STATE

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 110,
              width: 110,
              decoration: BoxDecoration(
                color: _gold.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.shopping_bag_outlined,
                size: 48,
                color: _accent,
              ),
            ),

            const SizedBox(height: 23),

            Text(
              'NO ORDERS YET',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.8,
                color: _accent,
              ),
            ),

            const SizedBox(height: 10),

            Text(
              'Your BASIKA orders will appear here.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                height: 1.5,
                color: _secondaryText,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ERROR STATE

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.cloud_off_outlined,
              size: 50,
              color: _accent,
            ),

            const SizedBox(height: 16),

            Text(
              'Unable to load orders.',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: _primaryText,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              'Please check your internet connection and Firestore rules.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                height: 1.5,
                color: _secondaryText,
              ),
            ),

            const SizedBox(height: 18),

            ElevatedButton(
              onPressed: () {
                AppSnackbar.info(
                  context,
                  'Please try again in a moment.',
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: _gold,
                foregroundColor: _isDark
                    ? const Color(0xFF171613)
                    : AppColors.black,
                elevation: 0,
              ),
              child: const Text('OK'),
            ),
          ],
        ),
      ),
    );
  }

  // COMMON ROW

  Widget _row(
      String label,
      String value, {
        bool bold = false,
      }) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: bold ? 14 : 12,
              fontWeight:
              bold ? FontWeight.w700 : FontWeight.normal,
              color: _secondaryText,
            ),
          ),
        ),

        Text(
          value,
          style: TextStyle(
            fontSize: bold ? 17 : 13,
            fontWeight:
            bold ? FontWeight.w700 : FontWeight.w600,
            color: bold ? _accent : _primaryText,
          ),
        ),
      ],
    );
  }

  // SHOW ERROR SNACKBAR ONCE

  void _showErrorSnackbar() {
    if (_errorSnackbarShown) return;

    _errorSnackbarShown = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      AppSnackbar.error(
        context,
        'Unable to load orders. Please check your connection.',
      );
    });
  }
}
