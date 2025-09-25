import 'package:get/get.dart';
import 'logger.dart';

class NavigationHelper {
  static void safeNavigate(String route, {dynamic arguments}) {
    try {
      AppLogger.info('Navigating to: $route');
      if (arguments != null) {
        Get.toNamed(route, arguments: arguments);
      } else {
        Get.toNamed(route);
      }
    } catch (e) {
      AppLogger.error('Navigation failed for route: $route', error: e);
      // Fallback to a safe route or show error
      Get.snackbar(
        'Navigation Error',
        'Failed to navigate to the requested page',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  static void safeBack({Duration? delay}) {
    try {
      if (delay != null) {
        // Add delay to avoid conflicts with snackbars or other UI operations
        Future.delayed(delay, () {
          try {
            Get.back();
          } catch (e) {
            AppLogger.error('Delayed navigation back failed', error: e);
          }
        });
      } else {
        // Immediate navigation back
        Get.back();
      }
    } catch (e) {
      AppLogger.error('Failed to navigate back', error: e);
      // If Get.back() fails, we're probably at the root
      AppLogger.warning('Cannot navigate back - likely at root route');
    }
  }

  static void safeOffAllNamed(String route) {
    try {
      AppLogger.info('Replacing all routes with: $route');
      Get.offAllNamed(route);
    } catch (e) {
      AppLogger.error('Failed to replace all routes with: $route', error: e);
    }
  }
}
