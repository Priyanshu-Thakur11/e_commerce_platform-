import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import '../models/product_model.dart';

class ProductService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Stream all products from Firestore
  /// Stream products and resolve any Storage paths to download URLs.
  Stream<List<ProductModel>> getProducts() {
    return _firestore.collection('products').snapshots().asyncMap((snapshot) async {
      final futures = snapshot.docs.map((doc) async {
        final data = Map<String, dynamic>.from(doc.data());

        String imageUrl = (data['imageUrl'] ?? '') as String;

        // If imageUrl is already an http(s) URL, keep it.
        if (imageUrl.isNotEmpty && (imageUrl.startsWith('http://') || imageUrl.startsWith('https://'))) {
          // nothing to do
        } else if (imageUrl.isNotEmpty) {
          // Attempt to construct a download URL from a gs:// or relative storage path
          try {
            String? bucket = Firebase.app().options.storageBucket;

            if (imageUrl.startsWith('gs://')) {
              // gs://bucket/path/to/file
              final without = imageUrl.replaceFirst('gs://', '');
              final slash = without.indexOf('/');
              if (slash > 0) {
                final b = without.substring(0, slash);
                final path = without.substring(slash + 1);
                final encoded = Uri.encodeComponent(path);
                data['imageUrl'] = 'https://firebasestorage.googleapis.com/v0/b/$b/o/$encoded?alt=media';
              } else {
                data['imageUrl'] = '';
              }
            } else if (bucket != null && bucket.isNotEmpty) {
              // treat as a relative path in the default bucket
              final encoded = Uri.encodeComponent(imageUrl);
              data['imageUrl'] = 'https://firebasestorage.googleapis.com/v0/b/$bucket/o/$encoded?alt=media';
            } else {
              data['imageUrl'] = '';
            }
          } catch (e) {
            data['imageUrl'] = '';
          }
        }

        return ProductModel.fromMap(data, doc.id);
      }).toList();

      return Future.wait(futures);
    });
  }

  /// Optional: Get products by category
  Stream<List<ProductModel>> getProductsByCategory(String category) {
    return _firestore
        .collection('products')
        .where('category', isEqualTo: category)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => ProductModel.fromMap(doc.data(), doc.id))
              .toList();
        });
  }

  /// Add a new product (for testing)
  Future<void> addProduct(ProductModel product) async {
    await _firestore.collection('products').add({
      'name': product.name,
      'price': product.price,
      'imageUrl': product.imageUrl,
      'category': product.category,
    });
  }
}
