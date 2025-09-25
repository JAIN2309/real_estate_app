import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/realtime_property_controller.dart';
import '../../controllers/wishlist_controller.dart';
import '../../core/utils/logger.dart';
import '../../themes/app_theme.dart';
import '../../widgets/property_card.dart';
import '../../widgets/connection_status_widget.dart';
import '../../widgets/category_filter.dart';
import '../../widgets/featured_properties.dart';
import '../../widgets/search_bar_widget.dart';
import '../../routes/app_routes.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final AuthController _authController = Get.find<AuthController>();
  final RealtimePropertyController _propertyController = Get.find<RealtimePropertyController>();
  final WishlistController _wishlistController = Get.find<WishlistController>();

  @override
  void initState() {
    super.initState();
    AppLogger.ui('HomeScreen initialized');
    // PropertyController already loads properties in onInit()
    // No need to call loadProperties() again here
  }

@override
Widget build(BuildContext context) {
  AppLogger.ui('Building HomeScreen');

  return Scaffold(
    backgroundColor: AppTheme.backgroundColor,
    body: Column(
      children: [
        // Connection Status Banner
        const ConnectionStatusWidget(),

        // Main Content
        Expanded(
          child: SafeArea(
            child: RefreshIndicator(
              onRefresh: () async {
                await _propertyController.loadProperties();
                await _wishlistController.loadWishlist();
              },
              child: CustomScrollView(
                slivers: [
                  // App Bar
                  SliverAppBar(
                    floating: true,
                    backgroundColor: Colors.transparent,
                    elevation: 0,
                    expandedHeight: 80,
                    flexibleSpace: Container(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Good Morning',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(
                                        color: AppTheme.textSecondaryColor,
                                      ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Flexible(
                                  child: Obx(
                                    () => Text(
                                      _authController.userModel?.name ?? 'User',
                                      style: Theme.of(context)
                                          .textTheme
                                          .headlineSmall
                                          ?.copyWith(
                                            fontWeight: FontWeight.bold,
                                            color: AppTheme.textPrimaryColor,
                                          ),
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 1,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: AppTheme.cardShadow,
                            ),
                            child: IconButton(
                              onPressed: () {
                                Get.toNamed(AppRoutes.notifications);
                              },
                              icon: const Icon(
                                Icons.notifications_outlined,
                                color: AppTheme.textPrimaryColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Search Bar
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: SearchBarWidget(
                        onSearchChanged: (query) {
                          _propertyController.setSearchQuery(query);
                        },
                        onFilterTap: () {
                          _showFilterBottomSheet();
                        },
                      ),
                    ),
                  ),

                  // Category Filter
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Obx(() => CategoryFilter(
                        selectedCategory: _propertyController.selectedType,
                        onCategorySelected: (category) {
                          print('🏠 Home category selected: $category');
                          _propertyController.setTypeFilter(category);
                        },
                      )),
                    ),
                  ),

                  // Featured Properties
                  SliverToBoxAdapter(
                    child: Obx(() {
                      final featuredProperties =
                          _propertyController.getFeaturedProperties();
                      if (featuredProperties.isEmpty) {
                        return const SizedBox.shrink();
                      }

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 16),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Featured Properties',
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall
                                      ?.copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: AppTheme.textPrimaryColor,
                                      ),
                                ),
                                TextButton(
                                  onPressed: () {
                                    // Navigate to all featured properties
                                  },
                                  child: const Text('See All'),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          FeaturedProperties(properties: featuredProperties),
                        ],
                      );
                    }),
                  ),

                  // Recent Properties Header
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Recent Properties',
                            style: Theme.of(context)
                                .textTheme
                                .headlineSmall
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.textPrimaryColor,
                                ),
                          ),
                          TextButton(
                            onPressed: () {
                              Get.toNamed(AppRoutes.properties);
                            },
                            child: const Text('See All'),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Properties Grid
                  Obx(() {
                    if (_propertyController.isLoading) {
                      return const SliverToBoxAdapter(
                        child: Center(
                          child: Padding(
                            padding: EdgeInsets.all(32),
                            child: CircularProgressIndicator(),
                          ),
                        ),
                      );
                    }

                    final properties = _propertyController.filteredProperties;

                    if (properties.isEmpty) {
                      return SliverToBoxAdapter(
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.all(32),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.home_outlined,
                                  size: 64,
                                  color: AppTheme.textLightColor,
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'No properties found',
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall
                                      ?.copyWith(
                                        color: AppTheme.textSecondaryColor,
                                      ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Try adjusting your search or filters',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(
                                        color: AppTheme.textLightColor,
                                      ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }

                    return SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            return AnimationConfiguration.staggeredList(
                              position: index,
                              duration: const Duration(milliseconds: 150), // Reduced from 375ms
                              delay: Duration(milliseconds: index * 25), // Reduced delay
                              child: SlideAnimation(
                                verticalOffset: 20.0, // Reduced from 50.0
                                child: FadeInAnimation(
                                  child: Padding(
                                    padding:
                                        const EdgeInsets.only(bottom: 16),
                                    child: PropertyCard(
                                      property: properties[index],
                                      onTap: () {
                                        Get.toNamed(AppRoutes.propertyDetail,
                                            arguments: properties[index]);
                                      },
                                      onWishlistTap: () {
                                        _wishlistController.toggleWishlist(
                                            properties[index].id);
                                      },
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                          childCount: properties.length,
                        ),
                      ),
                    );
                  }),

                  // Bottom Padding
                  const SliverToBoxAdapter(
                    child: SizedBox(height: 100),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    ),

    floatingActionButton: FloatingActionButton(
      heroTag: "home_fab",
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
            // TODO: Add filter options
            const Expanded(
              child: Center(
                child: Text('Filter options coming soon!'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
