import 'package:flutter/material.dart';
import '../theme.dart';
import '../tutorial/tour_keys.dart';

class SignifyBottomNav extends StatelessWidget {
  final int current;
  final ValueChanged<int> onTap;
  const SignifyBottomNav({
    super.key,
    required this.current,
    required this.onTap,
  });

  static const _items = [
    _NavItem(Icons.home_outlined, Icons.home, 'Home'),
    _NavItem(
      Icons.warning_amber_outlined,
      Icons.warning_amber,
      'Emergency',
      isEmergency: true,
    ),
    _NavItem(Icons.camera_alt_outlined, Icons.camera_alt, 'Translate'),
    _NavItem(Icons.menu_book_outlined, Icons.menu_book, 'Phrases'),
    _NavItem(Icons.settings_outlined, Icons.settings, 'Settings'),
  ];

  static GlobalKey _itemKey(int i) {
    switch (i) {
      case 0:
        return TourKeys.navItem0;
      case 1:
        return TourKeys.navItem1;
      case 2:
        return TourKeys.navItem2;
      case 3:
        return TourKeys.navItem3;
      default:
        return TourKeys.navItem4;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return MediaQuery.withNoTextScaling(
      child: Container(
        key: TourKeys.bottomNavBar, // 🆕 tour target
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          border: Border(
            top: BorderSide(color: isDark ? Colors.white12 : AppColors.border),
          ),
        ),
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: SafeArea(
          top: false,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(_items.length, (i) {
              final item = _items[i];
              final active = i == current;
              final color = active
                  ? (item.isEmergency
                        ? AppColors.red
                        : (isDark ? Colors.white : AppColors.navy))
                  : AppColors.grey;
              return InkWell(
                key: _itemKey(i), // 🆕 per-item key
                onTap: () => onTap(i),
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        active ? item.active : item.icon,
                        size: 22,
                        color: color,
                      ),
                      const SizedBox(height: 2),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          item.label,
                          style: TextStyle(
                            fontSize: 11,
                            color: color,
                            fontWeight: active
                                ? FontWeight.w700
                                : FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final IconData active;
  final String label;
  final bool isEmergency;
  const _NavItem(
    this.icon,
    this.active,
    this.label, {
    this.isEmergency = false,
  });
}
