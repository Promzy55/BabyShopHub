import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/cart_model.dart';

class CartService {
  static final _firestore = FirebaseFirestore.instance;
  static final _auth = FirebaseAuth.instance;

  // Add new item or increase quantity
  static Future<void> addToCart(CartItem item) async {
    final user = _auth.currentUser;
    if (user == null) return;

    final itemRef = _firestore
        .collection('carts')
        .doc(user.uid)
        .collection('items')
        .doc(item.id);

    final doc = await itemRef.get();
    if (doc.exists) {
      await itemRef.update({'quantity': FieldValue.increment(1)});
    } else {
      await itemRef.set(item.toMap());
    }
  }

  // Fixed: Added missing updateCartItem method
  static Future<void> updateCartItem(CartItem item) async {
    final user = _auth.currentUser;
    if (user == null) return;

    final itemRef = _firestore
        .collection('carts')
        .doc(user.uid)
        .collection('items')
        .doc(item.id);

    await itemRef.update({'quantity': item.quantity});
  }

  // Set quantity explicitly
  static Future<void> setQuantity(CartItem item, int quantity) async {
    final user = _auth.currentUser;
    if (user == null) return;

    final itemRef = _firestore
        .collection('carts')
        .doc(user.uid)
        .collection('items')
        .doc(item.id);

    if (quantity <= 0) {
      await itemRef.delete();
    } else {
      await itemRef.update({'quantity': quantity});
    }
  }

  // Remove item from cart
  static Future<void> removeFromCart(String productId) async {
    final user = _auth.currentUser;
    if (user == null) return;

    final itemRef = _firestore
        .collection('carts')
        .doc(user.uid)
        .collection('items')
        .doc(productId);

    await itemRef.delete();
  }

  // Stream of cart items
  static Stream<List<CartItem>> getCartItems() {
    final user = _auth.currentUser;
    if (user == null) return const Stream.empty();

    return _firestore
        .collection('carts')
        .doc(user.uid)
        .collection('items')
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            return CartItem.fromMap(doc.data());
          }).toList();
        });
  }

  // Total price
  static double getTotalPrice([List<CartItem>? items]) {
    if (items == null) return 0;
    double total = 0;
    for (var item in items) {
      total += item.price * item.quantity;
    }
    return total;
  }

  // Clear cart
  static Future<void> clearCart() async {
    final user = _auth.currentUser;
    if (user == null) return;

    final itemsRef = _firestore
        .collection('carts')
        .doc(user.uid)
        .collection('items');
    final snapshot = await itemsRef.get();
    for (var doc in snapshot.docs) {
      await doc.reference.delete();
    }
  }
}
