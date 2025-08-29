import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/cart_item_model.dart';
import '../models/shoe_model.dart';

class CartProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  List<CartItem> _cartItems = [];
  bool _isLoading = false;

  List<CartItem> get cartItems => _cartItems;
  bool get isLoading => _isLoading;
  int get itemCount => _cartItems.length;
  
  double get totalAmount {
    return _cartItems.fold(0.0, (sum, item) => sum + item.totalPrice);
  }

  Future<void> loadCartItems(String userId) async {
    _isLoading = true;
    notifyListeners();

    try {
      final QuerySnapshot snapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('cart')
          .get();

      _cartItems = snapshot.docs
          .map((doc) => CartItem.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    } catch (e) {
      print('Error loading cart items: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> addToCart(String userId, Shoe shoe, String selectedSize, String selectedColor) async {
    try {
      // Check if item already exists in cart
      final existingItemIndex = _cartItems.indexWhere(
        (item) => 
          item.shoeId == shoe.id && 
          item.selectedSize == selectedSize && 
          item.selectedColor == selectedColor,
      );

      if (existingItemIndex != -1) {
        // Update quantity
        await updateQuantity(userId, _cartItems[existingItemIndex].id, _cartItems[existingItemIndex].quantity + 1);
      } else {
        // Add new item
        final cartItem = CartItem(
          id: '', // Will be set by Firestore
          shoeId: shoe.id,
          name: shoe.name,
          brand: shoe.brand,
          price: shoe.price,
          imageUrl: shoe.imageUrls.isNotEmpty ? shoe.imageUrls.first : '',
          selectedSize: selectedSize,
          selectedColor: selectedColor,
        );

        final docRef = await _firestore
            .collection('users')
            .doc(userId)
            .collection('cart')
            .add(cartItem.toMap());

        _cartItems.add(CartItem.fromMap(cartItem.toMap(), docRef.id));
        notifyListeners();
      }
    } catch (e) {
      print('Error adding to cart: $e');
    }
  }

  Future<void> removeFromCart(String userId, String cartItemId) async {
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('cart')
          .doc(cartItemId)
          .delete();

      _cartItems.removeWhere((item) => item.id == cartItemId);
      notifyListeners();
    } catch (e) {
      print('Error removing from cart: $e');
    }
  }

  Future<void> updateQuantity(String userId, String cartItemId, int newQuantity) async {
    try {
      if (newQuantity <= 0) {
        await removeFromCart(userId, cartItemId);
        return;
      }

      await _firestore
          .collection('users')
          .doc(userId)
          .collection('cart')
          .doc(cartItemId)
          .update({'quantity': newQuantity});

      final itemIndex = _cartItems.indexWhere((item) => item.id == cartItemId);
      if (itemIndex != -1) {
        _cartItems[itemIndex].quantity = newQuantity;
        notifyListeners();
      }
    } catch (e) {
      print('Error updating quantity: $e');
    }
  }

  Future<void> clearCart(String userId) async {
    try {
      final batch = _firestore.batch();
      for (final item in _cartItems) {
        batch.delete(
          _firestore
              .collection('users')
              .doc(userId)
              .collection('cart')
              .doc(item.id),
        );
      }
      await batch.commit();

      _cartItems.clear();
      notifyListeners();
    } catch (e) {
      print('Error clearing cart: $e');
    }
  }
}
