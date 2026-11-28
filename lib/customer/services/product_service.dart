
import 'package:cloud_firestore/cloud_firestore.dart';

class ProductService {
  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get productsRef =>
      _firestore.collection('products');

  Stream<QuerySnapshot<Map<String, dynamic>>> getProducts() {
    return productsRef.snapshots();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> getFeaturedProducts() {
    return productsRef
        .where('isFeatured', isEqualTo: true)
        .snapshots();
  }
}
