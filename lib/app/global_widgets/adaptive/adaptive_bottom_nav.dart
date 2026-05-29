import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:venturo_skeleton/app/core/extensions/context_ext.dart';
import 'package:venturo_skeleton/app/core/platform/app_platform.dart';
import 'package:venturo_skeleton/app/core/theme/app_colors.dart';

class AdaptiveNavItem {
  final IconData icon;
  final IconData? activeIcon;
  final String label;

  const AdaptiveNavItem({
    required this.icon,
    required this.label,
    this.activeIcon,
  });
}

/// Bottom navigation that renders a CupertinoTabBar on iOS and a Material 3
/// NavigationBar on Android. Drive it from a controller's reactive index and an
/// IndexedStack body (see HomeView).
class AdaptiveBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<AdaptiveNavItem> items;

  const AdaptiveBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    if (AppPlatform.isCupertino) {
      return CupertinoTabBar(
        currentIndex: currentIndex,
        onTap: onTap,
        activeColor: AppColors.primary,
        inactiveColor: AppColors.textTertiary,
        backgroundColor:
            (context.isDarkMode ? AppColors.surfaceDark : AppColors.surface)
                .withValues(alpha: 0.94),
        items: items
            .map(
              (e) => BottomNavigationBarItem(
                icon: Icon(e.icon),
                activeIcon: Icon(e.activeIcon ?? e.icon),
                label: e.label,
              ),
            )
            .toList(),
      );
    }

    return NavigationBar(
      selectedIndex: currentIndex,
      onDestinationSelected: onTap,
      destinations: items
          .map(
            (e) => NavigationDestination(
              icon: Icon(e.icon),
              selectedIcon: Icon(e.activeIcon ?? e.icon),
              label: e.label,
            ),
          )
          .toList(),
    );
  }
}
