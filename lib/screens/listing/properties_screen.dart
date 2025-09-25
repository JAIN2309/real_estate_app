import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import '../../controllers/realtime_property_controller.dart';
import '../../controllers/wishlist_controller.dart';
import '../../themes/app_theme.dart';
import '../../widgets/property_card.dart';
import '../../widgets/search_bar_widget.dart';
import '../../routes/app_routes.dart';
import '../../widgets/category_filter.dart';

class PropertiesScreen extends StatefulWidget {
  const PropertiesScreen({super.key});

  @override
  State<PropertiesScreen> createState() => _PropertiesScreenState();
}

class _PropertiesScreenState extends State<PropertiesScreen> {
  final RealtimePropertyController _propertyController = Get.find<RealtimePropertyController>();
  final WishlistController _wishlistController = Get.find<WishlistController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text(
          'Properties',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: AppTheme.textPrimaryColor,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: AppTheme.cardShadow,
            ),
            child: const Icon(
              Icons.arrow_back_ios_new,
              color: AppTheme.textPrimaryColor,
              size: 18,
            ),
          ),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: AppTheme.cardShadow,
            ),
            child: IconButton(
              onPressed: () {
                _showSortBottomSheet();
              },
              icon: const Icon(
                Icons.sort,
                color: AppTheme.textPrimaryColor,
              ),
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await _propertyController.loadProperties();
        },
        child: Column(
          children: [
            // Search Bar
            Padding(
              padding: const EdgeInsets.all(16),
              child: SearchBarWidget(
                onSearchChanged: (query) {
                  _propertyController.setSearchQuery(query);
                },
                onFilterTap: () {
                  _showFilterBottomSheet();
                },
              ),
            ),

            // Category Filter
            Obx(() => CategoryFilter(
              selectedCategory: _propertyController.selectedType,
              onCategorySelected: (category) {
                print('🎯 Category selected: $category');
                _propertyController.setTypeFilter(category);
              },
            )),

            const SizedBox(height: 16),

            // Properties List
            Expanded(
              child: Obx(() {
                if (_propertyController.isLoading) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                final properties = _propertyController.filteredProperties;

                if (properties.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.home_outlined,
                          size: 64,
                          color: AppTheme.textLightColor,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No properties found',
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            color: AppTheme.textSecondaryColor,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Try adjusting your search or filters',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppTheme.textLightColor,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return AnimationLimiter(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: properties.length,
                    physics: const BouncingScrollPhysics(),
                    cacheExtent: 1000, // Pre-cache more items for smoother scrolling
                    itemBuilder: (context, index) {
                      return AnimationConfiguration.staggeredList(
                        position: index,
                        duration: const Duration(milliseconds: 150), // Reduced from 375ms
                        delay: Duration(milliseconds: index * 25), // Reduced delay
                        child: SlideAnimation(
                          verticalOffset: 20.0, // Reduced from 50.0
                          child: FadeInAnimation(
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 16),
                              child: PropertyCard(
                                property: properties[index],
                                onTap: () {
                                  Get.toNamed(AppRoutes.propertyDetail, arguments: properties[index]);
                                },
                                onWishlistTap: () {
                                  _wishlistController.toggleWishlist(properties[index].id);
                                },
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                );
              }),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: "properties_fab",
        onPressed: () {
          Get.toNamed(AppRoutes.addProperty);
        },
        backgroundColor: AppTheme.primaryColor,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  void _showFilterBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.7,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: AppTheme.gray300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Filter Properties',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const Expanded(
              child: Center(
                child: Text('Advanced filters coming soon!'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showSortBottomSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: AppTheme.gray300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Sort By',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.access_time),
              title: const Text('Newest First'),
              onTap: () {
                Get.back();
                // TODO: Implement sorting
              },
            ),
            ListTile(
              leading: const Icon(Icons.attach_money),
              title: const Text('Price: Low to High'),
              onTap: () {
                Get.back();
                // TODO: Implement sorting
              },
            ),
            ListTile(
              leading: const Icon(Icons.attach_money),
              title: const Text('Price: High to Low'),
              onTap: () {
                Get.back();
                // TODO: Implement sorting
              },
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
