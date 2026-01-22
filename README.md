# PandP Mobile Test App

Flutter test app for testing push notifications with the PandP backend.

## Setup Instructions

### 1. Firebase Console Setup
1. Go to [Firebase Console](https://console.firebase.google.com)
2. Create a new project (or use existing)
3. Add Android app with package name: `com.pandp.pandp_mobile_test`
4. Download `google-services.json`
5. Place it in `android/app/google-services.json`

### 2. Backend Configuration
1. In Firebase Console → Project Settings → Service Accounts
2. Generate new private key (JSON)
3. Add to backend `.env`:
   ```
   FIREBASE_CREDENTIALS='{"type":"service_account",...}'
   ```

### 3. Update API URL
Edit `lib/services/api_service.dart`:
```dart
static const String baseUrl = 'http://YOUR_BACKEND_IP:3070';
```
- Android Emulator: `http://10.0.2.2:3070`
- iOS Simulator: `http://localhost:3070`
- Real Device: Your server IP

### 4. Run the App
```bash
cd pandp_mobile_test
flutter pub get
flutter run
```

## Features
- Mock login with email
- FCM push notification receiving
- Notification list with read/unread status
- Mark as read on tap
- Pull-to-refresh

## Testing Flow
1. Login with an email that exists in your database
2. Send a notification from Admin Panel
3. Observe push notification on device
4. Tap to open and mark as read
