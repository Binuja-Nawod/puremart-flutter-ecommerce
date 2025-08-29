import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../provider/cart_provider.dart';
import '../../provider/sign_in_provider.dart';
import '../../utils/colors.dart';
import '../../widgets/cart_item_widget.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: seraBlack,
      appBar: AppBar(
        backgroundColor: seraBlack,
        elevation: 0,
        title: Text(
          'Cart',
          style: TextStyle(
            color: seraWhite,
            fontSize: 20,
            fontWeight: FontWeight.bold,
            fontFamily: 'Roboto',
          ),
        ),
        automaticallyImplyLeading: false,
        actions: [
          Consumer2<CartProvider, SignInProvider>(
            builder: (context, cartProvider, signInProvider, child) {
              if (cartProvider.cartItems.isNotEmpty) {
                return TextButton(
                  onPressed: () {
                    _showClearCartDialog(context, cartProvider, signInProvider);
                  },
                  child: Text(
                    'Clear',
                    style: TextStyle(
                      color: seraOrange,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
      body: Consumer2<CartProvider, SignInProvider>(
        builder: (context, cartProvider, signInProvider, child) {
          if (!signInProvider.isLoggedIn) {
            return _buildLoginRequired();
          }

          if (cartProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (cartProvider.cartItems.isEmpty) {
            return _buildEmptyCart();
          }

          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: cartProvider.cartItems.length,
                  itemBuilder: (context, index) {
                    final cartItem = cartProvider.cartItems[index];
                    return CartItemWidget(
                      cartItem: cartItem,
                      onUpdateQuantity: (newQuantity) {
                        cartProvider.updateQuantity(
                          signInProvider.uid!,
                          cartItem.id,
                          newQuantity,
                        );
                      },
                      onRemove: () {
                        cartProvider.removeFromCart(
                          signInProvider.uid!,
                          cartItem.id,
                        );
                      },
                    );
                  },
                ),
              ),
              _buildCheckoutSection(cartProvider, signInProvider),
            ],
          );
        },
      ),
    );
  }

  Widget _buildLoginRequired() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.login_outlined,
            color: seraGray,
            size: 64,
          ),
          const SizedBox(height: 16),
          Text(
            'Login Required',
            style: TextStyle(
              color: seraWhite,
              fontSize: 18,
              fontWeight: FontWeight.w600,
              fontFamily: 'Roboto',
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Please login to view your cart',
            style: TextStyle(
              color: seraGray,
              fontSize: 14,
              fontFamily: 'Roboto',
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyCart() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.shopping_cart_outlined,
            color: seraGray,
            size: 64,
          ),
          const SizedBox(height: 16),
          Text(
            'Your cart is empty',
            style: TextStyle(
              color: seraWhite,
              fontSize: 18,
              fontWeight: FontWeight.w600,
              fontFamily: 'Roboto',
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Add some shoes to get started',
            style: TextStyle(
              color: seraGray,
              fontSize: 14,
              fontFamily: 'Roboto',
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildCheckoutSection(CartProvider cartProvider, SignInProvider signInProvider) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: seraBlack,
        border: Border(
          top: BorderSide(color: seraGray.withValues(alpha: 0.2)),
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total Items:',
                style: TextStyle(
                  color: seraGray,
                  fontSize: 16,
                  fontFamily: 'Roboto',
                ),
              ),
              Text(
                '${cartProvider.itemCount}',
                style: TextStyle(
                  color: seraWhite,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  fontFamily: 'Roboto',
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total Amount:',
                style: TextStyle(
                  color: seraWhite,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Roboto',
                ),
              ),
              Text(
                '\$${cartProvider.totalAmount.toStringAsFixed(2)}',
                style: TextStyle(
                  color: seraOrange,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Roboto',
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: cartProvider.cartItems.isNotEmpty
                  ? () => _proceedToCheckout(cartProvider, signInProvider)
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: seraOrange,
                foregroundColor: seraBlack,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Proceed to Checkout',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showClearCartDialog(BuildContext context, CartProvider cartProvider, SignInProvider signInProvider) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: seraGray.withValues(alpha: 0.1),
          title: Text(
            'Clear Cart',
            style: TextStyle(color: seraWhite),
          ),
          content: Text(
            'Are you sure you want to remove all items from your cart?',
            style: TextStyle(color: seraGray),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'Cancel',
                style: TextStyle(color: seraGray),
              ),
            ),
            TextButton(
              onPressed: () {
                cartProvider.clearCart(signInProvider.uid!);
                Navigator.of(context).pop();
              },
              child: Text(
                'Clear',
                style: TextStyle(color: seraOrange),
              ),
            ),
          ],
        );
      },
    );
  }

  void _proceedToCheckout(CartProvider cartProvider, SignInProvider signInProvider) {
    // TODO: Implement checkout functionality
    // This would typically navigate to a checkout screen
    print('Proceeding to checkout with ${cartProvider.itemCount} items');
  }
}
