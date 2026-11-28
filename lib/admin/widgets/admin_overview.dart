
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AdminOverviewScreen extends StatefulWidget {
  const AdminOverviewScreen({super.key});

  @override
  State<AdminOverviewScreen> createState() =>
      _AdminOverviewScreenState();
}

class _AdminOverviewScreenState extends State<AdminOverviewScreen> {
  static const Color gold = Color(0xFFC6A15B);
  static const Color ink = Color(0xFF29271F);
  static const Color muted = Color(0xFF858074);
  static const Color cream = Color(0xFFF6F3EC);
  static const Color borderColor = Color(0xFFE8E1D3);

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String selectedPeriod = 'Today';

  late Stream<QuerySnapshot<Map<String, dynamic>>> _ordersStream;

  @override
  void initState() {
    super.initState();
    _ordersStream = _createOrdersStream();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> _createOrdersStream() {
    final startDate = _getStartDate();

    return _firestore
        .collection('orders')
        .where(
      'createdAt',
      isGreaterThanOrEqualTo: Timestamp.fromDate(startDate),
    )
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  final List<String> periods = [
    'Today',
    'Last 7 Days',
    'Last 1 Month',
    'Last 3 Months',
    'Last 6 Months',
    'Last 1 Year',
  ];

  DateTime _subtractMonths(DateTime date, int months) {
    int year = date.year;
    int month = date.month - months;

    while (month <= 0) {
      month += 12;
      year--;
    }

    final lastDay = DateTime(year, month + 1, 0).day;
    final day = date.day > lastDay ? lastDay : date.day;

    return DateTime(
      year,
      month,
      day,
      date.hour,
      date.minute,
      date.second,
    );
  }

  DateTime _getStartDate() {
    final now = DateTime.now();

    switch (selectedPeriod) {
      case 'Today':
        return DateTime(now.year, now.month, now.day);

      case 'Last 7 Days':
        return DateTime(now.year, now.month, now.day)
            .subtract(const Duration(days: 6));

      case 'Last 1 Month':
        return _subtractMonths(now, 1);

      case 'Last 3 Months':
        return _subtractMonths(now, 3);

      case 'Last 6 Months':
        return _subtractMonths(now, 6);

      case 'Last 1 Year':
        return _subtractMonths(now, 12);

      default:
        return DateTime(now.year, now.month, now.day);
    }
  }

  Widget _statCard({
    required IconData icon,
    required String title,
    required String value,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: gold.withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: gold, size: 22),
          ),
          const SizedBox(height: 15),
          Text(
            title,
            style: const TextStyle(
              color: muted,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              color: ink,
              fontSize: 23,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            subtitle,
            style: const TextStyle(
              color: muted,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: ink,
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: const TextStyle(
            color: muted,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _periodSelector() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 3,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: selectedPeriod,
          isExpanded: true,
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: gold,
          ),
          dropdownColor: Colors.white,
          style: const TextStyle(
            color: ink,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
          items: periods.map((period) {
            return DropdownMenuItem<String>(
              value: period,
              child: Text(period),
            );
          }).toList(),
          onChanged: (value) {
            if (value != null) {
              setState(() {
                selectedPeriod = value;
                _ordersStream = _createOrdersStream();
              });
            }
          },
        ),
      ),
    );
  }

  double _getRevenue(List<QueryDocumentSnapshot> docs) {
    double total = 0;

    for (final doc in docs) {
      final data = doc.data() as Map<String, dynamic>;
      final pricing = data['pricing'];

      if (pricing is Map) {
        total += (pricing['grandTotal'] as num?)?.toDouble() ?? 0;
      }
    }

    return total;
  }

  int _getStatusCount(
      List<QueryDocumentSnapshot> docs,
      String status,
      ) {
    return docs.where((doc) {
      final data = doc.data() as Map<String, dynamic>;
      return (data['orderStatus'] ?? '')
          .toString()
          .toLowerCase() == status.toLowerCase();
    }).length;
  }

  Widget _recentOrders(List<QueryDocumentSnapshot> docs) {
    final recent = docs.take(5).toList();

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle(
            'Recent Orders',
            'Latest orders for $selectedPeriod',
          ),
          const SizedBox(height: 18),

          if (recent.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Text(
                  'No orders found for this period.',
                  style: TextStyle(color: muted, fontSize: 12),
                ),
              ),
            )
          else
            ...recent.map((doc) {
              final data = doc.data() as Map<String, dynamic>;

              final customer = data['customer'] is Map
                  ? Map<String, dynamic>.from(data['customer'])
                  : <String, dynamic>{};

              final pricing = data['pricing'] is Map
                  ? Map<String, dynamic>.from(data['pricing'])
                  : <String, dynamic>{};

              final orderId =
                  data['orderId']?.toString() ?? doc.id;

              final customerName =
                  customer['name']?.toString() ?? 'Customer';

              final amount =
                  (pricing['grandTotal'] as num?)?.toDouble() ?? 0;

              final status =
                  data['orderStatus']?.toString() ?? 'Pending';

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: cream,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: gold.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.shopping_bag_outlined,
                        color: gold,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                        CrossAxisAlignment.start,
                        children: [
                          Text(
                            customerName,
                            style: const TextStyle(
                              color: ink,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Order #$orderId',
                            style: const TextStyle(
                              color: muted,
                              fontSize: 10,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            status,
                            style: const TextStyle(
                              color: gold,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '₹${amount.toStringAsFixed(0)}',
                      style: const TextStyle(
                        color: ink,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _overviewContent(List<QueryDocumentSnapshot> docs) {
    final totalOrders = docs.length;
    final revenue = _getRevenue(docs);
    final pending = _getStatusCount(docs, 'Pending');
    final delivered = _getStatusCount(docs, 'Delivered');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth > 850
                ? 4
                : constraints.maxWidth > 500
                ? 2
                : 1;

            final cards = [
              _statCard(
                icon: Icons.shopping_bag_outlined,
                title: 'Total Orders',
                value: '$totalOrders',
                subtitle: selectedPeriod,
              ),
              _statCard(
                icon: Icons.currency_rupee,
                title: 'Total Revenue',
                value: '₹${revenue.toStringAsFixed(0)}',
                subtitle: 'For selected period',
              ),
              _statCard(
                icon: Icons.pending_actions_outlined,
                title: 'Pending Orders',
                value: '$pending',
                subtitle: 'Awaiting processing',
              ),
              _statCard(
                icon: Icons.check_circle_outline,
                title: 'Delivered Orders',
                value: '$delivered',
                subtitle: 'Successfully delivered',
              ),
            ];

            return GridView.count(
              crossAxisCount: columns,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 14,
              mainAxisSpacing: 14,
              childAspectRatio: columns == 1 ? 2.0 : 1.15,
              children: cards,
            );
          },
        ),

        const SizedBox(height: 25),

        _recentOrders(docs),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {

    return Container(
      color: cream,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'OVERVIEW',
              style: TextStyle(
                color: gold,
                fontSize: 10,
                letterSpacing: 2.5,
                fontWeight: FontWeight.w700,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'Welcome to BASIKA',
              style: TextStyle(
                color: ink,
                fontSize: 26,
                fontWeight: FontWeight.w700,
              ),
            ),

            const SizedBox(height: 6),

            const Text(
              'Here is what is happening with your store.',
              style: TextStyle(
                color: muted,
                fontSize: 13,
              ),
            ),

            const SizedBox(height: 22),

            _sectionTitle(
              'Order Analytics',
              'Select a period to view your store performance',
            ),

            const SizedBox(height: 12),

            _periodSelector(),

            const SizedBox(height: 22),

            StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: _ordersStream,

              builder: (context, snapshot) {
                debugPrint(
                  'OVERVIEW STREAM: '
                      'State=${snapshot.connectionState}, '
                      'HasData=${snapshot.hasData}, '
                      'Count=${snapshot.data?.docs.length}, '
                      'Error=${snapshot.error}',
                );
                if (snapshot.hasError) {
                  return Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: borderColor),
                    ),
                    child: Text(
                      'Firebase Error: ${snapshot.error}',
                      style: const TextStyle(
                        color: Colors.red,
                        fontSize: 12,
                      ),
                    ),
                  );
                }

                if (snapshot.connectionState ==
                    ConnectionState.waiting &&
                    !snapshot.hasData) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(35),
                      child: CircularProgressIndicator(
                        color: gold,
                      ),
                    ),
                  );
                }

                final docs = snapshot.data?.docs ?? [];

                return _overviewContent(docs);
              },
            ),
          ],
        ),
      ),
    );
  }
}
