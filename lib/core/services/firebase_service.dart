import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_database/firebase_database.dart';

import '../../firebase_options.dart';

class FirebaseService {
  static FirebaseAuth get auth => FirebaseAuth.instance;
  static FirebaseFirestore get firestore => FirebaseFirestore.instance;
  static FirebaseStorage get storage => FirebaseStorage.instance;
  static FirebaseDatabase get database => FirebaseDatabase.instance;

  static Future<void> initialize() async {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform, // 👈 this is required for web
    );
    await _verifyStorageConfiguration();
  }

  static Future<void> _verifyStorageConfiguration() async {
    try {
      final testRef = storage.ref('test');
      print('Firebase Storage initialized successfully');
      print('Storage bucket: ${storage.bucket}');
    } catch (e) {
      print('Firebase Storage configuration error: $e');
      print('Please ensure Firebase Storage is properly configured in your Firebase project');
    }
  }

  static User? get currentUser => auth.currentUser;
  static bool get isAuthenticated => currentUser != null;
}
