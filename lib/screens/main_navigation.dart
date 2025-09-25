import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/chat_controller.dart';
import '../themes/app_theme.dart';
import 'home/home_screen.dart';
import 'listing/properties_screen.dart';
import 'listing/wishlist_screen.dart';
import 'chat/chat_list_screen.dart';
import 'profile/profile_screen.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> with TickerProviderStateMixin {
  int _currentIndex = 0;
  final ChatController _chatController = Get.find<ChatController>();
  late AnimationController _animationController;
  late Animation<double> _animation;

  final List<Widget> _screens = [
    const HomeScreen(),
    const PropertiesScreen(),
    const WishlistScreen(),
    const ChatListScreen(),
    const ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _animation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(
                  icon: Icons.home_outlined,
                  activeIcon: Icons.home,
                  label: 'Home',
                  index: 0,
                ),
                _buildNavItem(
                  icon: Icons.search_outlined,
                  activeIcon: Icons.search,
                  label: 'Search',
                  index: 1,
                ),
                _buildNavItem(
                  icon: Icons.favorite_outline,
                  activeIcon: Icons.favorite,
                  label: 'Wishlist',
                  index: 2,
                ),
                _buildNavItem(
                  icon: Icons.chat_bubble_outline,
                  activeIcon: Icons.chat_bubble,
                  label: 'Chat',
                  index: 3,
                  showBadge: true,
                ),
                _buildNavItem(
                  icon: Icons.person_outline,
                  activeIcon: Icons.person,
                  label: 'Profile',
                  index: 4,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required IconData activeIcon,
    required String label,
    required int index,
    bool showBadge = false,
  }) {
    final isActive = _currentIndex == index;
    print('🎨 Building tab $index, isActive: $isActive, currentIndex: $_currentIndex');
    
    return GestureDetector(
      onTap: () {
        print('🔘 Tab $index tapped, current: $_currentIndex');
        if (_currentIndex != index) {
          _animationController.reset();
          setState(() {
            _currentIndex = index;
            print('✅ Tab changed to: $_currentIndex');
          });
          _animationController.forward();
        }
      },
      child: TweenAnimationBuilder<Color?>(
        duration: const Duration(milliseconds: 50), // Very fast color change
        tween: ColorTween(
          begin: Colors.transparent,
          end: isActive ? AppTheme.primaryColor.withOpacity(0.15) : Colors.transparent,
        ),
        builder: (context, color, child) {
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(20),
            ),
            child: child,
          );
        },
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              children: [
                TweenAnimationBuilder<Color?>(
                  duration: const Duration(milliseconds: 50),
                  tween: ColorTween(
                    begin: AppTheme.gray400,
                    end: isActive ? AppTheme.primaryColor : AppTheme.gray400,
                  ),
                  builder: (context, color, child) {
                    return Icon(
                      isActive ? activeIcon : icon,
                      color: color,
                      size: 24,
                    );
                  },
                ),
                if (showBadge)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Obx(() {
                      final unreadCount = _chatController.totalUnreadCount;
                      if (unreadCount == 0) return const SizedBox.shrink();
                      
                      return Container(
                        padding: const EdgeInsets.all(2),
                        decoration: const BoxDecoration(
                          color: AppTheme.errorColor,
                          shape: BoxShape.circle,
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 16,
                          minHeight: 16,
                        ),
                        child: Text(
                          unreadCount > 99 ? '99+' : unreadCount.toString(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      );
                    }),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            TweenAnimationBuilder<Color?>(
              duration: const Duration(milliseconds: 50),
              tween: ColorTween(
                begin: AppTheme.gray400,
                end: isActive ? AppTheme.primaryColor : AppTheme.gray400,
              ),
              builder: (context, color, child) {
                return Text(
                  label,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: color,
                    fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
