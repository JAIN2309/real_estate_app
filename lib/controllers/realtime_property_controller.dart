import 'dart:convert';
import 'dart:io';
import 'dart:async';
import 'package:get/get.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:image_picker/image_picker.dart';
import '../models/property_model.dart';
import '../controllers/auth_controller.dart';
import '../core/services/firebase_service.dart';
import '../core/utils/logger.dart';
import '../core/utils/error_handler.dart';

class RealtimePropertyController extends GetxController {
  final FirebaseDatabase _database = FirebaseService.database;
  final AuthController _authController = Get.find<AuthController>();

  final RxList<PropertyModel> _properties = <PropertyModel>[].obs;
  final RxList<PropertyModel> _filteredProperties = <PropertyModel>[].obs;
  final RxList<PropertyModel> _userProperties = <PropertyModel>[].obs;
  final RxBool _isLoading = false.obs;

  // Filter properties
  final RxString _selectedType = 'all'.obs;
  final RxString _searchQuery = ''.obs;
  final RxString _selectedLocation = 'All'.obs;
  final RxString _priceRange = 'All'.obs;
  
  // Debounce timer for search
  Timer? _searchDebounceTimer;

  // Getters
  List<PropertyModel> get properties => _properties;
  List<PropertyModel> get filteredProperties => _filteredProperties;
  List<PropertyModel> get userProperties => _userProperties;
  bool get isLoading => _isLoading.value;
  String get selectedType => _selectedType.value;
  String get selectedLocation => _selectedLocation.value;
  String get searchQuery => _searchQuery.value;
  String get priceRange => _priceRange.value;

  @override
  void onInit() {
    super.onInit();
    AppLogger.info('RealtimePropertyController initialized');
    loadProperties();
    loadUserProperties();
  }

  // Load all properties from Realtime Database
  Future<void> loadProperties() async {
    try {
      _isLoading.value = true;
      AppLogger.info('Loading properties from Realtime Database');
      
      final ref = _database.ref('properties');
      final snapshot = await ref.get();
      
      if (snapshot.exists) {
        final data = Map<String, dynamic>.from(snapshot.value as Map);
        final List<PropertyModel> loadedProperties = [];
        
        data.forEach((key, value) {
          try {
            final propertyData = Map<String, dynamic>.from(value);
            propertyData['id'] = key; // Add the key as id
            
            // Only include active properties
            if (propertyData['isActive'] == true) {
              loadedProperties.add(PropertyModel.fromMap(propertyData));
            }
          } catch (e) {
            AppLogger.error('Error parsing property $key', error: e);
          }
        });
        
        // Sort by creation date (newest first)
        loadedProperties.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        
        _properties.value = loadedProperties;
        AppLogger.info('Loaded ${loadedProperties.length} properties successfully');
      } else {
        _properties.value = [];
        AppLogger.info('No properties found in database');
      }
      
      _applyFilters();
    } catch (e) {
      AppLogger.error('Failed to load properties', error: e);
      ErrorHandler.showErrorSnackbar('Error', ErrorHandler.getGenericErrorMessage(e));
    } finally {
      _isLoading.value = false;
    }
  }

  // Load user's properties

  // Convert images to base64 (for small images) or use external URLs
  Future<List<String>> processImages(List<XFile> imageFiles) async {
    List<String> imageData = [];
    
    for (XFile imageFile in imageFiles) {
      try {
        AppLogger.info('Processing image: ${imageFile.name}');
        
        final file = File(imageFile.path);
        final bytes = await file.readAsBytes();
        
        // Check file size (limit to 1MB for base64)
        if (bytes.length > 5 *  1024 * 1024) {
          AppLogger.warning('Image ${imageFile.name} is too large (${bytes.length} bytes)');
          ErrorHandler.showErrorSnackbar('Image Too Large', 'Please select images smaller than 5MB');
          continue;
        }
        
        // Convert to base64
        final base64String = base64Encode(bytes);
        final mimeType = _getMimeType(imageFile.name);
        final dataUrl = 'data:$mimeType;base64,$base64String';
        
        imageData.add(dataUrl);
        AppLogger.info('Image processed successfully: ${imageFile.name}');
      } catch (e) {
        AppLogger.error('Failed to process image: ${imageFile.name}', error: e);
        ErrorHandler.showErrorSnackbar('Image Processing Error', 'Failed to process ${imageFile.name}');
      }
    }
    
    AppLogger.info('Processed ${imageData.length} images successfully');
    return imageData;
  }

  String _getMimeType(String fileName) {
    final extension = fileName.toLowerCase().split('.').last;
    switch (extension) {
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'png':
        return 'image/png';
      case 'gif':
        return 'image/gif';
      case 'webp':
        return 'image/webp';
      default:
        return 'image/jpeg';
    }
  }

  // Add property to Realtime Database
// Add property safely
Future<void> addProperty(PropertyModel property) async {
  // Wait until the user model is loaded
  await _waitForUser();

  final user = _authController.userModel;
  final firebaseUser = _authController.firebaseUser;

  if (user == null || firebaseUser == null) {
    AppLogger.warning('Cannot add property: user not authenticated');
    ErrorHandler.showErrorSnackbar(
        'Authentication Required', 'Please sign in to add properties');
    return;
  }

  try {
    _isLoading.value = true;
    AppLogger.info('Adding new property: ${property.title}');

    final propertyWithOwner = property.copyWith(
      ownerId: user.id,
      ownerName: user.name,
      ownerEmail: user.email,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    final ref = _database.ref('properties').push();
    await ref.set(propertyWithOwner.toMap());

    AppLogger.info('Property added successfully: ${property.title}');

    await loadProperties();
    await loadUserProperties();
  } catch (e) {
    AppLogger.error('Failed to add property', error: e);
    ErrorHandler.showErrorSnackbar('Error', ErrorHandler.getGenericErrorMessage(e));
  } finally {
    _isLoading.value = false;
  }
}

// Helper: wait for user model to be ready
Future<void> _waitForUser({int timeoutSeconds = 5}) async {
  int elapsed = 0;
  while (_authController.userModel == null && elapsed < timeoutSeconds * 10) {
    await Future.delayed(const Duration(milliseconds: 100));
    elapsed++;
  }
}

// Load user's properties safely
Future<void> loadUserProperties() async {
  await _waitForUser(); // ensure user is loaded
  final user = _authController.userModel;

  if (user == null) {
    _userProperties.value = [];
    AppLogger.warning('User not loaded yet, skipping loadUserProperties');
    return;
  }

  try {
    AppLogger.info('Loading properties for user: ${user.name}');

    final ref = _database.ref('properties');
    final query = ref.orderByChild('ownerId').equalTo(user.id);
    final snapshot = await query.get();

    if (snapshot.exists) {
      final data = Map<String, dynamic>.from(snapshot.value as Map);
      final List<PropertyModel> userProps = [];

      data.forEach((key, value) {
        try {
          final propertyData = Map<String, dynamic>.from(value);
          propertyData['id'] = key;
          userProps.add(PropertyModel.fromMap(propertyData));
        } catch (e) {
          AppLogger.error('Error parsing user property $key', error: e);
        }
      });

      _userProperties.value = userProps;
      AppLogger.info('Loaded ${userProps.length} user properties');
    } else {
      _userProperties.value = [];
    }
  } catch (e) {
    AppLogger.error('Failed to load user properties', error: e);
  }
}

  // Update property
  Future<void> updateProperty(PropertyModel property) async {
    try {
      _isLoading.value = true;
      AppLogger.info('Updating property: ${property.id}');
      
      final updatedProperty = property.copyWith(updatedAt: DateTime.now());
      
      final ref = _database.ref('properties/${property.id}');
      await ref.update(updatedProperty.toMap());
      
      AppLogger.info('Property updated successfully: ${property.id}');
      ErrorHandler.showSuccessSnackbar('Success', 'Property updated successfully!');
      
      await loadProperties();
      await loadUserProperties();
    } catch (e) {
      AppLogger.error('Failed to update property', error: e);
      ErrorHandler.showErrorSnackbar('Error', ErrorHandler.getGenericErrorMessage(e));
    } finally {
      _isLoading.value = false;
    }
  }

  // Delete property
  Future<void> deleteProperty(String propertyId) async {
    try {
      _isLoading.value = true;
      AppLogger.info('Deleting property: $propertyId');
      
      final ref = _database.ref('properties/$propertyId');
      await ref.remove();
      
      AppLogger.info('Property deleted successfully: $propertyId');
      ErrorHandler.showSuccessSnackbar('Success', 'Property deleted successfully!');
      
      await loadProperties();
      await loadUserProperties();
    } catch (e) {
      AppLogger.error('Failed to delete property', error: e);
      ErrorHandler.showErrorSnackbar('Error', ErrorHandler.getGenericErrorMessage(e));
    } finally {
      _isLoading.value = false;
    }
  }

  // Increment property views
  Future<void> incrementViews(String propertyId) async {
    try {
      AppLogger.info('Incrementing views for property: $propertyId');
      
      final ref = _database.ref('properties/$propertyId/views');
      await ref.runTransaction((currentValue) {
        final currentViews = (currentValue as int?) ?? 0;
        return Transaction.success(currentViews + 1);
      });
      
      AppLogger.info('Views incremented for property: $propertyId');
    } catch (e) {
      AppLogger.error('Failed to increment views', error: e);
      // Don't show error to user for view increment failures
    }
  }

  // Filter methods
  void setTypeFilter(String type) {
    AppLogger.info('Setting type filter from ${_selectedType.value} to $type');
    _selectedType.value = type;
    AppLogger.info('Type filter updated to: ${_selectedType.value}');
    _applyFilters();
  }

  void setLocationFilter(String location) {
    _selectedLocation.value = location;
    _applyFilters();
  }

  void setSearchQuery(String query) {
    _searchQuery.value = query;
    
    // Cancel previous timer
    _searchDebounceTimer?.cancel();
    
    // Apply filters with debounce to improve performance
    _searchDebounceTimer = Timer(const Duration(milliseconds: 300), () {
      _applyFilters();
    });
  }

  void setPriceRange(String range) {
    _priceRange.value = range;
    _applyFilters();
  }

  void _applyFilters() {
    // Early return if no properties
    if (_properties.isEmpty) {
      _filteredProperties.value = [];
      return;
    }
    
    final selectedType = _selectedType.value;
    final selectedLocation = _selectedLocation.value;
    final searchQuery = _searchQuery.value.toLowerCase().trim();
    
    var filtered = _properties.where((property) {
      // Type filter - optimized comparison
      if (selectedType != 'all' && selectedType != 'All' && property.type != selectedType) {
        return false;
      }
      
      // Location filter - optimized comparison
      if (selectedLocation != 'All' && property.city != selectedLocation) {
        return false;
      }
      
      // Search query - optimized with early return
      if (searchQuery.isNotEmpty) {
        final titleLower = property.title.toLowerCase();
        final descLower = property.description.toLowerCase();
        final cityLower = property.city.toLowerCase();
        
        if (!titleLower.contains(searchQuery) &&
            !descLower.contains(searchQuery) &&
            !cityLower.contains(searchQuery)) {
          return false;
        }
      }
      
      return true;
    }).toList();

    _filteredProperties.value = filtered;
    AppLogger.info('Applied filters: ${filtered.length} properties match criteria');
  }

  // Get featured properties
  List<PropertyModel> getFeaturedProperties() {
    return _properties.where((property) => property.isFeatured).take(5).toList();
  }

  // Real-time listeners
  void startRealtimeListener() {
    AppLogger.info('Starting real-time property listener');
    
    _database.ref('properties').onValue.listen((event) {
      if (event.snapshot.exists) {
        AppLogger.info('Real-time update received');
        loadProperties(); // Reload properties when data changes
      }
    });
  }

  @override
  void onClose() {
    _searchDebounceTimer?.cancel();
    AppLogger.info('RealtimePropertyController disposed');
    super.onClose();
  }
}
