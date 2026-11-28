
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class WishlistService {
  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  final FirebaseAuth _auth = FirebaseAuth.instance;

  CollectionReference<Map<String, dynamic>> get wishlistRef {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Please login first.');
    }

    return _firestore
        .collection('users')
        .doc(user.uid)
        .collection('wishlist');
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> getWishlist() {
    return wishlistRef.snapshots();
  }

  Future<void> toggleWishlist(
      String productId,
      bool isFavorite,
      ) async {
    final reference = wishlistRef.doc(productId);

    if (isFavorite) {
      await reference.delete();
    } else {
      await reference.set({
        'productId': productId,
        'addedAt': FieldValue.serverTimestamp(),
      });
    }
  }
}
