import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/cart_model.dart'; // Fixed: Changed from cart_item.dart to cart_model.dart

class OrderService {
  static final _firestore = FirebaseFirestore.instance;
  static final _auth = FirebaseAuth.instance;

  /// Places an order and clears the cart
  static Future<String?> placeOrder(
    List<CartItem> cartItems,
    double total,
  ) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return null;

    // Create the order
    final orderRef = _firestore.collection('orders').doc();
    final orderData = {
      'userId': uid,
      'timestamp': Timestamp.now(),
      'status': 'pending',
      'total': total,
      'items': cartItems.map((item) => item.toMap()).toList(),
    };

    await orderRef.set(orderData);

    // Clear the user's cart
    final cartRef = _firestore.collection('carts').doc(uid).collection('items');
    final snapshot = await cartRef.get();
    for (var doc in snapshot.docs) {
      await doc.reference.delete();
    }

    // Return the new order ID
    return orderRef.id;
  }

  /// Fetch all orders of the current user
  static Stream<List<Map<String, dynamic>>> getUserOrders() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return const Stream.empty();

    return _firestore
        .collection('orders')
        .where('userId', isEqualTo: uid)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => doc.data()).toList());
  }
}