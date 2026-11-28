
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../services/email_notification_service.dart';

class AdminOrdersScreen extends StatefulWidget {
  const AdminOrdersScreen({super.key});

  @override
  State<AdminOrdersScreen> createState() => _AdminOrdersScreenState();
}

class _AdminOrdersScreenState extends State<AdminOrdersScreen> {
  bool _checkingAdmin = true;
  bool _isAdmin = false;
  bool _bulkUpdating = false;

  final Set<String> _selectedOrderIds = {};

  String? _accessError;
  String _filter = 'All';

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // RIGHT SIDE ORDER LIST SCROLLBAR
  final ScrollController _ordersScrollController = ScrollController();

  // BASIKA LUXURY COLOR PALETTE
  static const Color _black = Color(0xFF171717);
  static const Color _gold = Color(0xFFC6A15B);
  static const Color _cream = Color(0xFFF6F3EC);
  static const Color _white = Colors.white;
  static const Color _muted = Color(0xFF888888);
  static const Color _border = Color(0xFFE9E2D6);

  static const List<String> _statuses = [
    'All',
    'Pending',
    'Confirmed',
    'Shipped',
    'Delivered',
    'Cancelled',
  ];

  String? get _targetStatus {
    switch (_filter) {
      case 'Pending':
        return 'Confirmed';
      case 'Confirmed':
        return 'Shipped';
      case 'Shipped':
        return 'Delivered';
      default:
        return null;
    }
  }

  String get _bulkButtonLabel {
    switch (_filter) {
      case 'Pending':
        return 'Confirm';
      case 'Confirmed':
        return 'Ship';
      case 'Shipped':
        return 'Deliver';
      default:
        return '';
    }
  }

  @override
  void initState() {
    super.initState();
    _checkAdmin();
  }

  @override
  void dispose() {
    _ordersScrollController.dispose();
    super.dispose();
  }

  // ADMIN ACCESS CHECK
  Future<void> _checkAdmin() async {
    try {
      final user = FirebaseAuth.instance.currentUser;

      if (user == null) {
        throw Exception('Please sign in first.');
      }

      final token = await user.getIdTokenResult(true);
      final allowed = token.claims?['admin'] == true;

      if (!mounted) return;

      setState(() {
        _isAdmin = allowed;
        _checkingAdmin = false;

        if (!allowed) {
          _accessError = 'Admin access is required to view orders.';
        }
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _checkingAdmin = false;
        _accessError =
        'Unable to verify admin access. Please sign in again.';
      });
    }
  }

  // LUXURY SNACKBAR
  void _showLuxurySnackBar(
      String message, {
        bool isError = false,
      }) {
    if (!mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();

    messenger.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: Colors.transparent,
        elevation: 0,
        padding: EdgeInsets.zero,
        content: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: _cream,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: _gold),
          ),
          child: Row(
            children: [
              Icon(
                isError
                    ? Icons.error_outline
                    : Icons.check_circle_outline,
                color: _gold,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  message,
                  style: const TextStyle(
                    color: _black,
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

  // CREATE CUSTOMER ORDER STATUS NOTIFICATION
  void _addCustomerStatusNotification({
    required WriteBatch batch,
    required String orderId,
    required Map<String, dynamic> order,
    required String status,
  }) {
    final userId = (order['userId'] ?? '').toString().trim();

    if (userId.isEmpty) {
      throw Exception('Customer userId missing in order $orderId');
    }

    final customer = order['customer'] is Map
        ? Map<String, dynamic>.from(order['customer'] as Map)
        : <String, dynamic>{};

    final customerName =
    (customer['name'] ?? 'Customer').toString();

    final messages = <String, String>{
      'Confirmed': 'Your order has been confirmed successfully.',
      'Shipped': 'Your order is on its way!',
      'Delivered': 'Your order has been delivered successfully.',
      'Cancelled': 'Your order has been cancelled.',
    };

    final notificationRef = _firestore
        .collection('users')
        .doc(userId)
        .collection('notifications')
        .doc();

    batch.set(notificationRef, {
      'title': 'Order $status',
      'body': messages[status] ?? 'Your order status has been updated.',
      'orderId': orderId,
      'shortOrderId': _shortOrderId(orderId),
      'status': status,
      'customerName': customerName,
      'isRead': false,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // BULK UPDATE SELECTED ORDERS
  Future<void> _bulkUpdateSelectedOrders(
      List<QueryDocumentSnapshot<Map<String, dynamic>>> selectedDocs,
      ) async {
    final targetStatus = _targetStatus;

    if (_bulkUpdating ||
        selectedDocs.isEmpty ||
        targetStatus == null) {
      return;
    }

    final action = _bulkButtonLabel;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: _cream,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: Text(
            '$action Selected Orders?',
            style: const TextStyle(
              color: _black,
              fontWeight: FontWeight.w800,
            ),
          ),
          content: Text(
            '${selectedDocs.length} selected orders will be marked as $targetStatus.',
            style: const TextStyle(color: _muted),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text(
                'Cancel',
                style: TextStyle(color: _muted),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: _gold,
                foregroundColor: _black,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(
                action,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    setState(() => _bulkUpdating = true);

    try {
      // Two writes per order: order update + notification.
      // Keep chunks below Firestore's 500-write batch limit.
      for (int i = 0; i < selectedDocs.length; i += 200) {
        final end = (i + 200 < selectedDocs.length)
            ? i + 200
            : selectedDocs.length;

        final batch = _firestore.batch();

        for (final doc in selectedDocs.sublist(i, end)) {
          final orderData = doc.data();

          final updates = <String, dynamic>{
            'orderStatus': targetStatus,
            'updatedAt': FieldValue.serverTimestamp(),
          };

          if (targetStatus == 'Delivered') {
            updates['deliveredAt'] = FieldValue.serverTimestamp();
          }

          batch.update(doc.reference, updates);

          _addCustomerStatusNotification(
            batch: batch,
            orderId: doc.id,
            order: orderData,
            status: targetStatus,
          );
        }

        await batch.commit();
      }

      // Send each customer's status email only once.
      for (final doc in selectedDocs) {
        await EmailNotificationService.sendCustomerStatusEmail(
          documentId: doc.id,
          order: doc.data(),
          status: targetStatus,
        );
      }

      if (!mounted) return;

      setState(() {
        _selectedOrderIds.clear();
      });

      _showLuxurySnackBar(
        '${selectedDocs.length} orders moved to $targetStatus successfully!',
      );
    } catch (e) {
      debugPrint('BULK STATUS UPDATE ERROR: $e');

      if (!mounted) return;

      _showLuxurySnackBar(
        'Unable to update selected orders.',
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() => _bulkUpdating = false);
      }
    }
  }


  // INDIVIDUAL ORDER STATUS UPDATE
  Future<void> _updateStatus(String orderId, String status) async {
    try {
      final orderRef = _firestore.collection('orders').doc(orderId);

      final orderSnapshot = await orderRef.get();

      if (!orderSnapshot.exists) {
        throw Exception('Order not found.');
      }

      final orderData = orderSnapshot.data()!;

      final previousStatus =
      (orderData['orderStatus'] ?? 'Pending').toString();

      // Do not create duplicate notification.
      if (previousStatus == status) return;

      final updates = <String, dynamic>{
        'orderStatus': status,
        'updatedAt': FieldValue.serverTimestamp(),
      };

      if (status == 'Delivered') {
        updates['deliveredAt'] = FieldValue.serverTimestamp();
      } else if (status == 'Cancelled') {
        updates['cancelledAt'] = FieldValue.serverTimestamp();
      }

      // Update order and create notification together.
      final batch = _firestore.batch();

      batch.update(orderRef, updates);

      _addCustomerStatusNotification(
        batch: batch,
        orderId: orderId,
        order: orderData,
        status: status,
      );

      await batch.commit();

      // Existing EmailJS functionality.
      if (['Confirmed', 'Shipped', 'Delivered'].contains(status)) {
        await EmailNotificationService.sendCustomerStatusEmail(
          documentId: orderId,
          order: orderData,
          status: status,
        );
      }

      if (!mounted) return;

      setState(() {
        _selectedOrderIds.remove(orderId);
      });

      _showLuxurySnackBar('Order marked as $status.');
    } catch (e) {
      debugPrint('UPDATE STATUS ERROR: $e');

      if (!mounted) return;

      _showLuxurySnackBar(
        'Could not update order status.',
        isError: true,
      );
    }
  }


  double _numberToDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0.0;
  }

  String _shortOrderId(String id) {
    return id.substring(0, id.length > 8 ? 8 : id.length);
  }

  String _formatDate(dynamic value) {
    if (value is! Timestamp) return 'Date unavailable';

    final date = value.toDate();

    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year;

    final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final minute = date.minute.toString().padLeft(2, '0');
    final period = date.hour >= 12 ? 'PM' : 'AM';

    return '$day/$month/$year • $hour:$minute $period';
  }

  Color _statusColor(String status) {
    return _gold;
  }

  Widget _statusBadge(String status) {
    final color = _statusColor(status);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 11,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.65)),
      ),
      child: Text(
        status.toUpperCase(),
        style: const TextStyle(
          color: _black,
          fontSize: 10,
          fontWeight: FontWeight.w900,
          letterSpacing: 1,
        ),
      ),
    );
  }

  // PRODUCT IMAGE
  Widget _productImage(String? imageUrl) {
    return Container(
      height: 78,
      width: 68,
      decoration: BoxDecoration(
        color: _border,
        borderRadius: BorderRadius.circular(11),
      ),
      clipBehavior: Clip.antiAlias,
      child: imageUrl != null && imageUrl.trim().isNotEmpty
          ? Image.network(
        imageUrl,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => const Icon(
          Icons.image_not_supported_outlined,
          color: _muted,
          size: 25,
        ),
      )
          : const Icon(
        Icons.shopping_bag_outlined,
        color: _gold,
        size: 27,
      ),
    );
  }

  // ORDER CARD - BASIKA LUXURY 3D REFERENCE LAYOUT
  Widget _buildOrderCard(
      QueryDocumentSnapshot<Map<String, dynamic>> doc,
      ) {
    final data = doc.data();

    final customer = Map<String, dynamic>.from(
      data['customer'] as Map? ?? {},
    );

    final pricing = Map<String, dynamic>.from(
      data['pricing'] as Map? ?? {},
    );

    final rawItems = data['items'] as List? ?? [];

    final items = rawItems
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();

    final status = (data['orderStatus'] ?? 'Pending').toString();
    final total = _numberToDouble(pricing['grandTotal']);

    final customerName =
    (customer['name'] ?? 'Customer').toString();

    final phone = (customer['phone'] ?? '').toString();

    final address = [
      customer['address'],
      customer['landmark'],
      customer['city'],
      customer['state'],
      customer['pincode'],
    ]
        .where(
          (part) =>
      part != null && part.toString().trim().isNotEmpty,
    )
        .join(', ');

    final paymentMethod =
    (data['paymentMethod'] ?? 'Not specified').toString();

    final canSelect = _filter == status &&
        ['Pending', 'Confirmed', 'Shipped'].contains(status);

    Widget detailRow(IconData icon, String text) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 9),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 16, color: _gold),
            const SizedBox(width: 9),
            Expanded(
              child: Text(
                text,
                style: const TextStyle(
                  color: _black,
                  fontSize: 12,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      );
    }

    Widget sectionTitle(String title) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 15),
        child: Text(
          title,
          style: const TextStyle(
            color: _gold,
            fontSize: 11,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.4,
          ),
        ),
      );
    }

    Widget productRow(Map<String, dynamic> item) {
      final name = (item['name'] ?? 'Product').toString();
      final imageUrl = item['imageUrl']?.toString();
      final quantity = item['quantity'] ?? 1;

      final price = _numberToDouble(item['price']);
      final lineTotal = _numberToDouble(item['lineTotal']);

      return Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: _cream,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _border, width: 1),
        ),
        child: Row(
          children: [
            _productImage(imageUrl),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: _black,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    '₹${price.toStringAsFixed(0)} × $quantity',
                    style: const TextStyle(
                      color: _muted,
                      fontSize: 11,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '₹${lineTotal.toStringAsFixed(0)}',
                    style: const TextStyle(
                      color: _gold,
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    Widget customerSection() {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          sectionTitle('CUSTOMER DETAILS'),
          detailRow(Icons.person_outline_rounded, customerName),
          if (phone.isNotEmpty)
            detailRow(Icons.phone_outlined, phone),
          if (address.isNotEmpty)
            detailRow(Icons.location_on_outlined, address),
        ],
      );
    }

    Widget productsSection() {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          sectionTitle('ORDER ITEMS'),
          if (items.isEmpty)
            const Text(
              'No product details available',
              style: TextStyle(color: _muted, fontSize: 12),
            )
          else
            ...items.map(productRow),
        ],
      );
    }

    Widget topInfo(
        String label,
        String value, {
          bool highlight = false,
          IconData? icon,
        }) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (icon != null) ...[
                Icon(icon, color: _gold, size: 14),
                const SizedBox(width: 5),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: _muted,
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.7,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: highlight ? _gold : _black,
              fontSize: highlight ? 17 : 11,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      );
    }

    Widget orderStatusInfo() {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'ORDER STATUS',
            style: TextStyle(
              color: _muted,
              fontSize: 9,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.7,
            ),
          ),
          const SizedBox(height: 7),
          _statusBadge(status),
        ],
      );
    }

    Widget statusSelector() {
      return Row(
        children: [
          const Icon(Icons.sync_alt_rounded, color: _gold, size: 18),
          const SizedBox(width: 9),
          const Text(
            'UPDATE STATUS',
            style: TextStyle(
              color: _muted,
              fontSize: 10,
              fontWeight: FontWeight.w900,
              letterSpacing: 1,
            ),
          ),
          const Spacer(),
          DropdownButton<String>(
            value: _statuses.contains(status) && status != 'All'
                ? status
                : 'Pending',
            dropdownColor: _white,
            iconEnabledColor: _gold,
            underline: const SizedBox(),
            style: const TextStyle(
              color: _black,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
            items: _statuses
                .where((value) => value != 'All')
                .map(
                  (value) => DropdownMenuItem<String>(
                value: value,
                child: Text(value),
              ),
            )
                .toList(),
            onChanged: (value) {
              if (value != null && value != status) {
                _updateStatus(doc.id, value);
              }
            },
          ),
        ],
      );
    }

    return Container(
      margin: const EdgeInsets.only(
        bottom: 20,
        left: 2,
        right: 2,
        top: 3,
      ),
      decoration: BoxDecoration(
        color: _white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: _border, width: 1),
        boxShadow: [
          BoxShadow(
            color: _black.withOpacity(0.10),
            blurRadius: 22,
            spreadRadius: 1,
            offset: const Offset(0, 8),
          ),
          BoxShadow(
            color: _gold.withOpacity(0.10),
            blurRadius: 8,
            spreadRadius: 0,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          // TOP INFORMATION SECTION
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: 17,
              vertical: 16,
            ),
            decoration: const BoxDecoration(
              color: _cream,
              border: Border(
                bottom: BorderSide(color: _border, width: 1.2),
              ),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final compact = constraints.maxWidth < 520;

                if (compact) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: topInfo(
                              'PAYMENT METHOD',
                              paymentMethod,
                              icon: Icons.payment_rounded,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: topInfo(
                              'ORDER TOTAL',
                              '₹${total.toStringAsFixed(0)}',
                              highlight: true,
                              icon: Icons.currency_rupee_rounded,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: topInfo(
                              'DATE & TIME',
                              _formatDate(data['createdAt']),
                              icon: Icons.calendar_month_outlined,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(child: orderStatusInfo()),
                        ],
                      ),
                    ],
                  );
                }

                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: topInfo(
                        'PAYMENT METHOD',
                        paymentMethod,
                        icon: Icons.payment_rounded,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: topInfo(
                        'ORDER TOTAL',
                        '₹${total.toStringAsFixed(0)}',
                        highlight: true,
                        icon: Icons.currency_rupee_rounded,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: topInfo(
                        'DATE & TIME',
                        _formatDate(data['createdAt']),
                        icon: Icons.calendar_month_outlined,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: orderStatusInfo()),
                  ],
                );
              },
            ),
          ),

          // ORDER ID ROW
          Padding(
            padding: const EdgeInsets.fromLTRB(17, 13, 17, 10),
            child: Row(
              children: [
                const Icon(
                  Icons.receipt_long_rounded,
                  color: _gold,
                  size: 17,
                ),
                const SizedBox(width: 8),
                Text(
                  'ORDER #${_shortOrderId(doc.id).toUpperCase()}',
                  style: const TextStyle(
                    color: _black,
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.8,
                  ),
                ),
                const Spacer(),
                if (canSelect)
                  Checkbox(
                    value: _selectedOrderIds.contains(doc.id),
                    activeColor: _gold,
                    checkColor: _black,
                    side: const BorderSide(color: _gold),
                    onChanged: (value) {
                      setState(() {
                        if (value == true) {
                          _selectedOrderIds.add(doc.id);
                        } else {
                          _selectedOrderIds.remove(doc.id);
                        }
                      });
                    },
                  ),
              ],
            ),
          ),

          const Divider(height: 1, color: _border),

          // CUSTOMER + PRODUCT DETAILS
          Container(
            width: double.infinity,
            color: _white,
            padding: const EdgeInsets.all(17),
            child: LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth < 560) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      customerSection(),
                      const SizedBox(height: 18),
                      const Divider(color: _border, height: 1),
                      const SizedBox(height: 16),
                      productsSection(),
                    ],
                  );
                }

                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 4, child: customerSection()),
                    Container(
                      width: 1,
                      height: 150,
                      margin: const EdgeInsets.symmetric(horizontal: 20),
                      color: _border,
                    ),
                    Expanded(flex: 6, child: productsSection()),
                  ],
                );
              },
            ),
          ),

          // BOTTOM STATUS UPDATE SECTION
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: 17,
              vertical: 9,
            ),
            decoration: const BoxDecoration(
              color: _cream,
              border: Border(
                top: BorderSide(color: _border, width: 1.2),
              ),
            ),
            child: statusSelector(),
          ),
        ],
      ),
    );
  }

  // FILTER BAR
  Widget _buildFilterBar() {
    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _statuses.length,
        separatorBuilder: (_, __) => const SizedBox(width: 9),
        itemBuilder: (context, index) {
          final status = _statuses[index];
          final selected = _filter == status;

          return ChoiceChip(
            label: Text(status),
            selected: selected,
            showCheckmark: false,
            selectedColor: _gold,
            backgroundColor: _white,
            side: BorderSide(
              color: selected ? _gold : _border,
            ),
            labelStyle: const TextStyle(
              color: _black,
              fontWeight: FontWeight.w800,
              fontSize: 11,
            ),
            onSelected: (_) {
              setState(() {
                _filter = status;
                _selectedOrderIds.clear();
              });
            },
          );
        },
      ),
    );
  }

  // SELECT ALL + BULK ACTION
  Widget _buildBulkAction(
      List<QueryDocumentSnapshot<Map<String, dynamic>>> currentDocs,
      ) {
    final selectedDocs = currentDocs
        .where((doc) => _selectedOrderIds.contains(doc.id))
        .toList();

    final allSelected = currentDocs.isNotEmpty &&
        currentDocs.every(
              (doc) => _selectedOrderIds.contains(doc.id),
        );

    final action = _bulkButtonLabel;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
      child: Row(
        children: [
          Checkbox(
            value: allSelected,
            activeColor: _gold,
            checkColor: _black,
            side: const BorderSide(color: _gold),
            onChanged: currentDocs.isEmpty || _bulkUpdating
                ? null
                : (value) {
              setState(() {
                if (value == true) {
                  _selectedOrderIds.addAll(
                    currentDocs.map((doc) => doc.id),
                  );
                } else {
                  _selectedOrderIds.removeAll(
                    currentDocs.map((doc) => doc.id),
                  );
                }
              });
            },
          ),
          Expanded(
            child: Text(
              'Select All $_filter',
              style: const TextStyle(
                color: _black,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ),
          Text(
            '${selectedDocs.length} Selected',
            style: const TextStyle(
              color: _gold,
              fontWeight: FontWeight.w900,
              fontSize: 11,
            ),
          ),
          const SizedBox(width: 10),
          SizedBox(
            height: 36,
            child: ElevatedButton(
              onPressed: selectedDocs.isEmpty || _bulkUpdating
                  ? null
                  : () => _bulkUpdateSelectedOrders(selectedDocs),
              style: ElevatedButton.styleFrom(
                backgroundColor: _gold,
                disabledBackgroundColor: _border,
                foregroundColor: _black,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 13),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: _bulkUpdating
                  ? const SizedBox(
                height: 16,
                width: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: _black,
                ),
              )
                  : Text(
                '$action (${selectedDocs.length})',
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 11,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // MAIN BUILD
  @override
  Widget build(BuildContext context) {
    if (_checkingAdmin) {
      return const Scaffold(
        backgroundColor: _cream,
        body: Center(
          child: CircularProgressIndicator(color: _gold),
        ),
      );
    }

    if (!_isAdmin) {
      return Scaffold(
        backgroundColor: _cream,
        appBar: AppBar(
          backgroundColor: _cream,
          foregroundColor: _black,
          elevation: 0,
          title: const Text('Admin Orders'),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              _accessError ?? 'Access denied.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: _black),
            ),
          ),
        ),
      );
    }

    final query = _firestore
        .collection('orders')
        .orderBy('createdAt', descending: true);

    final ScrollController _ordersScrollController = ScrollController();

    return Scaffold(
      backgroundColor: _cream,
      appBar: AppBar(
        backgroundColor: _cream,
        foregroundColor: _black,
        elevation: 0,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'BASIKA',
              style: TextStyle(
                color: _gold,
                fontWeight: FontWeight.w900,
                letterSpacing: 2,
                fontSize: 17,
              ),
            ),
            Text(
              'ORDER MANAGEMENT',
              style: TextStyle(
                color: _muted,
                fontSize: 9,
                letterSpacing: 2,
              ),
            ),
          ],
        ),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: query.snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            debugPrint('ADMIN ORDERS ERROR: ${snapshot.error}');

            return const Center(
              child: Text(
                'Unable to load orders. Please check Firestore.',
                style: TextStyle(color: _black),
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(color: _gold),
            );
          }

          final allDocs = snapshot.data?.docs ?? [];

          final pendingDocs = allDocs.where((doc) {
            return (doc.data()['orderStatus'] ?? 'Pending') == 'Pending';
          }).toList();

          final pendingCount = pendingDocs.length;

          final filteredDocs = _filter == 'All'
              ? allDocs
              : allDocs.where((doc) {
            return (doc.data()['orderStatus'] ?? 'Pending') ==
                _filter;
          }).toList();

          final showBulkAction = _targetStatus != null;

          return Column(
            children: [
              // SUMMARY CARDS
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
                child: Row(
                  children: [
                    Expanded(
                      child: _summaryCard(
                        'TOTAL ORDERS',
                        allDocs.length.toString(),
                        Icons.shopping_bag_outlined,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _summaryCard(
                        'PENDING',
                        pendingCount.toString(),
                        Icons.pending_actions_rounded,
                      ),
                    ),
                  ],
                ),
              ),

              // FILTER
              _buildFilterBar(),

              // BULK ACTION
              if (showBulkAction) _buildBulkAction(filteredDocs),

              // ORDER LIST WITH VISIBLE RIGHT SCROLLBAR
              Expanded(
                child: filteredDocs.isEmpty
                    ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.inbox_outlined,
                        color: _gold,
                        size: 48,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _filter == 'All'
                            ? 'No orders found'
                            : 'No $_filter orders found',
                        style: const TextStyle(
                          color: _black,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                )
                    : Scrollbar(
                  controller: _ordersScrollController,
                  thumbVisibility: true,
                  trackVisibility: true,
                  thickness: 7,
                  radius: const Radius.circular(10),
                  child: ListView.builder(
                    controller: _ordersScrollController,
                    padding: const EdgeInsets.fromLTRB(
                      16,
                      4,
                      16,
                      24,
                    ),
                    itemCount: filteredDocs.length,
                    itemBuilder: (context, index) {
                      return _buildOrderCard(filteredDocs[index]);
                    },
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // SUMMARY CARD
  Widget _summaryCard(
      String title,
      String value,
      IconData icon,
      ) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: _border),
        boxShadow: [
          BoxShadow(
            color: _black.withOpacity(0.16),
            blurRadius: 30,
            spreadRadius: 2,
            offset: const Offset(0, 12),
          ),
          BoxShadow(
            color: _gold.withOpacity(0.16),
            blurRadius: 18,
            spreadRadius: 1,
            offset: const Offset(0, 5),
          ),
          BoxShadow(
            color: _black.withOpacity(0.07),
            blurRadius: 6,
            spreadRadius: 0,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(icon, color: _gold, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: _muted,
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  value,
                  style: const TextStyle(
                    color: _black,
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
