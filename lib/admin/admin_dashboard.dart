import 'dart:async';
import 'package:audioplayers/audioplayers.dart';
import 'package:basika/admin/services/email_notification_service.dart';
import 'package:basika/admin/widgets/add_product_screen.dart';
import 'package:basika/admin/widgets/admin_categories.dart';
import 'package:basika/admin/widgets/admin_orders.dart';
import 'package:basika/admin/widgets/admin_overview.dart';
import 'package:basika/admin/widgets/admin_products.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'auth/admin_auth_screen.dart';

// BASIKA ADMIN DASHBOARD - LIGHT CREAM / BLACK / GOLD THEME

class AdminDashboardScreen extends StatefulWidget {
  final String adminName;

  const AdminDashboardScreen({
    super.key,
    required this.adminName,
  });

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen>
    with SingleTickerProviderStateMixin {


  late final AnimationController _notificationController;
  late final Animation<Offset> _notificationSlide;

  OverlayEntry? _notificationEntry;
  Timer? _notificationTimer;

  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>?
  _orderSubscription;

  bool _isInitialOrderSnapshot = true;

  final Set<String> _unreadOrderIds = {};

  List<QueryDocumentSnapshot<Map<String, dynamic>>> _recentOrders = [];

  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>?
  _historySubscription;

  final AudioPlayer _notificationPlayer = AudioPlayer();

  @override
  void initState() {
    super.initState();

    _notificationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
      reverseDuration: const Duration(milliseconds: 350),
    );

    _notificationSlide = Tween<Offset>(
      begin: const Offset(0, -1.2),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _notificationController,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      ),
    );

    _listenForNewOrders();
    _listenForNotificationHistory(

    );
  }

  void _showNewOrderNotification({
    required String orderId,
    required String customerName,
    required String amount,
    required String productName,
    required String productPrice,
    required String quantity,
    String? imageUrl,
  }) {
    _notificationTimer?.cancel();

    _notificationEntry?.remove();
    _notificationEntry = null;

    final overlay = Overlay.of(context, rootOverlay: true);

    _notificationEntry = OverlayEntry(
      builder: (overlayContext) {
        return Positioned(
          top: MediaQuery.paddingOf(overlayContext).top + 12,
          left: 16,
          right: 16,
          child: Material(
            color: Colors.transparent,
            child: SlideTransition(
              position: _notificationSlide,
              child: Container(
                constraints: const BoxConstraints(maxWidth: 550),
                padding: const EdgeInsets.all(17),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: gold, width: 1.3),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.16),
                      blurRadius: 22,
                      offset: const Offset(0, 7),
                    ),
                  ],
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 58,
                      width: 58,
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                        color: gold.withValues(alpha: 0.13),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: imageUrl != null && imageUrl.isNotEmpty
                          ? Image.network(
                        imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const Icon(
                          Icons.shopping_bag_outlined,
                          color: gold,
                          size: 26,
                        ),
                      )
                          : const Icon(
                        Icons.shopping_bag_outlined,
                        color: gold,
                        size: 26,
                      ),
                    ),
                    const SizedBox(width: 13),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            'BASIKA - NEW ORDER!',
                            style: TextStyle(
                              color: gold,
                              fontWeight: FontWeight.w800,
                              fontSize: 13,
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Order: $orderId',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: primaryText,
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            'Customer: $customerName',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: muted,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            productName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: primaryText,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            'Price: $productPrice  |  Qty: $quantity',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: muted,
                              fontSize: 11,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Total Amount: $amount',
                            style: const TextStyle(
                              color: gold,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 28,
                        minHeight: 28,
                      ),
                      onPressed: () {
                        _notificationTimer?.cancel();
                        unawaited(_hideTopNotification());
                      },
                      icon: const Icon(
                        Icons.close,
                        color: muted,
                        size: 19,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
    unawaited(
      _notificationPlayer.stop().then((_) {
        return _notificationPlayer.play(
          AssetSource('sounds/ring_bell.mp3'),
        );
      }),
    );

    overlay.insert(_notificationEntry!);

    _notificationController.forward(from: 0);

    _notificationTimer = Timer(
      const Duration(seconds: 7),
          () {
        unawaited(_hideTopNotification());
      },
    );
  }

  Future<void> _hideTopNotification() async {
    if (_notificationEntry == null) return;

    await _notificationController.reverse();

    _notificationEntry?.remove();
    _notificationEntry = null;
  }

  void _listenForNewOrders() {
    _orderSubscription = FirebaseFirestore.instance
        .collection('orders')
        .snapshots()
        .listen(
          (snapshot) {
        // First snapshot contains existing orders. Do not alert for them.
        if (_isInitialOrderSnapshot) {
          _isInitialOrderSnapshot = false;
          return;
        }

        for (final change in snapshot.docChanges) {
          if (change.type != DocumentChangeType.added) continue;
          setState(() {
            _unreadOrderIds.add(change.doc.id);
          });
          if (!mounted) return;

          final order = change.doc.data();
          final orderId = _orderId(order!, change.doc.id);
          unawaited(
            EmailNotificationService.sendNewOrderEmail(
              documentId: change.doc.id,
              order: order,
            ),
          );
          final customerName = _customerName(order);
          final amount = _price(_totalAmount(order));

          // Show the first product in the notification. If the order has
          // multiple products, also indicate how many additional products exist.
          final items = _items(order);
          final Map<String, dynamic> firstItem =
          items.isNotEmpty && items.first is Map
              ? Map<String, dynamic>.from(items.first as Map)
              : <String, dynamic>{};

          final productName = (
              firstItem['name'] ??
                  firstItem['productName'] ??
                  'Product'
          ).toString();
          final imageUrl = firstItem['imageUrl']?.toString();
          final productPrice = _price(firstItem['price'] ?? 0);
          final quantity = (
              firstItem['quantity'] ??
                  firstItem['qty'] ??
                  1
          ).toString();
          final extraItems = items.length > 1
              ? ' +${items.length - 1} more'
              : '';

          _showNewOrderNotification(
            orderId: orderId,
            customerName: customerName,
            amount: amount,
            productName: '$productName$extraItems',
            productPrice: productPrice,
            quantity: quantity,
            imageUrl: imageUrl,
          );
        }
      },
      onError: (error) {
        debugPrint('New order listener error: $error');
      },
    );
  }

  void _listenForNotificationHistory() {
    _historySubscription = FirebaseFirestore.instance
        .collection('orders')
        .orderBy('createdAt', descending: true)
        .limit(10)
        .snapshots()
        .listen(
          (snapshot) {
        if (!mounted) return;

        setState(() {
          _recentOrders = snapshot.docs;
        });
      },
      onError: (error) {
        debugPrint('Notification history error: $error');
      },
    );
  }

  @override
  void dispose() {
    _orderSubscription?.cancel();
    _historySubscription?.cancel();
    _notificationTimer?.cancel();
    _notificationEntry?.remove();
    _notificationEntry = null;

    _notificationPlayer.dispose();
    _notificationController.dispose();

    super.dispose();
  }

  // BASIKA PREMIUM LIGHT THEME
  static const Color gold = Color(0xFFC6A15B);
  static const Color darkBg = Color(0xFFF6F3EC);
  static const Color cardBg = Colors.white;
  static const Color sidebarBg = Color(0xFFFFFFFF);
  static const Color muted = Color(0xFF888888);
  static const Color border = Color(0xFFE9E2D6);
  static const Color primaryText = Color(0xFF171717);

  static const Color sidebarText = Color(0xFF44413A);
  static const Color selectedBg = Color(0xFFFAF5E9);

  String selectedMenu = 'Overview';
  String selectedFilter = 'All';

  final List<String> filters = [
    'All', 'Pending', 'Confirmed', 'Shipped', 'Delivered', 'Cancelled',
  ];

  // FIRESTORE - TODAY'S ORDERS
  Stream<QuerySnapshot<Map<String, dynamic>>> _todayOrders() {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day);
    final end = start.add(const Duration(days: 1));

    return FirebaseFirestore.instance
        .collection('orders')
        .where('createdAt',
        isGreaterThanOrEqualTo: Timestamp.fromDate(start))
        .where('createdAt', isLessThan: Timestamp.fromDate(end))
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  // FIRESTORE DATA HELPERS
  Map<String, dynamic> _customer(Map<String, dynamic> order) {
    if (order['customer'] is Map) {
      return Map<String, dynamic>.from(order['customer']);
    }
    return {};
  }

  Map<String, dynamic> _pricing(Map<String, dynamic> order) {
    if (order['pricing'] is Map) {
      return Map<String, dynamic>.from(order['pricing']);
    }
    return {};
  }

  String _customerName(Map<String, dynamic> order) {
    final customer = _customer(order);
    return (customer['name'] ??
        order['customerName'] ??
        order['name'] ??
        'Customer')
        .toString();
  }

  String _customerPhone(Map<String, dynamic> order) {
    final customer = _customer(order);
    return (customer['phone'] ??
        customer['mobile'] ??
        order['phone'] ??
        order['mobile'] ??
        'N/A')
        .toString();
  }

  String _customerEmail(Map<String, dynamic> order) {
    final customer = _customer(order);
    return (customer['email'] ?? order['email'] ?? 'N/A').toString();
  }

  String _customerAddress(Map<String, dynamic> order) {
    final customer = _customer(order);
    final address = customer['address'] ?? order['address'] ?? 'N/A';

    if (address is Map) {
      return [
        address['addressLine'],
        address['area'],
        address['city'],
        address['state'],
        address['pincode'],
      ].where((e) => e != null && e.toString().isNotEmpty).join(', ');
    }
    return address.toString();
  }

  dynamic _totalAmount(Map<String, dynamic> order) {
    final pricing = _pricing(order);
    return pricing['grandTotal'] ??
        order['totalAmount'] ??
        order['total'] ??
        order['grandTotal'] ??
        0;
  }

  List<dynamic> _items(Map<String, dynamic> order) {
    return order['items'] is List ? order['items'] as List : [];
  }

  String _paymentMethod(Map<String, dynamic> order) {
    return (order['paymentMethod'] ?? 'N/A').toString();
  }

  String _orderId(Map<String, dynamic> order, String documentId) {
    return (order['orderId'] ?? documentId).toString();
  }

  String _price(dynamic value) {
    if (value is num) return '₹${value.toStringAsFixed(0)}';
    return '₹${value ?? 0}';
  }

  String _dateText() {
    final now = DateTime.now();
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return '${now.day} ${months[now.month - 1]} ${now.year}';
  }

  // STATUS COLORS
  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Colors.orange.shade800;
      case 'confirmed':
        return Colors.blue.shade700;
      case 'shipped':
        return Colors.purple.shade700;
      case 'delivered':
        return Colors.green.shade700;
      case 'cancelled':
        return Colors.red.shade700;
      default:
        return muted;
    }
  }

  // UPDATE ORDER STATUS - original Firestore validation preserved.
  Future<void> _updateStatus(String documentId, String newStatus) async {
    try {
      final ref =
      FirebaseFirestore.instance.collection('orders').doc(documentId);

      await FirebaseFirestore.instance.runTransaction((transaction) async {
        final snapshot = await transaction.get(ref);
        if (!snapshot.exists) throw Exception('Order not found');

        final data = snapshot.data() ?? {};
        final currentStatus = (data['orderStatus'] ?? 'Pending').toString();

        if (currentStatus == 'Cancelled' || currentStatus == 'Delivered') {
          throw Exception('This order is already completed.');
        }
        if (newStatus == 'Confirmed' && currentStatus != 'Pending') {
          throw Exception('Only pending orders can be confirmed.');
        }
        if (newStatus == 'Shipped' && currentStatus != 'Confirmed') {
          throw Exception('Please confirm the order before shipping.');
        }
        if (newStatus == 'Delivered' && currentStatus != 'Shipped') {
          throw Exception('Please ship the order before delivery.');
        }
        if (newStatus == 'Cancelled' &&
            currentStatus != 'Pending' &&
            currentStatus != 'Confirmed') {
          throw Exception('This order cannot be cancelled now.');
        }

        transaction.update(ref, {
          'orderStatus': newStatus,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Order $newStatus successfully'),
          backgroundColor: Colors.green.shade700,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: Colors.red.shade700,
        ),
      );
    }
  }

  Future<void> _logout() async {
    await _orderSubscription?.cancel();
    _orderSubscription = null;

    await FirebaseAuth.instance.signOut();

    if (!mounted) return;

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => const AdminAuthScreen(),
      ),
          (route) => false,
    );
  }



  // STAT CARD
  Widget _statCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 25),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(title,
                    style: const TextStyle(color: muted, fontSize: 12)),
                const SizedBox(height: 7),
                Text(
                  value,
                  style: const TextStyle(
                    color: primaryText,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // STATUS FILTER
  Widget _filterButton(String filter) {
    final selected = selectedFilter == filter;

    return InkWell(
      onTap: () => setState(() => selectedFilter = filter),
      borderRadius: BorderRadius.circular(9),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 11),
        decoration: BoxDecoration(
          color: selected ? gold : cardBg,
          borderRadius: BorderRadius.circular(9),
          border: Border.all(color: selected ? gold : border),
        ),
        child: Text(
          filter,
          style: TextStyle(
            color: selected ? Colors.white : primaryText,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
      ),
    );
  }

  // ORDER DETAILS
  void _showOrderDetails(
      Map<String, dynamic> order, String documentId) {
    final items = _items(order);

    showDialog(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: cardBg,
          shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520, maxHeight: 650),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Order Details',
                          style: TextStyle(
                            color: gold,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(dialogContext),
                        icon: const Icon(Icons.close, color: muted),
                      ),
                    ],
                  ),
                  const Divider(color: border),
                  _detailRow('Order ID', _orderId(order, documentId)),
                  _detailRow('Customer', _customerName(order)),
                  _detailRow('Phone', _customerPhone(order)),
                  _detailRow('Email', _customerEmail(order)),
                  _detailRow('Address', _customerAddress(order)),
                  _detailRow('Payment', _paymentMethod(order)),
                  _detailRow(
                    'Payment Status',
                    (order['paymentStatus'] ?? 'N/A').toString(),
                  ),
                  _detailRow(
                    'Order Status',
                    (order['orderStatus'] ?? 'Pending').toString(),
                  ),
                  _detailRow('Total Amount', _price(_totalAmount(order))),
                  const SizedBox(height: 16),
                  const Text(
                    'Products',
                    style: TextStyle(
                      color: gold,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (items.isEmpty)
                    const Text('No products found',
                        style: TextStyle(color: muted)),
                  ...items.map((item) {
                    final product = Map<String, dynamic>.from(item as Map);
                    return Container(
                      margin: const EdgeInsets.only(bottom: 9),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: darkBg,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: border),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              (product['name'] ??
                                  product['productName'] ??
                                  'Product')
                                  .toString(),
                              style: const TextStyle(color: primaryText),
                            ),
                          ),
                          Text(
                            'x${product['quantity'] ?? product['qty'] ?? 1}',
                            style: const TextStyle(color: muted),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            _price(product['price']),
                            style: const TextStyle(
                              color: gold,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: gold,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () => Navigator.pop(dialogContext),
                      child: const Text('CLOSE'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _detailRow(String title, dynamic value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 115,
            child: Text(title, style: const TextStyle(color: muted)),
          ),
          const Text(': ', style: TextStyle(color: muted)),
          Expanded(
            child: Text(
              value?.toString() ?? 'N/A',
              style: const TextStyle(color: primaryText),
            ),
          ),
        ],
      ),
    );
  }

  // ORDER STATUS MENU
  List<PopupMenuEntry<String>> _statusMenuItems(String status) {
    final options = <String>[];

    if (status == 'Pending') {
      options.addAll(['Confirmed', 'Cancelled']);
    } else if (status == 'Confirmed') {
      options.addAll(['Shipped', 'Cancelled']);
    } else if (status == 'Shipped') {
      options.add('Delivered');
    }

    return options.map((option) {
      return PopupMenuItem<String>(
        value: option,
        child: Row(
          children: [
            Icon(
              option == 'Cancelled'
                  ? Icons.cancel_outlined
                  : Icons.check_circle_outline,
              color: _statusColor(option),
              size: 18,
            ),
            const SizedBox(width: 10),
            Text(option, style: const TextStyle(color: primaryText)),
          ],
        ),
      );
    }).toList();
  }

  // ORDER CARD
  Widget _orderCard(Map<String, dynamic> order, String documentId) {
    final status = (order['orderStatus'] ?? 'Pending').toString();
    final orderNumber = _orderId(order, documentId);
    final items = _items(order);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'ORDER ID',
                      style: TextStyle(
                        color: muted,
                        fontSize: 10,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      orderNumber,
                      style: const TextStyle(
                        color: gold,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(
                  color: _statusColor(status).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    color: _statusColor(status),
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
          const Divider(color: border, height: 25),
          Row(
            children: [
              const Icon(Icons.person_outline, color: gold, size: 19),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  _customerName(order),
                  style: const TextStyle(
                    color: primaryText,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          Row(
            children: [
              const Icon(Icons.phone_outlined, color: muted, size: 17),
              const SizedBox(width: 9),
              Text(_customerPhone(order),
                  style: const TextStyle(color: muted)),
            ],
          ),
          const SizedBox(height: 9),
          Row(
            children: [
              const Icon(Icons.shopping_bag_outlined, color: muted, size: 17),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  '${items.length} product(s)',
                  style: const TextStyle(color: muted),
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: darkBg,
              borderRadius: BorderRadius.circular(9),
              border: Border.all(color: border),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'TOTAL AMOUNT',
                        style: TextStyle(color: muted, fontSize: 10),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        _price(_totalAmount(order)),
                        style: const TextStyle(
                          color: gold,
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text('PAYMENT',
                        style: TextStyle(color: muted, fontSize: 10)),
                    const SizedBox(height: 5),
                    Text(
                      _paymentMethod(order),
                      style: const TextStyle(
                        color: primaryText,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _showOrderDetails(order, documentId),
                  icon: const Icon(Icons.visibility_outlined, size: 17),
                  label: const Text('VIEW DETAILS'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: gold,
                    side: const BorderSide(color: gold),
                    padding: const EdgeInsets.symmetric(vertical: 13),
                  ),
                ),
              ),
              if (_statusMenuItems(status).isNotEmpty) ...[
                const SizedBox(width: 10),
                PopupMenuButton<String>(
                  tooltip: 'Change order status',
                  color: cardBg,
                  onSelected: (value) => _updateStatus(documentId, value),
                  itemBuilder: (_) => _statusMenuItems(status),
                  child: Container(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                    decoration: BoxDecoration(
                      color: gold,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.edit_outlined,
                            color: Colors.white, size: 17),
                        SizedBox(width: 6),
                        Text(
                          'UPDATE',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 11,
                          ),
                        ),
                        SizedBox(width: 3),
                        Icon(Icons.keyboard_arrow_down,
                            color: Colors.white, size: 17),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  // DASHBOARD CONTENT
  Widget _dashboardContent() {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: _todayOrders(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
              child: CircularProgressIndicator(color: gold));
        }

        if (snapshot.hasError) {
          return Center(
            child: Text(
              'Error: ${snapshot.error}',
              style: const TextStyle(color: Colors.red),
            ),
          );
        }

        final allOrders = snapshot.data?.docs ?? [];

        int countStatus(String status) {
          return allOrders.where((doc) {
            return (doc.data()['orderStatus'] ?? 'Pending') == status;
          }).length;
        }

        final revenue = allOrders.fold<num>(0, (sum, doc) {
          final amount = _totalAmount(doc.data());
          if (amount is num) return sum + amount;
          return sum + (num.tryParse(amount.toString()) ?? 0);
        });

        final filteredOrders = allOrders.where((doc) {
          if (selectedFilter == 'All') return true;
          return (doc.data()['orderStatus'] ?? 'Pending') == selectedFilter;
        }).toList();

        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Orders Overview',
                      style: TextStyle(
                        color: primaryText,
                        fontSize: 27,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const Icon(Icons.calendar_today_outlined,
                      color: gold, size: 17),
                  const SizedBox(width: 8),
                  Text(_dateText(),
                      style: const TextStyle(color: muted)),
                ],
              ),
              const SizedBox(height: 7),
              const Text(
                'Manage and track your daily orders',
                style: TextStyle(color: muted),
              ),
              const SizedBox(height: 25),
              LayoutBuilder(
                builder: (context, constraints) {
                  final columns = constraints.maxWidth > 950
                      ? 4
                      : constraints.maxWidth > 550
                      ? 2
                      : 1;

                  return GridView.count(
                    crossAxisCount: columns,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 13,
                    crossAxisSpacing: 13,
                    childAspectRatio: columns == 1 ? 3.4 : 1.8,
                    children: [
                      _statCard("Today's Orders", allOrders.length.toString(),
                          Icons.shopping_bag_outlined, gold),
                      _statCard("Today's Revenue", _price(revenue),
                          Icons.currency_rupee, Colors.green.shade700),
                      _statCard('Pending Orders', countStatus('Pending').toString(),
                          Icons.pending_actions, Colors.orange.shade800),
                      _statCard('Delivered Orders',
                          countStatus('Delivered').toString(),
                          Icons.task_alt, Colors.blue.shade700),
                    ],
                  );
                },
              ),
              const SizedBox(height: 30),
              const Text(
                'Recent Orders',
                style: TextStyle(
                  color: primaryText,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 14),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: filters.map((filter) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 9),
                      child: _filterButton(filter),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 20),
              if (filteredOrders.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(35),
                  decoration: BoxDecoration(
                    color: cardBg,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: border),
                  ),
                  child: const Column(
                    children: [
                      Icon(Icons.receipt_long_outlined, color: gold, size: 45),
                      SizedBox(height: 12),
                      Text(
                        'No orders found',
                        style: TextStyle(color: muted, fontSize: 16),
                      ),
                    ],
                  ),
                )
              else
                ...filteredOrders.map((doc) => _orderCard(doc.data(), doc.id)),
            ],
          ),
        );
      },
    );
  }

  // SIDEBAR ITEM
  Widget _sidebarItem(String title, IconData icon, VoidCallback onTap) {
    final isSelected = selectedMenu == title;
    final isLogout = title == 'Logout';

    return InkWell(
      onTap: () {
        if (isLogout) {
          onTap();
        } else {
          setState(() => selectedMenu = title);
          onTap();
        }
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 13, vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
        decoration: BoxDecoration(
          color: isSelected ? selectedBg : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? gold.withOpacity(0.25)
                : Colors.transparent,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 21,
              color: isLogout
                  ? Colors.red.shade400
                  : isSelected
                  ? gold
                  : sidebarText,
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  color: isLogout
                      ? Colors.red.shade400
                      : isSelected
                      ? gold
                      : sidebarText,
                  fontSize: 13,
                  fontWeight:
                  isSelected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
            if (isSelected)
              Container(
                width: 5,
                height: 5,
                decoration: const BoxDecoration(
                  color: gold,
                  shape: BoxShape.circle,
                ),
              ),
          ],
        ),
      ),
    );
  }

  // DESKTOP SIDEBAR
  Widget _sidebar() {
    return Container(
      width: 250,
      decoration: BoxDecoration(
        color: sidebarBg,
        border: Border(
          right: BorderSide(color: border, width: 1),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.025),
            blurRadius: 12,
            offset: const Offset(3, 0),
          ),
        ],
      ),
      child: Column(
        children: [
          const SizedBox(height: 32),

          // BRAND LOGO
          const Text(
            'BASIKA',
            style: TextStyle(
              color: gold,
              fontSize: 29,
              fontWeight: FontWeight.w800,
              letterSpacing: 3,
            ),
          ),

          const SizedBox(height: 5),

          const Text(
            'ADMIN PANEL',
            style: TextStyle(
              color: muted,
              fontSize: 10,
              letterSpacing: 2.5,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 28),

          // ADMIN PROFILE
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: darkBg,
              borderRadius: BorderRadius.circular(13),
              border: Border.all(color: border),
            ),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: gold.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: const Icon(
                    Icons.person_outline_rounded,
                    color: gold,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Welcome back',
                        style: TextStyle(
                          color: muted,
                          fontSize: 10,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        widget.adminName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: primaryText,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 30),

          // MENU HEADING
          const Padding(
            padding: EdgeInsets.only(left: 25, bottom: 10),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'MAIN MENU',
                style: TextStyle(
                  color: muted,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.5,
                ),
              ),
            ),
          ),

          _sidebarItem(
            'Overview',
            Icons.dashboard_outlined,
                () {},
          ),

          _sidebarItem(
            'Products',
            Icons.inventory_2_outlined,
                () {},
          ),

          _sidebarItem(
            'Orders',
            Icons.shopping_bag_outlined,
                () {},
          ),

          _sidebarItem(
            'Add Product',
            Icons.add_box_outlined,
                () {},
          ),

          _sidebarItem(
            'Categories',
            Icons.category_outlined,
                () {},
          ),

          const Spacer(),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Divider(color: border),
          ),

          _sidebarItem(
            'Logout',
            Icons.logout_rounded,
            _logout,
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  // NOTIFICATION HISTORY - TOP NAVBAR BELL
  Widget _notificationBell() {
    return PopupMenuButton<String>(
      tooltip: 'Notification History',
      color: cardBg,
      elevation: 8,
      onOpened: () {
        if (_unreadOrderIds.isNotEmpty) {
          setState(() {
            _unreadOrderIds.clear();
          });
        }
      },
      onSelected: (orderId) {
        final index = _recentOrders.indexWhere(
              (doc) => doc.id == orderId,
        );

        if (index != -1) {
          final doc = _recentOrders[index];
          _showOrderDetails(doc.data(), doc.id);
        }
      },
      itemBuilder: (context) {
        return [
          const PopupMenuItem<String>(
            enabled: false,
            child: SizedBox(
              width: 290,
              child: Text(
                'NOTIFICATION HISTORY',
                style: TextStyle(
                  color: gold,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ),
          ),
          if (_recentOrders.isEmpty)
            const PopupMenuItem<String>(
              enabled: false,
              child: SizedBox(
                width: 290,
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 15),
                  child: Text(
                    'No notifications yet',
                    style: TextStyle(color: muted),
                  ),
                ),
              ),
            )
          else
            ..._recentOrders.map((doc) {
              final order = doc.data();
              final orderId = _orderId(order, doc.id);
              final customer = _customerName(order);
              final amount = _price(_totalAmount(order));
              final items = _items(order);

              final productName = items.isNotEmpty && items.first is Map
                  ? (
                  (items.first as Map)['name'] ??
                      (items.first as Map)['productName'] ??
                      'Product'
              ).toString()
                  : 'Product';

              final isUnread = _unreadOrderIds.contains(doc.id);

              return PopupMenuItem<String>(
                value: doc.id,
                child: SizedBox(
                  width: 290,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          height: 38,
                          width: 38,
                          decoration: BoxDecoration(
                            color: gold.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(9),
                          ),
                          child: const Icon(
                            Icons.shopping_bag_outlined,
                            color: gold,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Order: $orderId',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: primaryText,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                customer,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: muted,
                                  fontSize: 11,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                '$productName • $amount',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: gold,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (isUnread)
                          Container(
                            margin: const EdgeInsets.only(left: 5, top: 5),
                            height: 8,
                            width: 8,
                            decoration: const BoxDecoration(
                              color: gold,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              );
            }),
        ];
      },
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: selectedBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: border),
            ),
            child: const Icon(
              Icons.notifications_none_rounded,
              color: gold,
              size: 23,
            ),
          ),
          if (_unreadOrderIds.isNotEmpty)
            Positioned(
              right: -5,
              top: -5,
              child: Container(
                constraints: const BoxConstraints(
                  minWidth: 17,
                  minHeight: 17,
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 4,
                  vertical: 2,
                ),
                decoration: const BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  _unreadOrderIds.length > 99
                      ? '99+'
                      : _unreadOrderIds.length.toString(),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // DESKTOP TOP NAVBAR
  Widget _desktopTopNavbar() {
    return Container(
      height: 68,
      padding: const EdgeInsets.symmetric(horizontal: 25),
      decoration: BoxDecoration(
        color: cardBg,
        border: Border(
          bottom: BorderSide(color: border),
        ),
      ),
      child: Row(
        children: [
          const Text(
            'BASIKA ADMIN',
            style: TextStyle(
              color: primaryText,
              fontSize: 14,
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
            ),
          ),
          const Spacer(),
          Text(
            widget.adminName,
            style: const TextStyle(
              color: sidebarText,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 16),
          _notificationBell(),
        ],
      ),
    );
  }

  // MOBILE NAVIGATION - same shared menu as desktop.
  Widget _mobileHeader() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: border),
        ),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 10,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'BASIKA',
                      style: TextStyle(
                        color: gold,
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 2,
                      ),
                    ),
                    Text(
                      'ADMIN PANEL',
                      style: TextStyle(
                        color: muted,
                        fontSize: 9,
                        letterSpacing: 1.8,
                      ),
                    ),
                  ],
                ),
              ),
              _notificationBell(),
              const SizedBox(width: 8),
              IconButton(
                onPressed: _logout,
                icon: const Icon(
                  Icons.logout_rounded,
                  color: sidebarText,
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final item in [
                  ('Overview', Icons.dashboard_outlined),
                  ('Products', Icons.inventory_2_outlined),
                  ('Orders', Icons.shopping_bag_outlined),
                  ('Add Product', Icons.add_box_outlined),
                  ('Categories', Icons.category_outlined),
                ])
                  Padding(
                    padding: const EdgeInsets.only(right: 7),
                    child: TextButton.icon(
                      onPressed: () {
                        setState(() => selectedMenu = item.$1);
                      },
                      style: TextButton.styleFrom(
                        backgroundColor: selectedMenu == item.$1
                            ? selectedBg
                            : Colors.transparent,
                        foregroundColor: selectedMenu == item.$1
                            ? gold
                            : sidebarText,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                          side: BorderSide(
                            color: selectedMenu == item.$1
                                ? gold.withOpacity(0.3)
                                : border,
                          ),
                        ),
                      ),
                      icon: Icon(item.$2, size: 16),
                      label: Text(
                        item.$1,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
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

  Widget _currentPage() {
    switch (selectedMenu) {
      case 'Products':
        return AdminProductsScreen(
          onAddProduct: () {
            setState(() => selectedMenu = 'Add Product');
          },
        );

      case 'Add Product':
        return const AdminAddProductScreen(embedded: true);

      case 'Overview':
        return const AdminOverviewScreen();

      case 'Categories':
        return const AdminCategoriesScreen();

      case 'Orders':
        return const AdminOrdersScreen();

      default:
        return const AdminOverviewScreen();
    }
  }

  // BUILD - one persistent navigation shell for every page.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: darkBg,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isMobile = constraints.maxWidth < 800;
          if (isMobile) {
            return Column(
              children: [
                _mobileHeader(),
                Expanded(child: _currentPage()),
              ],
            );
          }
          return Row(
            children: [
              _sidebar(),
              Expanded(
                child: Column(
                  children: [
                    _desktopTopNavbar(),
                    Expanded(child: _currentPage()),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

}