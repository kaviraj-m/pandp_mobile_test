import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';

import 'providers/auth_provider.dart';
import 'providers/notification_provider.dart';
import 'services/push_notification_service.dart';
import 'services/api_service.dart';
import 'screens/login_screen.dart';
import 'screens/notification_list_screen.dart';

final pushNotificationService = PushNotificationService();
final apiService = ApiService();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp();

  // Initialize push notifications
  await pushNotificationService.initialize();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()..initialize()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
        Provider<PushNotificationService>.value(value: pushNotificationService),
        Provider<ApiService>.value(value: apiService),
      ],
      child: MaterialApp(
        title: 'PandP Notifications',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFFE6004D),
          ),
          useMaterial3: true,
        ),
        home: const AppWrapper(),
      ),
    );
  }
}

class AppWrapper extends StatefulWidget {
  const AppWrapper({super.key});

  @override
  State<AppWrapper> createState() => _AppWrapperState();
}

class _AppWrapperState extends State<AppWrapper> {
  @override
  void initState() {
    super.initState();

    // Setup notification tap handler
    pushNotificationService.onNotificationTapped = (notificationId) {
      // Mark as read when notification is tapped
      context.read<NotificationProvider>().markAsRead(notificationId);
    };
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        // Setup API auth token when logged in
        if (authProvider.isLoggedIn && authProvider.authToken != null) {
          context
              .read<NotificationProvider>()
              .setAuthToken(authProvider.authToken!);

          // Register device token with backend
          if (pushNotificationService.fcmToken != null) {
            apiService.setAuthToken(authProvider.authToken!);
            apiService.registerDeviceToken(
              pushNotificationService.fcmToken!,
              Platform.isAndroid ? 'android' : 'ios',
            );
          }
        }

        // Show login or notifications based on auth state
        if (authProvider.isLoggedIn) {
          return const NotificationListScreen();
        } else {
          return const LoginScreen();
        }
      },
    );
  }
}
