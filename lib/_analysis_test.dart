import 'models/product_model.dart';

void main() {
  final p = ProductModel(
    id: '1',
    name: 'Test',
    description: '',
    imageUrl: '',
    price: 0.0,
    stock: 0,
    category: '',
    vendorId: '',
  );
  print(p.name);
}
