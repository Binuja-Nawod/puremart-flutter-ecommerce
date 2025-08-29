# PureMart - E-commerce Shoes Shop

A modern Flutter e-commerce application for shoes shopping, similar to Daraz and AliExpress, with Firebase integration.

## 📱 Screenshots

*Add screenshots of your app here*

## ✨ Features

### 🛒 E-commerce Functionality
- **Product Catalog**: Browse shoes by categories (Running, Casual, Formal, Sports, Sneakers)
- **Product Details**: Detailed product pages with image gallery, size/color selection
- **Shopping Cart**: Add to cart, quantity management, total calculation
- **Search**: Real-time search with suggestions and filters
- **Featured Products**: Highlight special offers and new arrivals

### 👤 User Management
- **Authentication**: Firebase Auth with Google Sign-In and Apple Sign-In
- **User Profiles**: Manage user information and preferences
- **Secure Cart**: User-specific shopping cart storage

### 🎨 Modern UI/UX
- **Dark Theme**: Modern dark theme with orange accents
- **Responsive Design**: Optimized for different screen sizes
- **Smooth Navigation**: Bottom navigation with page transitions
- **Loading States**: Elegant loading animations and empty states

### 🔧 Technical Features
- **State Management**: Provider pattern for scalable state management
- **Offline Support**: Basic offline functionality
- **Real-time Updates**: Live data synchronization with Firestore
- **Error Handling**: Comprehensive error handling and user feedback

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (>=3.9.0)
- Dart SDK
- Firebase account
- Android Studio / VS Code

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/yourusername/puremart.git
   cd puremart
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Firebase Setup**
   - Create a new Firebase project
   - Enable Authentication (Google, Apple)
   - Create Firestore database
   - Add your `google-services.json` (Android) and `GoogleService-Info.plist` (iOS)
   - Update `lib/firebase_options.dart` with your configuration

4. **Run the app**
   ```bash
   flutter run
   ```

## 📁 Project Structure

```
lib/
├── models/                 # Data models
│   ├── shoe_model.dart
│   ├── cart_item_model.dart
│   └── order_model.dart
├── provider/               # State management
│   ├── sign_in_provider.dart
│   ├── shoes_provider.dart
│   ├── cart_provider.dart
│   └── themes.dart
├── screens/                # UI screens
│   ├── homeScreen/
│   ├── shoes/
│   ├── cart/
│   ├── search/
│   └── userScreens/
├── widgets/                # Reusable widgets
│   ├── shoe_card.dart
│   ├── category_chip.dart
│   └── cart_item_widget.dart
├── services/               # Business logic
│   └── sample_data_service.dart
├── utils/                  # Utilities
│   └── colors.dart
└── main.dart
```

## 🔥 Firebase Collections

### `shoes`
```json
{
  "name": "String",
  "brand": "String",
  "price": "Number",
  "originalPrice": "Number",
  "description": "String",
  "imageUrls": ["String"],
  "availableSizes": ["String"],
  "availableColors": ["String"],
  "category": "String",
  "inStock": "Boolean",
  "rating": "Number",
  "reviewCount": "Number",
  "isFeatured": "Boolean",
  "createdAt": "Timestamp"
}
```

### `users/{uid}/cart`
```json
{
  "shoeId": "String",
  "name": "String",
  "brand": "String",
  "price": "Number",
  "imageUrl": "String",
  "selectedSize": "String",
  "selectedColor": "String",
  "quantity": "Number"
}
```

## 🎯 Usage

### Adding Sample Data
To populate the app with demo shoes for testing:

1. Run the app
2. On the home screen, tap the floating action button (shopping cart icon)
3. Sample shoes will be added to your Firestore database

### Testing Features
1. **Browse Products**: Navigate through categories on the home screen
2. **Search**: Use the search tab to find specific shoes
3. **Product Details**: Tap any shoe to view details, select size/color
4. **Shopping Cart**: Add items to cart and manage quantities
5. **Authentication**: Sign in to access cart features

## 📦 Dependencies

### Core Dependencies
- **flutter**: SDK
- **firebase_core**: Firebase initialization
- **firebase_auth**: Authentication
- **cloud_firestore**: Database
- **provider**: State management
- **google_sign_in**: Google authentication

### UI Dependencies
- **cupertino_icons**: iOS-style icons
- **google_fonts**: Custom fonts
- **lottie**: Animations

### Utility Dependencies
- **shared_preferences**: Local storage
- **connectivity_plus**: Network status
- **url_launcher**: External links
- **package_info_plus**: App information

## 🛠️ Development

### Running Tests
```bash
flutter test
```

### Building for Release
```bash
# Android
flutter build apk --release

# iOS
flutter build ios --release
```

## 🔄 Future Enhancements

- [ ] Payment integration (Stripe/PayPal)
- [ ] Order tracking and history
- [ ] Push notifications
- [ ] Wishlist functionality
- [ ] Product reviews and ratings
- [ ] Admin panel for product management
- [ ] Social sharing
- [ ] Multiple payment methods
- [ ] Delivery tracking
- [ ] Customer support chat

## 🤝 Contributing

1. Fork the project
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 👨‍💻 Author

**Your Name**
- GitHub: [@yourusername](https://github.com/yourusername)
- Email: your.email@example.com

## 🙏 Acknowledgments

- Flutter team for the amazing framework
- Firebase for backend services
- Unsplash for sample images
- Icons by Material Design

---

**Note**: This is a demo application for educational purposes. Replace Firebase configuration and API keys before using in production.
