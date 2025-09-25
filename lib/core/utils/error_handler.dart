import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'logger.dart';

class ErrorHandler {
  
  // Firebase Auth Error Messages
  static String getAuthErrorMessage(FirebaseAuthException e) {
    AppLogger.authError('Firebase Auth Error: ${e.code} - ${e.message}', error: e);
    
    switch (e.code) {
      case 'user-not-found':
        return 'No account found with this email address.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'email-already-in-use':
        return 'An account already exists with this email address.';
      case 'weak-password':
        return 'Password is too weak. Please use at least 6 characters.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'user-disabled':
        return 'This account has been disabled. Please contact support.';
      case 'too-many-requests':
        return 'Too many failed attempts. Please try again later.';
      case 'operation-not-allowed':
        return 'This sign-in method is not enabled. Please contact support.';
      case 'account-exists-with-different-credential':
        return 'An account already exists with this email using a different sign-in method.';
      case 'invalid-credential':
        return 'The provided credentials are invalid or expired.';
      case 'credential-already-in-use':
        return 'This credential is already associated with another account.';
      case 'network-request-failed':
        return 'Network error. Please check your internet connection.';
      case 'app-not-authorized':
        return 'App not authorized to use Firebase Authentication.';
      case 'keychain-error':
        return 'Keychain error occurred. Please try again.';
      case 'internal-error':
        return 'An internal error occurred. Please try again.';
      default:
        return 'Authentication failed: ${e.message ?? 'Unknown error'}';
    }
  }
  
  // Firestore Error Messages
  static String getFirestoreErrorMessage(FirebaseException e) {
    AppLogger.firebaseError('Firestore Error: ${e.code} - ${e.message}', error: e);
    
    switch (e.code) {
      case 'permission-denied':
        return 'You don\'t have permission to access this data.';
      case 'unavailable':
        return 'Service is currently unavailable. Please try again later.';
      case 'deadline-exceeded':
        return 'Request timed out. Please check your connection and try again.';
      case 'not-found':
        return 'The requested data was not found.';
      case 'already-exists':
        return 'The data already exists.';
      case 'resource-exhausted':
        return 'Service quota exceeded. Please try again later.';
      case 'failed-precondition':
        return 'Operation failed due to a precondition error.';
      case 'aborted':
        return 'Operation was aborted. Please try again.';
      case 'out-of-range':
        return 'Operation was attempted past the valid range.';
      case 'unimplemented':
        return 'Operation is not implemented or supported.';
      case 'internal':
        return 'Internal server error. Please try again later.';
      case 'data-loss':
        return 'Unrecoverable data loss or corruption.';
      case 'unauthenticated':
        return 'You need to sign in to perform this action.';
      default:
        return 'Database error: ${e.message ?? 'Unknown error'}';
    }
  }
  
  // Google Sign-In Error Messages
  static String getGoogleSignInErrorMessage(Object error) {
    AppLogger.authError('Google Sign-In Error', error: error);
    
    final errorString = error.toString().toLowerCase();
    
    if (errorString.contains('network_error') || errorString.contains('network error')) {
      return 'Network error. Please check your internet connection and try again.';
    } else if (errorString.contains('sign_in_canceled') || errorString.contains('canceled')) {
      return 'Sign-in was canceled. Please try again.';
    } else if (errorString.contains('sign_in_failed') || errorString.contains('failed')) {
      return 'Google Sign-In failed. Please try again later.';
    } else if (errorString.contains('account_exists_with_different_credential')) {
      return 'An account already exists with a different sign-in method.';
    } else {
      return 'Google Sign-In failed. Please check your internet connection and try again.';
    }
  }

  static String getStorageErrorMessage(Object error) {
    final errorString = error.toString().toLowerCase();
    
    if (errorString.contains('object-not-found') || errorString.contains('not found')) {
      return 'Storage location not found. Please check your Firebase Storage configuration.';
    } else if (errorString.contains('unauthorized') || errorString.contains('permission-denied')) {
      return 'You do not have permission to upload files. Please sign in and try again.';
    } else if (errorString.contains('quota-exceeded')) {
      return 'Storage quota exceeded. Please contact support.';
    } else if (errorString.contains('retry-limit-exceeded')) {
      return 'Upload failed after multiple attempts. Please try again later.';
    } else if (errorString.contains('canceled')) {
      return 'Upload was canceled.';
    } else if (errorString.contains('network') || errorString.contains('connection')) {
      return 'Network error during upload. Please check your connection and try again.';
    } else {
      return 'File upload failed. Please try again.';
    }
  }
  
  // Network Error Messages
  static String getNetworkErrorMessage(dynamic error) {
    AppLogger.networkError('Network Error', error: error);
    
    String errorString = error.toString().toLowerCase();
    
    if (errorString.contains('socketexception') || 
        errorString.contains('no internet') ||
        errorString.contains('network is unreachable')) {
      return 'No internet connection. Please check your network settings.';
    } else if (errorString.contains('timeout')) {
      return 'Connection timed out. Please try again.';
    } else if (errorString.contains('host lookup failed')) {
      return 'Unable to connect to server. Please check your internet connection.';
    } else {
      return 'Network error occurred. Please try again.';
    }
  }
  
  // Generic Error Handler
  static String getGenericErrorMessage(dynamic error) {
    AppLogger.error('Generic Error', error: error);
    
    if (error is FirebaseAuthException) {
      return getAuthErrorMessage(error);
    } else if (error is FirebaseException) {
      return getFirestoreErrorMessage(error);
    } else {
      return 'An unexpected error occurred. Please try again.';
    }
  }
  
  // Show Error Snackbar
  static void showErrorSnackbar(String title, String message, {Duration? duration}) {
    AppLogger.uiError('Showing error snackbar: $title - $message');
    
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.TOP,
      backgroundColor: Get.theme.colorScheme.error,
      colorText: Get.theme.colorScheme.onError,
      duration: duration ?? const Duration(seconds: 4),
      margin: const EdgeInsets.all(16),
      borderRadius: 8,
      isDismissible: true,
      dismissDirection: DismissDirection.horizontal,
      forwardAnimationCurve: Curves.easeOutBack,
      reverseAnimationCurve: Curves.easeInBack,
    );
  }
  
  // Show Success Snackbar
  static void showSuccessSnackbar(String title, String message, {Duration? duration}) {
    AppLogger.ui('Showing success snackbar: $title - $message');
    
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.TOP,
      backgroundColor: Get.theme.colorScheme.primary,
      colorText: Get.theme.colorScheme.onPrimary,
      duration: duration ?? const Duration(seconds: 3),
      margin: const EdgeInsets.all(16),
      borderRadius: 8,
      isDismissible: true,
      dismissDirection: DismissDirection.horizontal,
      forwardAnimationCurve: Curves.easeOutBack,
      reverseAnimationCurve: Curves.easeInBack,
    );
  }
  
  // Show Info Snackbar
  static void showInfoSnackbar(String title, String message, {Duration? duration}) {
    AppLogger.ui('Showing info snackbar: $title - $message');
    
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.TOP,
      backgroundColor: Get.theme.colorScheme.surface,
      colorText: Get.theme.colorScheme.onSurface,
      duration: duration ?? const Duration(seconds: 3),
      margin: const EdgeInsets.all(16),
      borderRadius: 8,
      isDismissible: true,
      dismissDirection: DismissDirection.horizontal,
      forwardAnimationCurve: Curves.easeOutBack,
      reverseAnimationCurve: Curves.easeInBack,
    );
  }
}
