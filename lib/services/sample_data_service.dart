import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/shoe_model.dart';

class SampleDataService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static Future<void> addSampleShoes() async {
    final sampleShoes = [
      Shoe(
        id: '',
        name: 'Air Max 270',
        brand: 'Nike',
        price: 150.0,
        originalPrice: 180.0,
        description: 'The Nike Air Max 270 delivers visible cushioning under every step. The design draws inspiration from the 180 and 93, two popular Air Max shoes.',
        imageUrls: [
          'https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=500',
          'https://images.unsplash.com/photo-1549298916-b41d501d3772?w=500',
        ],
        availableSizes: ['7', '8', '9', '10', '11', '12'],
        availableColors: ['Black', 'White', 'Red', 'Blue'],
        category: 'Running',
        inStock: true,
        rating: 4.5,
        reviewCount: 123,
        isFeatured: true,
        createdAt: DateTime.now(),
      ),
      Shoe(
        id: '',
        name: 'Ultra Boost 22',
        brand: 'Adidas',
        price: 180.0,
        originalPrice: 200.0,
        description: 'Experience endless energy return with every step. The Ultraboost 22 features our most responsive BOOST midsole yet.',
        imageUrls: [
          'https://images.unsplash.com/photo-1608231387042-66d1773070a5?w=500',
        ],
        availableSizes: ['7', '8', '9', '10', '11'],
        availableColors: ['White', 'Black', 'Grey'],
        category: 'Running',
        inStock: true,
        rating: 4.7,
        reviewCount: 89,
        isFeatured: true,
        createdAt: DateTime.now(),
      ),
      Shoe(
        id: '',
        name: 'Chuck Taylor All Star',
        brand: 'Converse',
        price: 60.0,
        description: 'The iconic Chuck Taylor All Star sneaker has been setting the standard for casual footwear since 1957.',
        imageUrls: [
          'https://images.unsplash.com/photo-1495555961986-6d4c1ecb7be3?w=500',
        ],
        availableSizes: ['6', '7', '8', '9', '10', '11', '12'],
        availableColors: ['Black', 'White', 'Red', 'Navy'],
        category: 'Casual',
        inStock: true,
        rating: 4.3,
        reviewCount: 256,
        isFeatured: false,
        createdAt: DateTime.now(),
      ),
      Shoe(
        id: '',
        name: 'Classic Leather',
        brand: 'Reebok',
        price: 90.0,
        originalPrice: 110.0,
        description: 'Timeless style meets modern comfort. The Classic Leather is a versatile sneaker that goes with everything.',
        imageUrls: [
          'https://images.unsplash.com/photo-1460353581641-37baddab0fa2?w=500',
        ],
        availableSizes: ['7', '8', '9', '10', '11'],
        availableColors: ['White', 'Black', 'Brown'],
        category: 'Casual',
        inStock: true,
        rating: 4.2,
        reviewCount: 67,
        isFeatured: false,
        createdAt: DateTime.now(),
      ),
      Shoe(
        id: '',
        name: 'Old Skool',
        brand: 'Vans',
        price: 65.0,
        description: 'The original sidestripe shoe. The Vans Old Skool is a classic with durable canvas and suede uppers.',
        imageUrls: [
          'https://images.unsplash.com/photo-1525966222134-fcfa99b8ae77?w=500',
        ],
        availableSizes: ['6', '7', '8', '9', '10', '11'],
        availableColors: ['Black/White', 'Navy', 'Checkered'],
        category: 'Sneakers',
        inStock: true,
        rating: 4.4,
        reviewCount: 145,
        isFeatured: true,
        createdAt: DateTime.now(),
      ),
      Shoe(
        id: '',
        name: 'Jordan 1 Retro High',
        brand: 'Nike',
        price: 170.0,
        originalPrice: 190.0,
        description: 'The Air Jordan 1 Retro High remakes the classic sneaker, giving you that vintage look with premium materials.',
        imageUrls: [
          'https://images.unsplash.com/photo-1551107696-a4b537c892db?w=500',
        ],
        availableSizes: ['7', '8', '9', '10', '11', '12'],
        availableColors: ['Chicago', 'Bred', 'Royal', 'Shadow'],
        category: 'Sneakers',
        inStock: true,
        rating: 4.8,
        reviewCount: 203,
        isFeatured: true,
        createdAt: DateTime.now(),
      ),
    ];

    try {
      for (final shoe in sampleShoes) {
        await _firestore.collection('shoes').add(shoe.toMap());
      }
      print('Sample shoes added successfully!');
    } catch (e) {
      print('Error adding sample shoes: $e');
    }
  }

  static Future<void> clearAllShoes() async {
    try {
      final querySnapshot = await _firestore.collection('shoes').get();
      for (final doc in querySnapshot.docs) {
        await doc.reference.delete();
      }
      print('All shoes cleared successfully!');
    } catch (e) {
      print('Error clearing shoes: $e');
    }
  }
}
