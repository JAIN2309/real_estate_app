import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:firebase_database/firebase_database.dart';
import '../models/user_model.dart';
import '../core/services/firebase_service.dart';
import '../core/utils/logger.dart';
import '../core/utils/error_handler.dart';
import '../core/services/connection_service.dart';

class AuthController extends GetxController {
  final FirebaseAuth _auth = FirebaseService.auth;
  final FirebaseDatabase _database = FirebaseService.database;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  final Rx<User?> _firebaseUser = Rx<User?>(null);
  final Rx<UserModel?> _userModel = Rx<UserModel?>(null);
  final RxBool _isLoading = false.obs;

  User? get firebaseUser => _firebaseUser.value;
  UserModel? get userModel => _userModel.value;
  bool get isLoading => _isLoading.value;
  bool get isAuthenticated => firebaseUser != null;

  // ---------------------- UID SANITIZATION ----------------------
  String sanitizeUid(String uid) => uid.replaceAll(RegExp(r'[.#$\[\]/]'), '_');

  DatabaseReference userRef(String uid) {
    final safeUid = sanitizeUid(uid);
    AppLogger.debug('userRef created for UID: $safeUid');
    return _database.ref('users/$safeUid');
  }

  // ---------------------- INITIAL SCREEN ----------------------
  Future<void> _setInitialScreen() async {
  AppLogger.debug('_setInitialScreen started');

  try {
    // 1️⃣ Check if user is already signed in
    final user = FirebaseAuth.instance.currentUser;
    AppLogger.debug('Firebase Auth user: ${user?.uid}');

    if (user == null) {
      AppLogger.debug('No authenticated user, navigating to /login');
      Get.offAllNamed('/login');
      return;
    }

    // 2️⃣ Try loading user data from Realtime Database with retries
    final success = await _loadUserDataWithRetry(user.uid);
    if (!success) {
      AppLogger.warning(
          '_loadUserDataWithRetry failed, forcing navigation to /home');
    }

    // 3️⃣ Navigate to home screen (force even if DB failed)
    AppLogger.debug('Navigating to /home');
    Get.offAllNamed('/home');
  } catch (e, stack) {
    AppLogger.error('_setInitialScreen error', error: e, stackTrace: stack);
    AppLogger.debug('Forcing navigation to /home due to error');
    Get.offAllNamed('/home');
  }

  AppLogger.debug('_setInitialScreen finished');
}

Future<bool> _loadUserDataWithRetry(String uid) async {
  const int maxAttempts = 3;
  int attempt = 0;
  final safeUid = sanitizePath(uid); // sanitize UID for DB paths

  while (attempt < maxAttempts) {
    attempt++;
    AppLogger.debug('Attempt $attempt to load user data for UID: $safeUid');

    try {
      final userRef = FirebaseDatabase.instance.ref('users/$safeUid');
      AppLogger.debug('Querying path: users/$safeUid');
      final snapshot = await userRef.get();

      if (snapshot.exists) {
        AppLogger.debug('User data loaded: ${snapshot.value}');
        // TODO: Map snapshot.value to your local model if needed
        return true;
      } else {
        AppLogger.warning('No user data found for UID: $safeUid');
        return false;
      }
    } catch (e, stack) {
      AppLogger.error('Error reading user data (attempt $attempt)', error: e, stackTrace: stack);

      // Exponential backoff before retry
      await Future.delayed(Duration(seconds: attempt * 2));
    }
  }

  AppLogger.warning('Failed to load user data after $maxAttempts attempts');
  return false;
}

String sanitizePath(String pathSegment) {
  final sanitized = pathSegment.replaceAll(RegExp(r'[.#$\[\]/]'), '_');
  AppLogger.debug('Sanitized path: $sanitized');
  return sanitized;
}

  // ---------------------- LOAD OR CREATE USER DATA ----------------------
  Future<void> _loadOrCreateUserData(String safeUid) async {
    AppLogger.debug('_loadOrCreateUserData started for UID: $safeUid');

    final ref = userRef(safeUid);
    try {
      final snapshot = await ref.get();
      AppLogger.debug('Snapshot retrieved: exists=${snapshot.exists}');

      if (snapshot.exists && snapshot.value != null) {
        final Map<String, dynamic> userData =
            Map<String, dynamic>.from(snapshot.value as Map<dynamic, dynamic>);
        if (userData['professionalInfo'] == null || userData['professionalInfo'] is! Map) {
          userData['professionalInfo'] = <String, dynamic>{};
        }

        _userModel.value = UserModel.fromMap(userData);
        AppLogger.auth('User data loaded: ${_userModel.value?.name}');
      } else {
        AppLogger.debug('User does not exist, creating record');
        await _createUserRecord(safeUid);
      }
    } catch (e, st) {
      AppLogger.authError('_loadOrCreateUserData failed', error: e, stackTrace: st);
      throw Exception('Failed to load or create user data: ${e.toString()}');
    }

    AppLogger.debug('_loadOrCreateUserData finished');
  }

  // ---------------------- CREATE USER RECORD ----------------------
  Future<void> _createUserRecord(String safeUid) async {
    AppLogger.debug('_createUserRecord started for UID: $safeUid');
    final firebaseUser = _auth.currentUser;
    if (firebaseUser == null) throw Exception('No authenticated Firebase user');

    final ref = userRef(safeUid);

    final newUser = UserModel(
      id: safeUid,
      email: firebaseUser.email ?? '',
      name: firebaseUser.displayName ?? 'User',
      phone: firebaseUser.phoneNumber,
      profileImage: firebaseUser.photoURL,
      userType: 'regular',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      isVerified: firebaseUser.emailVerified,
      professionalInfo: <String, dynamic>{},
    );

    try {
      await ref.set(newUser.toMap());
      _userModel.value = newUser;
      AppLogger.auth('User record created successfully: ${newUser.name}');
    } catch (e, st) {
      AppLogger.authError('_createUserRecord failed', error: e, stackTrace: st);
      ErrorHandler.showErrorSnackbar('Error', ErrorHandler.getGenericErrorMessage(e));
      throw Exception('Failed to create user record: ${e.toString()}');
    }

    AppLogger.debug('_createUserRecord finished');
  }

  // ---------------------- GOOGLE SIGN-IN ----------------------
  Future<void> signInWithGoogle() async {
    _isLoading.value = true;
    AppLogger.debug('signInWithGoogle started');

    try {
      await _googleSignIn.signOut();
      AppLogger.debug('Previous Google session cleared');

      final googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        AppLogger.auth('Google sign-in canceled by user');
        return;
      }

      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential = await _auth.signInWithCredential(credential);
      final firebaseUser = userCredential.user;
      if (firebaseUser == null) throw Exception('Firebase sign-in failed');

      AppLogger.debug('Google sign-in succeeded for UID: ${firebaseUser.uid}');
      await _loadOrCreateUserData(sanitizeUid(firebaseUser.uid));
      ErrorHandler.showSuccessSnackbar('Success', 'Signed in with Google successfully!');
      await _setInitialScreen();
    } catch (e, st) {
      AppLogger.authError('Google sign-in failed', error: e, stackTrace: st);
      ErrorHandler.showErrorSnackbar('Google Sign-In Failed', ErrorHandler.getGenericErrorMessage(e));
    } finally {
      _isLoading.value = false;
      AppLogger.debug('signInWithGoogle finished');
    }
  }

  // ---------------------- EMAIL SIGN-IN ----------------------
  Future<void> signInWithEmail(String email, String password) async {
    _isLoading.value = true;
    AppLogger.debug('signInWithEmail started for: $email');

    try {
      if (!ConnectionService.instance.canPerformFirebaseOperations()) {
        throw Exception('Firebase connection not available');
      }

      final userCredential = await _auth.signInWithEmailAndPassword(email: email.trim(), password: password);
      ErrorHandler.showSuccessSnackbar('Success', 'Signed in successfully!');
      await _setInitialScreen();
    } catch (e) {
      AppLogger.authError('Email sign-in failed', error: e);
      ErrorHandler.showErrorSnackbar('Sign-In Failed', ErrorHandler.getGenericErrorMessage(e));
    } finally {
      _isLoading.value = false;
      AppLogger.debug('signInWithEmail finished for: $email');
    }
  }

  // ---------------------- EMAIL SIGN-UP ----------------------
  Future<void> signUpWithEmail(String email, String password, String name) async {
    _isLoading.value = true;
    AppLogger.debug('signUpWithEmail started for: $email');

    try {
      if (!ConnectionService.instance.canPerformFirebaseOperations()) {
        throw Exception('Firebase connection not available');
      }

      final credential = await _auth.createUserWithEmailAndPassword(email: email.trim(), password: password);
      if (credential.user != null) {
        await _createUserRecord(sanitizeUid(credential.user!.uid));
        ErrorHandler.showSuccessSnackbar('Success', 'Account created successfully!');
        await _setInitialScreen();
      }
    } catch (e) {
      AppLogger.authError('Email sign-up failed', error: e);
      ErrorHandler.showErrorSnackbar('Sign-Up Failed', ErrorHandler.getGenericErrorMessage(e));
    } finally {
      _isLoading.value = false;
      AppLogger.debug('signUpWithEmail finished for: $email');
    }
  }

  // ---------------------- UPDATE PROFILE ----------------------
  Future<void> updateProfile({String? name, String? phone, String? profileImage}) async {
    if (_userModel.value == null) return;

    _isLoading.value = true;
    AppLogger.debug('updateProfile started for UID: ${_userModel.value!.id}');

    try {
      if (!ConnectionService.instance.canPerformFirebaseOperations()) {
        await ConnectionService.instance.retryConnection();
        if (!ConnectionService.instance.canPerformFirebaseOperations()) {
          throw Exception('Database connection not available after retry');
        }
      }

      final updatedUser = _userModel.value!.copyWith(
        name: name,
        phone: phone,
        profileImage: profileImage,
        updatedAt: DateTime.now(),
      );

      await userRef(_userModel.value!.id).update(updatedUser.toMap());
      _userModel.value = updatedUser;
      AppLogger.debug('Profile updated successfully for UID: ${_userModel.value!.id}');
      ErrorHandler.showSuccessSnackbar('Success', 'Profile updated successfully!');
    } catch (e, st) {
      AppLogger.authError('updateProfile failed', error: e, stackTrace: st);
      ErrorHandler.showErrorSnackbar('Error', ErrorHandler.getGenericErrorMessage(e));
    } finally {
      _isLoading.value = false;
      AppLogger.debug('updateProfile finished for UID: ${_userModel.value?.id}');
    }
  }

  // ---------------------- UPGRADE TO PROFESSIONAL ----------------------
  Future<void> upgradeToProfessional(Map<String, dynamic> professionalInfo) async {
    if (_userModel.value == null) return;

    _isLoading.value = true;
    AppLogger.debug('upgradeToProfessional started for UID: ${_userModel.value!.id}');

    try {
      final updatedUser = _userModel.value!.copyWith(
        userType: 'professional',
        professionalInfo: professionalInfo,
        updatedAt: DateTime.now(),
      );

      await userRef(_userModel.value!.id).update(updatedUser.toMap());
      _userModel.value = updatedUser;
      AppLogger.debug('User upgraded to professional: ${_userModel.value!.id}');
      ErrorHandler.showSuccessSnackbar('Success', 'Upgraded to professional account!');
    } catch (e, st) {
      AppLogger.authError('upgradeToProfessional failed', error: e, stackTrace: st);
      ErrorHandler.showErrorSnackbar('Upgrade Failed', ErrorHandler.getGenericErrorMessage(e));
    } finally {
      _isLoading.value = false;
      AppLogger.debug('upgradeToProfessional finished for UID: ${_userModel.value?.id}');
    }
  }

  // ---------------------- SIGN OUT ----------------------
  Future<void> signOut() async {
    AppLogger.debug('signOut started');
    try {
      await _googleSignIn.signOut();
      await _auth.signOut();
      _userModel.value = null;
      AppLogger.debug('User signed out successfully');
         Get.offAllNamed('/login');
      ErrorHandler.showSuccessSnackbar('Success', 'Signed out successfully');
    } catch (e, st) {
      AppLogger.authError('signOut failed', error: e, stackTrace: st);
      ErrorHandler.showErrorSnackbar('Error', 'Failed to sign out: ${e.toString()}');
    }
  }
}
