import 'package:get/get.dart';
import 'package:firebase_database/firebase_database.dart';
import '../models/property_model.dart';
import '../core/services/firebase_service.dart';
import '../core/utils/logger.dart';
import '../core/utils/error_handler.dart';
import '../themes/app_theme.dart';
import 'auth_controller.dart';

class WishlistController extends GetxController {
  final FirebaseDatabase _database = FirebaseService.database;
  final AuthController _authController = Get.find<AuthController>();

  final RxList<String> _wishlistIds = <String>[].obs;
  final RxList<PropertyModel> _wishlistProperties = <PropertyModel>[].obs;
  final RxBool _isLoading = false.obs;

  List<String> get wishlistIds => _wishlistIds;
  List<PropertyModel> get wishlistProperties => _wishlistProperties;
  bool get isLoading => _isLoading.value;

  @override
  void onInit() {
    super.onInit();
    loadWishlist();
  }

  Future<void> loadWishlist() async {
    if (_authController.userModel == null) return;

    try {
      _isLoading.value = true;
      AppLogger.info('Loading wishlist for user: ${_authController.userModel!.id}');
      
      // Load wishlist IDs from Realtime Database
      final wishlistRef = _database.ref('wishlist/${_authController.userModel!.id}');
      final snapshot = await wishlistRef.get();

      if (snapshot.exists) {
        final data = Map<String, dynamic>.from(snapshot.value as Map);
        _wishlistIds.value = List<String>.from(data['propertyIds'] ?? []);
        AppLogger.info('Loaded ${_wishlistIds.length} wishlist items');
      } else {
        _wishlistIds.clear();
        AppLogger.info('No wishlist found for user');
      }

      // Load actual property data
      await _loadWishlistProperties();
    } catch (e) {
      AppLogger.error('Failed to load wishlist', error: e);
      ErrorHandler.showErrorSnackbar('Error', 'Failed to load wishlist');
    } finally {
      _isLoading.value = false;
    }
  }

  Future<void> _loadWishlistProperties() async {
    if (_wishlistIds.isEmpty) {
      _wishlistProperties.clear();
      return;
    }

    try {
      AppLogger.info('Loading wishlist properties for ${_wishlistIds.length} items');
      final List<PropertyModel> properties = [];
      
      // Load each property from Realtime Database
      for (String propertyId in _wishlistIds) {
        final propertyRef = _database.ref('properties/$propertyId');
        final snapshot = await propertyRef.get();
        
        if (snapshot.exists) {
          try {
            final propertyData = Map<String, dynamic>.from(snapshot.value as Map);
            propertyData['id'] = propertyId;
            
            // Only include active properties
            if (propertyData['isActive'] == true) {
              properties.add(PropertyModel.fromMap(propertyData));
            }
          } catch (e) {
            AppLogger.error('Error parsing wishlist property $propertyId', error: e);
          }
        }
      }
      
      _wishlistProperties.value = properties;
      AppLogger.info('Loaded ${properties.length} wishlist properties');
    } catch (e) {
      AppLogger.error('Failed to load wishlist properties', error: e);
      ErrorHandler.showErrorSnackbar('Error', 'Failed to load wishlist properties');
    }
  }

  Future<void> toggleWishlist(String propertyId) async {
    if (_authController.userModel == null) {
      ErrorHandler.showErrorSnackbar('Error', 'Please sign in to manage wishlist');
      return;
    }

    try {
      final userId = _authController.userModel!.id;
      final wishlistRef = _database.ref('wishlist/$userId');

      if (_wishlistIds.contains(propertyId)) {
        // Remove from wishlist
        _wishlistIds.remove(propertyId);
        
        await wishlistRef.update({
          'propertyIds': _wishlistIds,
          'updatedAt': ServerValue.timestamp,
        });
        
        AppLogger.info('Property $propertyId removed from wishlist');
        Get.snackbar('Removed', 'Property removed from wishlist', 
          backgroundColor: AppTheme.errorColor.withOpacity(0.1),
          colorText: AppTheme.errorColor);
      } else {
        // Add to wishlist
        _wishlistIds.add(propertyId);
        
        await wishlistRef.set({
          'propertyIds': _wishlistIds,
          'userId': userId,
          'updatedAt': ServerValue.timestamp,
          'createdAt': ServerValue.timestamp,
        });
        
        AppLogger.info('Property $propertyId added to wishlist');
        Get.snackbar('Added', 'Property added to wishlist',
          backgroundColor: AppTheme.successColor.withOpacity(0.1),
          colorText: AppTheme.successColor);
      }

      // Reload wishlist properties
      await _loadWishlistProperties();
    } catch (e) {
      AppLogger.error('Failed to update wishlist', error: e);
      ErrorHandler.showErrorSnackbar('Error', 'Failed to update wishlist');
    }
  }

  bool isInWishlist(String propertyId) {
    return _wishlistIds.contains(propertyId);
  }

  Future<void> clearWishlist() async {
    if (_authController.userModel == null) return;

    try {
      _isLoading.value = true;
      AppLogger.info('Clearing wishlist for user: ${_authController.userModel!.id}');
      
      await _database
          .ref('wishlist/${_authController.userModel!.id}')
          .remove();

      _wishlistIds.clear();
      _wishlistProperties.clear();
      
      AppLogger.info('Wishlist cleared successfully');
      Get.snackbar('Success', 'Wishlist cleared',
        backgroundColor: AppTheme.successColor.withOpacity(0.1),
        colorText: AppTheme.successColor);
    } catch (e) {
      AppLogger.error('Failed to clear wishlist', error: e);
      ErrorHandler.showErrorSnackbar('Error', 'Failed to clear wishlist');
    } finally {
      _isLoading.value = false;
    }
  }

  int get wishlistCount => _wishlistIds.length;
}
