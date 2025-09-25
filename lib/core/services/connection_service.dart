import 'dart:async';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import '../utils/logger.dart';
import '../utils/error_handler.dart';
import 'firebase_service.dart';

class ConnectionService extends GetxService {
  static ConnectionService get instance => Get.find<ConnectionService>();
  
  final RxBool _isFirebaseConnected = false.obs;
  final RxBool _isAuthConnected = false.obs;
  final RxString _connectionStatus = 'Checking connection...'.obs;
  
  Timer? _connectionTimer;
  
  // Getters
  bool get isFirebaseConnected => _isFirebaseConnected.value;
  bool get isAuthConnected => _isAuthConnected.value;
  String get connectionStatus => _connectionStatus.value;
  
  // Reactive getters
  RxBool get isFirebaseConnectedRx => _isFirebaseConnected;
  RxBool get isAuthConnectedRx => _isAuthConnected;
  RxString get connectionStatusRx => _connectionStatus;
  
  @override
  void onInit() {
    super.onInit();
    AppLogger.info('ConnectionService initialized');
    _startConnectionMonitoring();
  }
  
  @override
  void onClose() {
    _connectionTimer?.cancel();
    AppLogger.info('ConnectionService closed');
    super.onClose();
  }
  
  void _startConnectionMonitoring() {
    AppLogger.info('Starting Firebase connection monitoring');
    
    // Initial check
    _checkFirebaseConnection();
    _checkAuthConnection();
    
    // Periodic checks every 60 seconds (less aggressive)
    _connectionTimer = Timer.periodic(const Duration(seconds: 60), (timer) {
      _checkFirebaseConnection();
      _checkAuthConnection();
    });
  }
  
  Future<void> _checkFirebaseConnection() async {
  try {
    AppLogger.debug('Checking Realtime Database connection (using .info/connected)...');

    final connectedRef = FirebaseService.database.ref('.info/connected');
    final event = await connectedRef.get().timeout(
      const Duration(seconds: 8),
      onTimeout: () {
        throw TimeoutException('Realtime Database connection timeout');
      },
    );

    final isConnected = event.value == true;

    if (isConnected) {
      if (!_isFirebaseConnected.value) {
        AppLogger.firebase('Realtime Database connection established');
        ErrorHandler.showSuccessSnackbar(
          'Connected',
          'Database connection restored',
        );
      }
      _isFirebaseConnected.value = true;
    } else {
      if (_isFirebaseConnected.value) {
        ErrorHandler.showErrorSnackbar(
          'Connection Lost',
          'Database connection lost. Retrying...',
        );
      }
      _isFirebaseConnected.value = false;
    }
  } catch (e) {
    AppLogger.firebaseError('Realtime Database connection failed', error: e);
    _isFirebaseConnected.value = false;
  }

  _updateConnectionStatus();
}

  
  Future<void> _checkAuthConnection() async {
    try {
      AppLogger.debug('Checking Firebase Auth connection...');
      
      // Check if Firebase Auth is available
      final auth = FirebaseAuth.instance;
      
      // Try to get current user (this checks auth connection)
      final user = auth.currentUser;
      
      if (!_isAuthConnected.value) {
        AppLogger.auth('Firebase Auth connection established');
      }
      
      _isAuthConnected.value = true;
      _updateConnectionStatus();
      
      if (user != null) {
        AppLogger.auth('User is authenticated: ${user.uid}');
      } else {
        AppLogger.auth('No authenticated user');
      }
      
    } catch (e) {
      AppLogger.authError('Firebase Auth connection failed', error: e);
      
      if (_isAuthConnected.value) {
        ErrorHandler.showErrorSnackbar(
          'Auth Connection Lost', 
          'Authentication service unavailable'
        );
      }
      
      _isAuthConnected.value = false;
      _updateConnectionStatus();
    }
  }
  
  void _updateConnectionStatus() {
    if (_isFirebaseConnected.value && _isAuthConnected.value) {
      _connectionStatus.value = 'All services connected';
    } else if (_isFirebaseConnected.value) {
      _connectionStatus.value = 'Database connected, Auth unavailable';
    } else if (_isAuthConnected.value) {
      _connectionStatus.value = 'Auth connected, Database unavailable';
    } else {
      _connectionStatus.value = 'Services unavailable';
    }
    
    AppLogger.info('Connection status updated: ${_connectionStatus.value}');
  }
  
  // Manual connection check
  Future<void> checkConnection() async {
    AppLogger.info('Manual connection check requested');
    ErrorHandler.showInfoSnackbar('Checking', 'Verifying connections...');
    
    await Future.wait([
      _checkFirebaseConnection(),
      _checkAuthConnection(),
    ]);
  }
  
  // Check if we can perform Firebase operations (requires both Auth and Database)
  bool canPerformFirebaseOperations() {
    final canPerform = _isFirebaseConnected.value && _isAuthConnected.value;
    
    if (!canPerform) {
      AppLogger.warning('Cannot perform Firebase operations - Connection status: ${_connectionStatus.value}');
      ErrorHandler.showErrorSnackbar(
        'Connection Required', 
        'Please check your internet connection and try again'
      );
    }
    
    return canPerform;
  }
  
  // Check if we can perform Auth operations (only requires Auth)
  bool canPerformAuthOperations() {
    final canPerform = _isAuthConnected.value;
    
    if (!canPerform) {
      AppLogger.warning('Cannot perform Auth operations - Auth connection status: ${_isAuthConnected.value}');
      ErrorHandler.showErrorSnackbar(
        'Authentication Required', 
        'Please check your internet connection and try again'
      );
    }
    
    return canPerform;
  }
  
  // Retry connection
  Future<void> retryConnection() async {
    AppLogger.info('Retrying Firebase connections');
    ErrorHandler.showInfoSnackbar('Retrying', 'Attempting to reconnect...');
    
    _isFirebaseConnected.value = false;
    _isAuthConnected.value = false;
    _connectionStatus.value = 'Reconnecting...';
    
    await Future.delayed(const Duration(seconds: 2));
    
    await Future.wait([
      _checkFirebaseConnection(),
      _checkAuthConnection(),
    ]);
  }
  
  // Force immediate connection check
  Future<void> forceConnectionCheck() async {
    AppLogger.info('Force checking Firebase connections');
    await Future.wait([
      _checkFirebaseConnection(),
      _checkAuthConnection(),
    ]);
  }
}

class TimeoutException implements Exception {
  final String message;
  TimeoutException(this.message);
  
  @override
  String toString() => 'TimeoutException: $message';
}
