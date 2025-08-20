class CartItem {
  final String id; // product ID
  final String name; // product title
  final double price;
  final String? imageUrl; // optional
  int quantity;

  CartItem({
    required this.id,
    required this.name,
    required this.price,
    this.imageUrl,
    this.quantity = 1,
  });

  // Convert to map for Firestore - Fixed to match Firebase rules
  Map<String, dynamic> toMap() {
    return {
      'productId': id, // Changed from 'id' to 'productId' to match rules
      'name': name,
      'price': price,
      'imageUrl': imageUrl ?? '',
      'quantity': quantity,
    };
  }

  // Create CartItem from Firestore map - Fixed to handle both field names
  factory CartItem.fromMap(Map<String, dynamic> map) {
    return CartItem(
      id: map['productId'] ?? map['id'], // Handle both field names
      name: map['name'],
      price: (map['price'] as num).toDouble(),
      imageUrl: map['imageUrl'] != '' ? map['imageUrl'] : null,
      quantity: map['quantity'] ?? 1,
    );
  }
}
