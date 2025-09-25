# 🚀 Quick Start Guide - Real Estate Flutter App

Get your real estate app up and running in just a few minutes!

## ⚡ Prerequisites

- Flutter SDK installed ([Install Flutter](https://flutter.dev/docs/get-started/install))
- Android Studio or VS Code with Flutter extensions
- Firebase account ([Create Firebase Account](https://firebase.google.com/))

## 🔥 Firebase Setup (5 minutes)

### Step 1: Create Firebase Project
1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click **"Create a project"**
3. Name: `real-estate-app` (or your choice)
4. Enable Google Analytics (recommended)
5. Click **"Create project"**

### Step 2: Configure Android App
1. Click **"Add app"** → Select **Android**
2. **Package name**: `com.realestate.app`
3. **App nickname**: `Real Estate Android`
4. Click **"Register app"**
5. **Download `google-services.json`**
6. **Place file in**: `android/app/google-services.json`

### Step 3: Configure iOS App  
1. Click **"Add app"** → Select **iOS**
2. **Bundle ID**: `com.realestate.app`
3. **App nickname**: `Real Estate iOS`
4. Click **"Register app"**
5. **Download `GoogleService-Info.plist`**
6. **Place file in**: `ios/Runner/GoogleService-Info.plist`
7. **⚠️ IMPORTANT**: Open `ios/Runner.xcworkspace` in Xcode and add the file to the project

### Step 4: Enable Firebase Services
1. **Authentication**:
   - Go to Authentication → Sign-in method
   - Enable **Email/Password**
   - Enable **Google** (add your project support email)

2. **Firestore Database**:
   - Go to Firestore Database
   - Click **"Create database"**
   - Choose **"Start in test mode"**
   - Select location (closest to your users)

3. **Storage** (Optional):
   - Go to Storage
   - Click **"Get started"**
   - Choose **"Start in test mode"**

## 📱 Run the App

### Option 1: Automated Setup (Recommended)
```bash
# Windows
setup_firebase.bat

# macOS/Linux
chmod +x setup_firebase.sh
./setup_firebase.sh
```

### Option 2: Manual Setup
```bash
# Clean and get dependencies
flutter clean
flutter pub get

# Run the app
flutter run
```

## ✅ Verification Checklist

After setup, verify these files exist:
- [ ] `android/app/google-services.json`
- [ ] `ios/Runner/GoogleService-Info.plist` (added to Xcode project)

## 🧪 Test the App

1. **Create Account**: Try email/password signup
2. **Google Sign-In**: Test Google authentication
3. **Add Property**: Create a test property listing
4. **Browse Properties**: View property listings
5. **Wishlist**: Save/unsave properties
6. **Chat**: Send messages between users
7. **Profile**: Update user profile

## 🎯 Default Test Account

For quick testing, you can create:
- **Email**: `test@realestate.com`
- **Password**: `123456`

## 🛠️ Build for Production

### Android APK
```bash
flutter build apk --release
```

### Android App Bundle (Play Store)
```bash
flutter build appbundle --release
```

### iOS (requires Mac + Xcode)
```bash
flutter build ios --release
```

## 🔧 Troubleshooting

### Common Issues:

**"google-services.json not found"**
- Ensure file is in `android/app/` directory
- Check filename is exactly `google-services.json`

**"GoogleService-Info.plist not found"**
- File must be added to Xcode project, not just copied
- Open `ios/Runner.xcworkspace` in Xcode
- Right-click Runner → Add Files → Select the plist file

**"Package name mismatch"**
- Android: Check `android/app/build.gradle` → `applicationId`
- iOS: Check `ios/Runner/Info.plist` → `CFBundleIdentifier`
- Both should be `com.realestate.app`

**Firebase connection failed**
- Verify Firebase project is active
- Check internet connection
- Ensure all Firebase services are enabled

### Debug Commands:
```bash
# Clean build
flutter clean && flutter pub get

# Verbose output
flutter run --verbose

# Check dependencies
flutter doctor
```

## 📞 Need Help?

1. Check [FIREBASE_SETUP.md](FIREBASE_SETUP.md) for detailed instructions
2. Review [Flutter Firebase Documentation](https://firebase.flutter.dev/)
3. Check Firebase Console for error messages
4. Verify all configuration files are properly placed

## 🎉 Success!

Once setup is complete, you'll have a fully functional real estate app with:

- 🔐 User authentication (Email + Google)
- 🏠 Property listings with search and filters
- ❤️ Wishlist functionality
- 💬 Real-time chat system
- 👤 User profiles and professional accounts
- 📱 Beautiful, responsive UI

**Happy coding! 🚀**

---

## 📋 Quick Reference

| File | Location | Purpose |
|------|----------|---------|
| `google-services.json` | `android/app/` | Android Firebase config |
| `GoogleService-Info.plist` | `ios/Runner/` | iOS Firebase config |
| `setup_firebase.bat/.sh` | Root directory | Automated setup script |
| `FIREBASE_SETUP.md` | Root directory | Detailed setup guide |

**Package Name**: `com.realestate.app`  
**Bundle ID**: `com.realestate.app`  
**Min SDK**: Android 21, iOS 11.0
