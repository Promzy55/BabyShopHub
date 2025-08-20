// lib/models/cart.dart
import 'product.dart';

class Cart {
  static List<Product> items = [];

  static double get total => items.fold(0, (sum, item) => sum + item.price);

  static void add(Product product) {
    items.add(product);
  }

  static void remove(Product product) {
    items.remove(product);
  }

  static void clear() {
    items.clear();
  }
}
