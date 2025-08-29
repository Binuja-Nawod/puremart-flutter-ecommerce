class CartItem {
  final String id;
  final String shoeId;
  final String name;
  final String brand;
  final double price;
  final String imageUrl;
  final String selectedSize;
  final String selectedColor;
  int quantity;

  CartItem({
    required this.id,
    required this.shoeId,
    required this.name,
    required this.brand,
    required this.price,
    required this.imageUrl,
    required this.selectedSize,
    required this.selectedColor,
    this.quantity = 1,
  });

  factory CartItem.fromMap(Map<String, dynamic> map, String documentId) {
    return CartItem(
      id: documentId,
      shoeId: map['shoeId'] ?? '',
      name: map['name'] ?? '',
      brand: map['brand'] ?? '',
      price: (map['price'] ?? 0).toDouble(),
      imageUrl: map['imageUrl'] ?? '',
      selectedSize: map['selectedSize'] ?? '',
      selectedColor: map['selectedColor'] ?? '',
      quantity: map['quantity'] ?? 1,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'shoeId': shoeId,
      'name': name,
      'brand': brand,
      'price': price,
      'imageUrl': imageUrl,
      'selectedSize': selectedSize,
      'selectedColor': selectedColor,
      'quantity': quantity,
    };
  }

  double get totalPrice => price * quantity;
}
