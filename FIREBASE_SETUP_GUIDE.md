# Firebase Setup Guide for brokerApp

## Step 1: Create Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click "Create a project" or "Add project"
3. Enter project name: `brokerApp` (or any name you prefer)
4. Enable Google Analytics (optional but recommended)
5. Choose Analytics account or create new one
6. Click "Create project"

## Step 2: Add Android App

1. In your Firebase project, click "Add app" and select Android
2. **Android package name**: `com.brokerapp`
3. **App nickname**: `brokerApp` (optional)
4. **Debug signing certificate SHA-1**: 
   - For development, you can get this by running:
   ```bash
   keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android
   ```
   - Or skip this for now and add it later for release builds
5. Click "Register app"
6. **Download the `google-services.json` file**
7. Place it in `android/app/` directory

## Step 3: Add iOS App (Optional)

1. Click "Add app" and select iOS
2. **iOS bundle ID**: `com.brokerapp`
3. **App nickname**: `brokerApp`
4. Click "Register app"
5. **Download the `GoogleService-Info.plist` file**
6. Place it in `ios/Runner/` directory

## Step 4: Enable Firebase Services

1. **Authentication**:
   - Go to Authentication → Sign-in method
   - Enable "Email/Password" provider
   - Enable "Google" provider (optional)

2. **Firestore Database**:
   - Go to Firestore Database
   - Click "Create database"
   - Choose "Start in test mode" (for development)
   - Select a location (choose closest to your users)

3. **Storage**:
   - Go to Storage
   - Click "Get started"
   - Choose "Start in test mode"
   - Select same location as Firestore

## Step 5: Update Firebase Options

After completing the above steps, update the `lib/firebase_options.dart` file with your actual Firebase configuration.

## Step 6: Test Configuration

Run the app to ensure Firebase is properly connected:
```bash
flutter run
```

## Important Notes

- The `google-services.json` file contains sensitive information - never commit it to public repositories
- For production, you'll need to generate a release signing certificate and update the SHA-1 fingerprint
- Make sure to configure Firebase Security Rules properly before going to production
