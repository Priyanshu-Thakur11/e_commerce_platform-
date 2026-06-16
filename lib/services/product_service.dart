import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import '../models/product_model.dart';

class ProductService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// ✅ Stream all products (REALTIME + SAFE)
  Stream<List<ProductModel>> getProducts() {
    return _firestore
        .collection('products')
        .snapshots()
        .asyncMap((snapshot) async {
          final List<ProductModel> products = [];

          for (var doc in snapshot.docs) {
            try {
              final data = Map<String, dynamic>.from(doc.data());

              String imageUrl =
                  (data['imageUrl'] ?? data['image'] ?? '') as String;

              // 🔥 FIX 1: Handle Firebase Storage paths
              if (imageUrl.isNotEmpty &&
                  !(imageUrl.startsWith('http://') ||
                      imageUrl.startsWith('https://'))) {
                imageUrl = await _convertToDownloadUrl(imageUrl);
              }

              data['imageUrl'] = imageUrl;

              products.add(ProductModel.fromMap(data, doc.id));
            } catch (e) {
              print("❌ Error parsing product ${doc.id}: $e");
            }
          }

          // Sort locally to ensure products without createdAt are not excluded
          products.sort((a, b) {
            if (a.createdAt == null && b.createdAt == null) return 0;
            if (a.createdAt == null) return 1;
            if (b.createdAt == null) return -1;
            return b.createdAt!.compareTo(a.createdAt!);
          });

          print("✅ Total Products Fetched: ${products.length}");
          return products;
        });
  }

  /// One-time fetch (useful as a fallback when stream yields no docs or
  /// to diagnose permissions issues). Returns an empty list on error.
  Future<List<ProductModel>> fetchProductsOnce() async {
    try {
      final snapshot = await _firestore
          .collection('products')
          .get();

      final List<ProductModel> products = [];

      for (var doc in snapshot.docs) {
        try {
          final data = Map<String, dynamic>.from(doc.data());
          String imageUrl = (data['imageUrl'] ?? data['image'] ?? '') as String;

          if (imageUrl.isNotEmpty &&
              !(imageUrl.startsWith('http://') || imageUrl.startsWith('https://'))) {
            imageUrl = await _convertToDownloadUrl(imageUrl);
          }

          data['imageUrl'] = imageUrl;
          products.add(ProductModel.fromMap(data, doc.id));
        } catch (e) {
          print("❌ Error parsing product ${doc.id} in one-time fetch: $e");
        }
      }

      // Sort locally to ensure products without createdAt are not excluded
      products.sort((a, b) {
        if (a.createdAt == null && b.createdAt == null) return 0;
        if (a.createdAt == null) return 1;
        if (b.createdAt == null) return -1;
        return b.createdAt!.compareTo(a.createdAt!);
      });

      print("✅ One-time Total Products Fetched: ${products.length}");
      return products;
    } catch (e) {
      print("❌ One-time products fetch failed: $e");
      return [];
    }
  }

  /// 🔥 Convert Firebase Storage path → public URL
  Future<String> _convertToDownloadUrl(String path) async {
    try {
      final bucket = Firebase.app().options.storageBucket;

      if (path.startsWith('gs://')) {
        // gs://bucket/path/file.jpg
        final without = path.replaceFirst('gs://', '');
        final slashIndex = without.indexOf('/');

        if (slashIndex > 0) {
          final bucketName = without.substring(0, slashIndex);
          final filePath = without.substring(slashIndex + 1);
          final encoded = Uri.encodeComponent(filePath);

          return 'https://firebasestorage.googleapis.com/v0/b/$bucketName/o/$encoded?alt=media';
        }
      }

      if (bucket != null && bucket.isNotEmpty) {
        final encoded = Uri.encodeComponent(path);
        return 'https://firebasestorage.googleapis.com/v0/b/$bucket/o/$encoded?alt=media';
      }

      return '';
    } catch (e) {
      print("❌ Image URL conversion error: $e");
      return '';
    }
  }

  /// ✅ Get products by category
  Stream<List<ProductModel>> getProductsByCategory(String category) {
    return _firestore
        .collection('products')
        .where('category', isEqualTo: category)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => ProductModel.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  /// ✅ Add product (FULL DATA)
  Future<void> addProduct(ProductModel product) async {
    await _firestore.collection('products').add({
      'name': product.name,
      'description': product.description,
      'imageUrl': product.imageUrl,
      'price': product.price,
      'stock': product.stock,
      'category': product.category,
      'vendorId': product.vendorId,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}
