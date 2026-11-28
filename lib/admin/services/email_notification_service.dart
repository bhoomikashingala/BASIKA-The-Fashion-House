
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;

class EmailNotificationService {
  static const String _serviceId = 'service_6y3aqy8';
  static const String _templateId = 'template_xkq52s8';
  static const String _customerStatusTemplateId = 'template_b8kmusb';
  static const String _publicKey = 'NeB2ZKCu8sZNj56Jm';

  static const String _adminEmail = 'bhoomika.madvise@gmail.com';

  /// Sends an email when a new order is received.
  ///
  /// Prevents duplicate emails using adminEmailStatus in Firestore.
  static Future<void> sendNewOrderEmail({
    required String documentId,
    required Map<String, dynamic> order,
  }) async {
    final orderRef = FirebaseFirestore.instance
        .collection('orders')
        .doc(documentId);

    // Claim this order so another listener doesn't send a duplicate.
    final shouldSend = await FirebaseFirestore.instance
        .runTransaction<bool>((transaction) async {
      final snapshot = await transaction.get(orderRef);

      if (!snapshot.exists) return false;

      final data = snapshot.data() ?? {};
      final status = data['adminEmailStatus']?.toString();

      if (status == 'sent' || status == 'sending') {
        return false;
      }

      transaction.update(orderRef, {
        'adminEmailStatus': 'sending',
        'adminEmailAttemptedAt': FieldValue.serverTimestamp(),
      });

      return true;
    });

    if (!shouldSend) return;

    try {
      final customer = _customer(order);
      final pricing = _pricing(order);
      final items = _items(order);


      final productDetails = items.map((rawItem) {
        if (rawItem is! Map) return '';

        final item = Map<String, dynamic>.from(rawItem);

        final name = (
            item['name'] ??
                item['productName'] ??
                item['title'] ??
                'Product'
        ).toString();

        final quantity = item['quantity'] ?? item['qty'] ?? 1;

        final price = _formatPrice(item['price'] ?? 0);

        final lineTotal = _formatPrice(
          item['lineTotal'] ??
              ((item['price'] ?? 0) is num
                  ? (item['price'] ?? 0) * (quantity is num ? quantity : 1)
                  : 0),
        );

        return '$name\n'
            'Quantity: $quantity\n'
            'Price: ₹$price\n'
            'Subtotal: ₹$lineTotal';
      }).where((detail) => detail.isNotEmpty).join('\n\n');

      final totalQuantity = items.fold<int>(0, (total, rawItem) {
        if (rawItem is! Map) return total;

        final item = Map<String, dynamic>.from(rawItem);
        final qty = item['quantity'] ?? item['qty'] ?? 1;

        return total + (qty is num ? qty.toInt() : int.tryParse('$qty') ?? 1);
      });


      final totalAmount = pricing['grandTotal'] ??
          order['totalAmount'] ??
          order['total'] ??
          order['grandTotal'] ??
          0;

      final response = await http.post(
        Uri.parse('https://api.emailjs.com/api/v1.0/email/send'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'service_id': _serviceId,
          'template_id': _templateId,
          'user_id': _publicKey,
          'template_params': {
            'to_email': _adminEmail,
            'order_id': (
                order['orderId'] ??
                    order['id'] ??
                    documentId
            ).toString(),
            'customer_name': (
                customer['name'] ??
                    order['customerName'] ??
                    'Customer'
            ).toString(),
            'customer_phone': (
                customer['phone'] ??
                    order['phone'] ??
                    'N/A'
            ).toString(),
            'customer_email': (
                customer['email'] ??
                    order['email'] ??
                    'N/A'
            ).toString(),
            'customer_address': _address(order),
            'product_name': items.length > 1
                ? 'Multiple Products (${items.length})'
                : (items.isNotEmpty
                ? (items.first['name'] ?? 'Product').toString()
                : 'Product'),

            'product_details': productDetails,
            'product_price': 'See individual product prices below',
            'quantity': totalQuantity.toString(),
            'total_amount': _formatPrice(totalAmount),
            'payment_method': (
                order['paymentMethod'] ??
                    'N/A'
            ).toString(),
          },
        }),
      );

      if (response.statusCode == 200) {
        await orderRef.update({
          'adminEmailStatus': 'sent',
          'adminEmailSentAt': FieldValue.serverTimestamp(),
        });

        print('Order email sent successfully: $documentId');
      } else {
        await orderRef.update({
          'adminEmailStatus': 'failed',
          'adminEmailError': response.body,
        });

        print('EmailJS error: ${response.statusCode}');
        print(response.body);
      }
    } catch (e) {
      print('Order email error: $e');

      try {
        await orderRef.update({
          'adminEmailStatus': 'failed',
          'adminEmailError': e.toString(),
        });
      } catch (updateError) {
        print('Could not update email status: $updateError');
      }
    }
  }


  static Future<void> sendCustomerStatusEmail({
    required String documentId,
    required Map<String, dynamic> order,
    required String status,
  }) async {
    const allowedStatuses = ['Confirmed', 'Shipped', 'Delivered'];

    if (!allowedStatuses.contains(status)) return;

    final customer = _customer(order);

    String customerEmail =
    (customer['email'] ?? order['email'] ?? '').toString().trim();

// If email is missing in order, fetch it using userId.
    if (customerEmail.isEmpty || !customerEmail.contains('@')) {
      final userId = order['userId']?.toString().trim() ?? '';

      if (userId.isNotEmpty) {
        try {
          final userSnapshot = await FirebaseFirestore.instance
              .collection('users')
              .doc(userId)
              .get();

          if (userSnapshot.exists) {
            final userData = userSnapshot.data() ?? {};

            customerEmail = (userData['email'] ??
                userData['emailAddress'] ??
                '')
                .toString()
                .trim();
          }
        } catch (e) {
          print('Customer email fetch error: $e');
        }
      }
    }

    if (customerEmail.isEmpty || !customerEmail.contains('@')) {
      print('Customer status email skipped: customer email not found.');
      return;
    }

    final orderRef =
    FirebaseFirestore.instance.collection('orders').doc(documentId);

    try {
      // Prevent duplicate emails for the same order and status.
      final shouldSend = await FirebaseFirestore.instance
          .runTransaction<bool>((transaction) async {
        final snapshot = await transaction.get(orderRef);

        if (!snapshot.exists) return false;

        final data = snapshot.data() ?? {};
        final emailStatuses =
        Map<String, dynamic>.from(data['customerStatusEmails'] ?? {});

        final currentStatus = emailStatuses[status];

        if (currentStatus == 'sent' || currentStatus == 'sending') {
          return false;
        }

        emailStatuses[status] = 'sending';

        transaction.update(orderRef, {
          'customerStatusEmails': emailStatuses,
        });

        return true;
      });

      if (!shouldSend) {
        print('Customer status email already sent or in progress: $status');
        return;
      }

      final items = _items(order);
      final productName = items.map((item) {
        final name = (item['name'] ??
            item['productName'] ??
            item['title'] ??
            'Product')
            .toString();

        final quantity = item['quantity'] ?? 1;
        return '$name × $quantity';
      }).join(', ');

      final pricing = _pricing(order);
      final totalAmount = _formatPrice(
        pricing['grandTotal'] ?? order['totalAmount'] ?? 0,
      );

      String statusMessage;

      switch (status) {
        case 'Confirmed':
          statusMessage =
          'Your order has been confirmed and is being prepared.';
          break;
        case 'Shipped':
          statusMessage =
          'Your order has been shipped and is on its way.';
          break;
        case 'Delivered':
          statusMessage =
          'Your order has been delivered. We hope you enjoy your purchase!';
          break;
        default:
          statusMessage = 'Your order status has been updated.';
      }

      final response = await http.post(
        Uri.parse('https://api.emailjs.com/api/v1.0/email/send'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'service_id': _serviceId,
          'template_id': _customerStatusTemplateId,
          'user_id': _publicKey,
          'template_params': {
            'to_email': customerEmail,
            'customer_name': customer['name'] ?? 'Customer',
            'order_id': documentId,
            'product_name': productName,
            'total_amount': totalAmount,
            'order_status': status,
            'status_message': statusMessage,
          },
        }),
      );

      if (response.statusCode == 200) {
        await orderRef.update({
          'customerStatusEmails.$status': 'sent',
          'customerStatusEmailSentAt.$status':
          FieldValue.serverTimestamp(),
        });

        print('Customer status email sent: $status');
      } else {
        await orderRef.update({
          'customerStatusEmails.$status': 'failed',
          'customerStatusEmailError.$status': response.body,
        });

        print('Customer email failed: ${response.body}');
      }
    } catch (e) {
      await orderRef.update({
        'customerStatusEmails.$status': 'failed',
        'customerStatusEmailError.$status': e.toString(),
      });

      print('Customer status email error: $e');
    }
  }


  static Map<String, dynamic> _customer(
      Map<String, dynamic> order,
      ) {
    final value = order['customer'];

    return value is Map
        ? Map<String, dynamic>.from(value)
        : <String, dynamic>{};
  }

  static Map<String, dynamic> _pricing(
      Map<String, dynamic> order,
      ) {
    final value = order['pricing'];

    return value is Map
        ? Map<String, dynamic>.from(value)
        : <String, dynamic>{};
  }

  static List<dynamic> _items(Map<String, dynamic> order) {
    final value = order['items'];
    return value is List ? value : [];
  }

  static String _address(Map<String, dynamic> order) {
    final customer = _customer(order);

    final value = customer['address'] ?? order['address'];

    if (value is Map) {
      final address = Map<String, dynamic>.from(value);

      return [
        address['addressLine'],
        address['area'],
        address['city'],
        address['state'],
        address['pincode'],
      ]
          .where((part) =>
      part != null && part.toString().trim().isNotEmpty)
          .join(', ');
    }

    return value?.toString() ?? 'N/A';
  }

  static String _formatPrice(dynamic value) {
    if (value == null) return '0';

    if (value is num) {
      return value.toStringAsFixed(2);
    }

    return value.toString();
  }
}
