# real_estate_app

A new Flutter project.

## Getting Started

# Real Estate Flutter App — Technical Evaluation Submission

This project is built as part of the Flutter Developer Technical Evaluation. It is a cross-platform real estate listing app powered by Flutter and Firebase. The app demonstrates authentication, property listings, wishlist, chat, and professional features with clean architecture and state management.

## 🚀 Features

- **Firebase Authentication** — Email & Google sign-in
- **Property Listings** — Browse properties for Rent, Buy, or Sell
- **Add Property** — Users can create their own listings (with optional image upload)
- **Wishlist** — Save/unsave properties to favorites
- **Chat** — Basic real-time messaging between users
- **Profile & Professional Mode** — Professional account creation + boosted profile simulation
- **Responsive UI** — Works across Android and iOS
- **Animations** — Smooth transitions and modern navigation polish

## 🛠 Tech Stack

- **Flutter** (Stable)
- **Dart** (Null Safety)
- **Firebase Services**
  - Authentication
  - Firestore (Database)
  - Storage (optional for images)
- **State Management**: GetX
- **UI Components**: Custom widgets with Material 3 design

## 📦 Packages Used

```yaml
dependencies:
  firebase_core: ^2.24.2
  firebase_auth: ^4.15.3
  cloud_firestore: ^4.13.6
  firebase_storage: ^11.5.6
  get: ^4.6.6
  flutter_bloc: ^8.1.3
  google_sign_in: ^6.1.6
  cached_network_image: ^3.3.0
  image_picker: ^1.0.4
  intl: ^0.19.0
  flutter_staggered_animations: ^1.1.1
  shimmer: ^3.0.0
  lottie: ^2.7.0
  google_fonts: ^6.1.0
```

## 📂 Folder Structure

```
lib/
├─ main.dart
├─ core/
│  ├─ services/
│  │  └─ firebase_service.dart
│  └─ utils/
│     ├─ constants.dart
│     └─ validators.dart
├─ models/
│  ├─ user_model.dart
│  ├─ property_model.dart
│  └─ chat_model.dart
├─ controllers/
│  ├─ auth_controller.dart
│  ├─ property_controller.dart
│  ├─ wishlist_controller.dart
│  └─ chat_controller.dart
├─ screens/
│  ├─ splash_screen.dart
│  ├─ main_navigation.dart
│  ├─ auth/
│  │  ├─ login_screen.dart
│  │  └─ signup_screen.dart
│  ├─ home/
│  │  └─ home_screen.dart
│  ├─ listing/
│  │  ├─ properties_screen.dart
│  │  ├─ property_detail_screen.dart
│  │  ├─ add_property_screen.dart
│  │  └─ wishlist_screen.dart
│  ├─ chat/
│  │  ├─ chat_list_screen.dart
│  │  └─ chat_screen.dart
│  └─ profile/
│     ├─ profile_screen.dart
│     └─ edit_profile_screen.dart
├─ widgets/
│  ├─ custom_button.dart
│  ├─ custom_text_field.dart
│  ├─ social_login_button.dart
│  ├─ property_card.dart
│  ├─ search_bar_widget.dart
│  ├─ category_filter.dart
│  └─ featured_properties.dart
├─ themes/
│  └─ app_theme.dart
└─ routes/
   └─ app_routes.dart
```

**Architecture pattern**: GetX + Repository (UI → Controller → Firebase).

## 🔑 Firebase Setup

1. Create a Firebase project: [Firebase Console](https://console.firebase.google.com/).
2. Enable Authentication → Email/Password and Google.
3. Create Firestore database in test mode.
4. Add apps:
   - **Android**: Add package name (e.g., `com.yourname.realestateapp`), download `google-services.json` → put in `android/app/`.
   - **iOS**: Add bundle ID, download `GoogleService-Info.plist` → put in `ios/Runner/`.
5. (Optional) Enable Firebase Storage for image uploads.

## ▶️ Run Locally

```bash
# Clone the repo
git clone https://github.com/<your-username>/real_estate_app.git
cd real_estate_app

# Get dependencies
flutter pub get

# Run the app
flutter run
```

👉 **Important**: Place `google-services.json` (Android) and `GoogleService-Info.plist` (iOS) before running.

## 🧪 Test Accounts (Example)

Use these during demo (or create your own in Firebase console):
- **Email**: testuser@example.com
- **Password**: 123456

## 🏗️ Key Features Implementation

### Authentication System
- Email/Password authentication with validation
- Google Sign-In integration
- User profile management
- Professional account upgrade

### Property Management
- CRUD operations for properties
- Image upload and management
- Property filtering and search
- Featured properties display

### Real-time Chat
- One-to-one messaging
- Property-based conversations
- Unread message indicators
- Real-time message updates

### Wishlist System
- Add/remove properties from wishlist
- Persistent wishlist storage
- Quick access from property cards

### Modern UI/UX
- Material 3 design system
- Custom theme with brand colors
- Smooth animations and transitions
- Responsive design for all screen sizes

## 📱 Build Instructions

### Android (Release APK/AAB):
```bash
flutter build appbundle   # For Play Store
flutter build apk         # For direct APK
```

### iOS:
```bash
flutter build ios
```
*Requires Apple Developer account for device distribution.*

## ✅ QA Checklist

- [x] Firebase initialized without errors
- [x] Auth (Email/Google) works
- [x] Property list loads from Firestore
- [x] Add property form creates new listing
- [x] Wishlist toggling works
- [x] Chat sends/receives messages
- [x] Profile updates saved
- [x] UI responsive across devices
- [x] Animations and transitions smooth
- [x] Error handling implemented
- [x] Loading states managed
- [x] Form validation working

## 🎨 Design System

The app uses a custom design system built on Material 3:

- **Primary Color**: Green (#2E7D32)
- **Accent Color**: Orange (#FF6B35)
- **Typography**: Inter font family
- **Components**: Custom buttons, text fields, cards
- **Animations**: Staggered list animations, smooth transitions

## 🔧 State Management

The app uses **GetX** for state management with the following controllers:

- `AuthController`: Handles authentication and user management
- `PropertyController`: Manages property CRUD operations
- `WishlistController`: Handles wishlist functionality
- `ChatController`: Manages real-time messaging

## 📬 Submission

- **Repo link**: https://github.com/[username]/real_estate_app
- Include screenshots and demo video link in README
- Optional: upload signed APK/AAB in GitHub Releases
- Provide test credentials for login

## 🚀 Future Enhancements

- Push notifications for new messages
- Advanced property filters (price range, location radius)
- Property map view with location pins
- Property comparison feature
- Reviews and ratings system
- Payment integration for premium listings

## 💡 Development Notes

- Clean architecture with separation of concerns
- Comprehensive error handling and user feedback
- Optimized images with caching
- Responsive design for various screen sizes
- Professional code organization and documentation

---

**Built with ❤️ using Flutter and Firebase**
