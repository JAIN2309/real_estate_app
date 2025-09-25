import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:firebase_core/firebase_core.dart';

import 'core/services/firebase_service.dart';
import 'core/services/connection_service.dart';
import 'core/utils/logger.dart';
import 'controllers/auth_controller.dart';
import 'controllers/realtime_property_controller.dart';
import 'controllers/wishlist_controller.dart';
import 'controllers/chat_controller.dart';
import 'themes/app_theme.dart';
import 'routes/app_routes.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  AppLogger.info('Starting Real Estate App');
  
  try {
    // Initialize Firebase
    AppLogger.info('Initializing Firebase...');
    await FirebaseService.initialize();
    AppLogger.info('Firebase initialized successfully');
    
    // Set system UI overlay style
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
    );
    
    // Initialize GetX controllers
    AppLogger.info('Initializing controllers...');
    _initializeControllers();
    AppLogger.info('Controllers initialized successfully');
    
    runApp(const RealEstateApp());
  } catch (e, stackTrace) {
    AppLogger.error('Failed to initialize app', error: e, stackTrace: stackTrace);
    runApp(ErrorApp(error: e.toString()));
  }
}

void _initializeControllers() {
  // Initialize connection service first
  Get.put(ConnectionService(), permanent: true);
  AppLogger.info('ConnectionService initialized');
  
  // Initialize other controllers
  Get.put(AuthController(), permanent: true);
  AppLogger.info('AuthController initialized');
  
  // Use RealtimePropertyController instead of PropertyController for free tier
  Get.put(RealtimePropertyController(), permanent: true);
  AppLogger.info('RealtimePropertyController initialized');
  
  Get.put(WishlistController(), permanent: true);
  AppLogger.info('WishlistController initialized');
  
  Get.put(ChatController(), permanent: true);
  AppLogger.info('ChatController initialized');
}

class RealEstateApp extends StatelessWidget {
  const RealEstateApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Real Estate App',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      initialRoute: AppRoutes.splash,
      getPages: AppRoutes.routes,
      unknownRoute: AppRoutes.unknownRoute,
      defaultTransition: Transition.cupertino,
      transitionDuration: const Duration(milliseconds: 300),
    );
  }
}

class ErrorApp extends StatelessWidget {
  final String error;
  
  const ErrorApp({super.key, required this.error});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Real Estate App - Error',
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: Colors.red.shade50,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.error_outline,
                  size: 80,
                  color: Colors.red.shade400,
                ),
                const SizedBox(height: 24),
                Text(
                  'App Initialization Failed',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.red.shade700,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Text(
                  'The app encountered an error during startup. Please restart the app or contact support if the problem persists.',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.red.shade600,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.red.shade200),
                  ),
                  child: Text(
                    'Error Details:\n$error',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.red.shade800,
                      fontFamily: 'monospace',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
