
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class CartService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<void> addToCart(
      String productId,
      Map<String, dynamic> product,
      ) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Please login first.');
    }

    if (productId.trim().isEmpty) {
      throw Exception('Invalid product.');
    }

    await _firestore
        .collection('users')
        .doc(user.uid)
        .collection('cart')
        .doc(productId)
        .set({
      'productId': productId,
      'name': product['name'] ?? '',
      'price': product['price'] ?? 0,
      'imageUrl': product['imageUrl'] ?? '',
      'quantity': FieldValue.increment(1),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}
