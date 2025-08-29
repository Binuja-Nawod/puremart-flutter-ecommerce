class Shoe {
  final String id;
  final String name;
  final String brand;
  final double price;
  final double? originalPrice;
  final String description;
  final List<String> imageUrls;
  final List<String> availableSizes;
  final List<String> availableColors;
  final String category;
  final bool inStock;
  final double rating;
  final int reviewCount;
  final bool isFeatured;
  final DateTime createdAt;

  Shoe({
    required this.id,
    required this.name,
    required this.brand,
    required this.price,
    this.originalPrice,
    required this.description,
    required this.imageUrls,
    required this.availableSizes,
    required this.availableColors,
    required this.category,
    required this.inStock,
    required this.rating,
    required this.reviewCount,
    this.isFeatured = false,
    required this.createdAt,
  });

  factory Shoe.fromMap(Map<String, dynamic> map, String documentId) {
    return Shoe(
      id: documentId,
      name: map['name'] ?? '',
      brand: map['brand'] ?? '',
      price: (map['price'] ?? 0).toDouble(),
      originalPrice: map['originalPrice']?.toDouble(),
      description: map['description'] ?? '',
      imageUrls: List<String>.from(map['imageUrls'] ?? []),
      availableSizes: List<String>.from(map['availableSizes'] ?? []),
      availableColors: List<String>.from(map['availableColors'] ?? []),
      category: map['category'] ?? '',
      inStock: map['inStock'] ?? false,
      rating: (map['rating'] ?? 0).toDouble(),
      reviewCount: map['reviewCount'] ?? 0,
      isFeatured: map['isFeatured'] ?? false,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] ?? 0),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'brand': brand,
      'price': price,
      'originalPrice': originalPrice,
      'description': description,
      'imageUrls': imageUrls,
      'availableSizes': availableSizes,
      'availableColors': availableColors,
      'category': category,
      'inStock': inStock,
      'rating': rating,
      'reviewCount': reviewCount,
      'isFeatured': isFeatured,
      'createdAt': createdAt.millisecondsSinceEpoch,
    };
  }

  double get discountPercentage {
    if (originalPrice == null || originalPrice! <= price) return 0;
    return ((originalPrice! - price) / originalPrice! * 100);
  }

  bool get isOnSale => discountPercentage > 0;
}
