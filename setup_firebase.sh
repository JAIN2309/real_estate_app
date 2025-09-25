#!/bin/bash

echo "========================================"
echo "Firebase Setup Script for Real Estate App"
echo "========================================"
echo

echo "Step 1: Checking Flutter installation..."
if ! command -v flutter &> /dev/null; then
    echo "ERROR: Flutter is not installed or not in PATH"
    echo "Please install Flutter first: https://flutter.dev/docs/get-started/install"
    exit 1
fi
flutter --version
echo "✓ Flutter is installed"
echo

echo "Step 2: Cleaning project..."
flutter clean
echo "✓ Project cleaned"
echo

echo "Step 3: Getting dependencies..."
if ! flutter pub get; then
    echo "ERROR: Failed to get dependencies"
    exit 1
fi
echo "✓ Dependencies installed"
echo

echo "Step 4: Checking Firebase configuration files..."
echo

echo "Checking Android configuration..."
if [ -f "android/app/google-services.json" ]; then
    echo "✓ google-services.json found"
else
    echo "❌ google-services.json NOT found"
    echo
    echo "REQUIRED: Download google-services.json from Firebase Console"
    echo "1. Go to https://console.firebase.google.com/"
    echo "2. Select your project or create new one"
    echo "3. Add Android app with package name: com.realestate.app"
    echo "4. Download google-services.json"
    echo "5. Place it in: android/app/google-services.json"
    echo
    echo "Template file available at: android/app/google-services.json.template"
    echo
fi

echo "Checking iOS configuration..."
if [ -f "ios/Runner/GoogleService-Info.plist" ]; then
    echo "✓ GoogleService-Info.plist found"
else
    echo "❌ GoogleService-Info.plist NOT found"
    echo
    echo "REQUIRED: Download GoogleService-Info.plist from Firebase Console"
    echo "1. Go to https://console.firebase.google.com/"
    echo "2. Select your project"
    echo "3. Add iOS app with bundle ID: com.realestate.app"
    echo "4. Download GoogleService-Info.plist"
    echo "5. Place it in: ios/Runner/GoogleService-Info.plist"
    echo "6. IMPORTANT: Add to Xcode project (not just copy file)"
    echo
    echo "Template file available at: ios/Runner/GoogleService-Info.plist.template"
    echo
fi

echo "Step 5: Firebase Services Setup Checklist..."
echo
echo "Please ensure the following are configured in Firebase Console:"
echo
echo "Authentication:"
echo "  □ Email/Password provider enabled"
echo "  □ Google Sign-In provider enabled"
echo
echo "Firestore Database:"
echo "  □ Database created in test mode"
echo "  □ Location selected (choose closest to your users)"
echo
echo "Storage (Optional):"
echo "  □ Storage bucket created"
echo "  □ Security rules configured"
echo

if [ -f "android/app/google-services.json" ] && [ -f "ios/Runner/GoogleService-Info.plist" ]; then
    echo "========================================"
    echo "✅ All configuration files found!"
    echo "========================================"
    echo
    echo "You can now run the app:"
    echo "  flutter run"
    echo
    echo "Or build for release:"
    echo "  flutter build apk          (Android)"
    echo "  flutter build ios          (iOS)"
    echo
else
    echo "========================================"
    echo "⚠️  Setup incomplete"
    echo "========================================"
    echo
    echo "Please complete the Firebase configuration:"
    echo "1. Add missing configuration files"
    echo "2. Configure Firebase services"
    echo "3. Run this script again to verify"
    echo
fi

echo "For detailed setup instructions, see: FIREBASE_SETUP.md"
echo
