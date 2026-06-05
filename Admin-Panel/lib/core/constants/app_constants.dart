import 'package:flutter/material.dart';

abstract final class AppConstants {
  static const String appName = 'Home Services Admin';
  static const String appVersion = '1.0.0';

  static const double mobileBreakpoint = 768;
  static const double desktopBreakpoint = 1200;

  static const double sidebarExpandedWidth = 260;
  static const double sidebarCollapsedWidth = 72;
}

enum AdminMenuItem {
  dashboard(
    label: 'Dashboard',
    icon: Icons.dashboard_outlined,
    selectedIcon: Icons.dashboard,
    route: '/dashboard',
  ),
  services(
    label: 'Services',
    icon: Icons.home_repair_service_outlined,
    selectedIcon: Icons.home_repair_service,
    route: '/services',
  ),
  bookings(
    label: 'Bookings',
    icon: Icons.calendar_month_outlined,
    selectedIcon: Icons.calendar_month,
    route: '/bookings',
  ),
  workers(
    label: 'Workers',
    icon: Icons.engineering_outlined,
    selectedIcon: Icons.engineering,
    route: '/workers',
  ),
  customers(
    label: 'Customers',
    icon: Icons.people_outline,
    selectedIcon: Icons.people,
    route: '/customers',
  ),
  settings(
    label: 'Settings',
    icon: Icons.settings_outlined,
    selectedIcon: Icons.settings,
    route: '/settings',
  );

  const AdminMenuItem({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.route,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final String route;

  static AdminMenuItem? fromRoute(String? route) {
    if (route == null) return null;
    for (final item in AdminMenuItem.values) {
      if (item.route == route) return item;
    }
    return null;
  }
}
