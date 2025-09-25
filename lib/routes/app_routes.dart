import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../screens/splash_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/signup_screen.dart';
import '../screens/main_navigation.dart';
import '../screens/listing/property_detail_screen.dart';
import '../screens/listing/add_property_screen.dart';
import '../screens/chat/chat_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/profile/edit_profile_screen.dart';
import '../screens/listing/properties_screen.dart';

class AppRoutes {
  static const String splash = '/splash';
  static const String auth = '/auth';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String home = '/home';
  static const String properties = '/properties';
  static const String propertyDetail = '/property-detail';
  static const String addProperty = '/add-property';
  static const String chat = '/chat';
  static const String profile = '/profile';
  static const String editProfile = '/edit-profile';
  static const String notifications = '/notifications';

  static List<GetPage> routes = [
    GetPage(
      name: splash,
      page: () => const SplashScreen(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: auth,
      page: () => const LoginScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: login,
      page: () => const LoginScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: signup,
      page: () => const SignUpScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: home,
      page: () => const MainNavigation(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: properties,
      page: () => const PropertiesScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: propertyDetail,
      page: () => const PropertyDetailScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: addProperty,
      page: () => const AddPropertyScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: chat,
      page: () => const ChatScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: profile,
      page: () => const ProfileScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: editProfile,
      page: () => const EditProfileScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: notifications,
      page: () => Scaffold(
        appBar: AppBar(title: const Text('Notifications')),
        body: const Center(
          child: Text('Notifications coming soon!'),
        ),
      ),
      transition: Transition.rightToLeft,
    ),
    // Fallback route for unknown paths
    GetPage(
      name: '/unknown',
      page: () => Scaffold(
        appBar: AppBar(title: const Text('Page Not Found')),
        body: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 64, color: Colors.grey),
              SizedBox(height: 16),
              Text('Page not found', style: TextStyle(fontSize: 18)),
              SizedBox(height: 8),
              Text('The requested page could not be found.'),
            ],
          ),
        ),
      ),
    ),
  ];
  
  // Unknown route handler
  static GetPage unknownRoute = GetPage(
    name: '/notfound',
    page: () => Scaffold(
      appBar: AppBar(title: const Text('Page Not Found')),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text('Page not found', style: TextStyle(fontSize: 18)),
            SizedBox(height: 8),
            Text('The requested page could not be found.'),
          ],
        ),
      ),
    ),
  );
}
