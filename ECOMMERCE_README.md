# Puremart - E-commerce Shoes Shop App

This Flutter app has been transformed into a complete e-commerce shoes shopping platform similar to Daraz and AliExpress.

## Features Implemented

### 🏠 Home Screen
- Modern e-commerce design with category browsing
- Featured shoes section
- New arrivals grid
- Search functionality
- Shopping cart with item count badge

### 👟 Product Features
- Shoe listings with images, prices, ratings
- Product detail pages with image gallery
- Size and color selection
- Add to cart functionality
- Discount badges and price comparisons

### 🛒 Shopping Cart
- Cart management (add, remove, update quantities)
- Total calculation
- Clear cart functionality
- Login required for cart access

### 🔍 Search
- Real-time search functionality
- Quick search suggestions
- Category filtering
- No results state

### 🏪 Shop
- Category-wise product filtering
- Grid layout for easy browsing
- Loading states and empty states

### 👤 User Management
- Existing Firebase authentication (login/signup)
- User profile management
- Protected cart and purchase features

## Key Components Created

### Models
- `Shoe` - Product model with all necessary fields
- `CartItem` - Shopping cart item model
- `Order` - Order management model

### Providers (State Management)
- `ShoesProvider` - Manages product data and filtering
- `CartProvider` - Handles shopping cart operations
- Existing `SignInProvider` - User authentication

### Screens
- **HomeScreen** - Main dashboard with featured products
- **ShoesListScreen** - Category-wise product listing
- **ShoeDetailScreen** - Individual product details
- **SearchScreen** - Product search functionality
- **CartScreen** - Shopping cart management

### Widgets
- `ShoeCard` - Reusable product card component
- `CategoryChip` - Category selection chip
- `CartItemWidget` - Shopping cart item display

## Adding Sample Data

To populate the app with demo shoes, you can use the `SampleDataService`:

```dart
// Add this import in your home screen or any screen
import 'package:puremart/services/sample_data_service.dart';

// Add sample data (call this once)
await SampleDataService.addSampleShoes();

// Clear all shoes (if needed)
await SampleDataService.clearAllShoes();
```

## Firebase Setup Required

Make sure these Firestore collections exist:
- `shoes` - Product catalog
- `users/{uid}/cart` - User shopping carts
- `users/{uid}/orders` - User order history

## Next Steps for Full E-commerce

1. **Payment Integration**
   - Stripe/PayPal integration
   - Order processing workflow

2. **Order Management**
   - Order history
   - Order tracking
   - Status updates

3. **Admin Panel**
   - Product management
   - Inventory tracking
   - Order management

4. **Enhanced Features**
   - Wishlist functionality
   - Product reviews and ratings
   - Push notifications
   - Social sharing

5. **Performance**
   - Image caching
   - Pagination for large catalogs
   - Offline support

## How to Run

1. Ensure Firebase is properly configured
2. Run `flutter pub get`
3. Add sample data using `SampleDataService.addSampleShoes()`
4. Run `flutter run`

The app now provides a complete e-commerce shoes shopping experience with modern UI/UX similar to popular shopping apps!
