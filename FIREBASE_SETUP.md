# Firebase Setup Guide for Real Estate App

This guide will walk you through setting up Firebase for your Flutter real estate app.

## 🔥 Step 1: Create Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click **"Create a project"** or **"Add project"**
3. Enter project name: `real-estate-app` (or your preferred name)
4. Enable Google Analytics (optional but recommended)
5. Click **"Create project"**

## 📱 Step 2: Add Android App

### 2.1 Register Android App
1. In Firebase Console, click **"Add app"** and select **Android**
2. Enter the following details:
   - **Android package name**: `com.realestate.app` (or your preferred package name)
   - **App nickname**: `Real Estate App Android`
   - **Debug signing certificate SHA-1**: (optional for now)
3. Click **"Register app"**

### 2.2 Download google-services.json
1. Download the `google-services.json` file
2. Place it in your Android app module root directory:
   ```
   android/app/google-services.json
   ```

### 2.3 Add Firebase SDK
The dependencies are already added in `pubspec.yaml`, but you need to configure the Android project:

1. **Project-level `build.gradle`** (`android/build.gradle`):
   ```gradle
   buildscript {
       dependencies {
           // Add this line
           classpath 'com.google.gms:google-services:4.3.15'
       }
   }
   ```

2. **App-level `build.gradle`** (`android/app/build.gradle`):
   ```gradle
   // Add at the top of the file
   apply plugin: 'com.google.gms.google-services'
   
   android {
       compileSdkVersion 34
       
       defaultConfig {
           applicationId "com.realstate.app" // Match your package name
           minSdkVersion 21
           targetSdkVersion 34
       }
   }
   ```

## 🍎 Step 3: Add iOS App

### 3.1 Register iOS App
1. In Firebase Console, click **"Add app"** and select **iOS**
2. Enter the following details:
   - **iOS bundle ID**: `com.realstate.app` (should match Android package)
   - **App nickname**: `Real Estate App iOS`
   - **App Store ID**: (leave empty for now)
3. Click **"Register app"**

### 3.2 Download GoogleService-Info.plist
1. Download the `GoogleService-Info.plist` file
2. **Important**: Open Xcode and add the file to your iOS project:
   ```
   ios/Runner/GoogleService-Info.plist
   ```

### 3.3 Add to Xcode Project
1. Open `ios/Runner.xcworkspace` in Xcode
2. Right-click on `Runner` folder in Xcode
3. Select **"Add Files to Runner"**
4. Navigate to and select `GoogleService-Info.plist`
5. **Make sure** "Add to target" is checked for `Runner`
6. Click **"Add"**

## 🔧 Step 4: Configure Firebase Services

### 4.1 Enable Authentication
1. In Firebase Console, go to **Authentication**
2. Click **"Get started"**
3. Go to **"Sign-in method"** tab
4. Enable the following providers:
   - **Email/Password**: Click and toggle "Enable"
   - **Google**: Click, toggle "Enable", and add your project support email

### 4.2 Create Firestore Database
1. Go to **Firestore Database**
2. Click **"Create database"**
3. Choose **"Start in test mode"** (for development)
4. Select a location (choose closest to your users)
5. Click **"Done"**

### 4.3 Set Up Firebase Storage (Optional)
1. Go to **Storage**
2. Click **"Get started"**
3. Choose **"Start in test mode"**
4. Select same location as Firestore
5. Click **"Done"**

## 📁 Step 5: Verify File Placement

Your project structure should look like this:

```
real_estate_app/
├── android/
│   ├── app/
│   │   ├── google-services.json  ← Android config file
│   │   └── build.gradle
│   └── build.gradle
├── ios/
│   └── Runner/
│       ├── GoogleService-Info.plist  ← iOS config file
│       └── Info.plist
└── lib/
    └── main.dart
```

## 🔐 Step 6: Configure Package Names

### Android Package Name
Update `android/app/build.gradle`:
```gradle
defaultConfig {
    applicationId "com.realstate.app"  // Match Firebase registration
    minSdkVersion 21
    targetSdkVersion 34
    versionCode flutterVersionCode.toInteger()
    versionName flutterVersionName
}
```

### iOS Bundle Identifier
Update `ios/Runner/Info.plist`:
```xml
<key>CFBundleIdentifier</key>
<string>com.realstate.app</string>  <!-- Match Firebase registration -->
```

## 🧪 Step 7: Test Firebase Connection

1. **Clean and rebuild**:
   ```bash
   flutter clean
   flutter pub get
   ```

2. **Run the app**:
   ```bash
   flutter run
   ```

3. **Check for Firebase initialization**:
   - The app should start without Firebase errors
   - Check debug console for "Firebase initialized successfully" messages

## 🔍 Step 8: Verify Setup

### Test Authentication
1. Try creating a new account with email/password
2. Try signing in with Google (if configured)
3. Check Firebase Console > Authentication > Users to see registered users

### Test Firestore
1. Add a property in the app
2. Check Firebase Console > Firestore Database to see the data

## 🚨 Troubleshooting

### Common Issues:

1. **"google-services.json not found"**
   - Ensure file is in `android/app/` directory
   - Check file name is exactly `google-services.json`

2. **"GoogleService-Info.plist not found"**
   - Ensure file is added to Xcode project, not just copied to folder
   - Check it's added to Runner target

3. **Package name mismatch**
   - Ensure package names match in Firebase Console and app configuration
   - Android: `android/app/build.gradle` → `applicationId`
   - iOS: `ios/Runner/Info.plist` → `CFBundleIdentifier`

4. **Google Sign-In not working**
   - Ensure Google provider is enabled in Firebase Console
   - Check SHA-1 certificate is added for Android (for release builds)

### Debug Commands:
```bash
# Clean project
flutter clean

# Get dependencies
flutter pub get

# Run with verbose logging
flutter run --verbose

# Check Firebase connection
flutter run --debug
```

## 📋 Checklist

Before running the app, ensure:

- [ ] Firebase project created
- [ ] Android app registered with correct package name
- [ ] `google-services.json` downloaded and placed in `android/app/`
- [ ] Google Services plugin added to Android build files
- [ ] iOS app registered with correct bundle ID
- [ ] `GoogleService-Info.plist` downloaded and added to Xcode project
- [ ] Authentication providers enabled (Email/Password, Google)
- [ ] Firestore database created in test mode
- [ ] Package names match in all configuration files
- [ ] App builds and runs without Firebase errors

## 🎉 Success!

Once all steps are completed, your Firebase integration should be working. You can now:

- Create user accounts
- Sign in with email/password or Google
- Add and view properties
- Use real-time chat features
- Save properties to wishlist

## 📞 Need Help?

If you encounter issues:
1. Check the [Firebase Flutter documentation](https://firebase.flutter.dev/)
2. Verify all file placements and configurations
3. Ensure package names are consistent across all files
4. Check Firebase Console for any error messages

---

**🔥 Firebase Setup Complete! Your real estate app is now connected to Firebase services.**
