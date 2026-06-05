import 'package:admin_panel/core/constants/app_constants.dart';
import 'package:admin_panel/core/routes/admin_route_args.dart';
import 'package:admin_panel/features/bookings/models/booking_status.dart';
import 'package:admin_panel/features/bookings/presentation/pages/bookings_page.dart';
import 'package:admin_panel/features/customers/presentation/pages/customers_page.dart';
import 'package:admin_panel/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:admin_panel/features/services/presentation/pages/services_page.dart';
import 'package:admin_panel/features/settings/presentation/pages/settings_page.dart';
import 'package:admin_panel/features/workers/presentation/pages/workers_page.dart';
import 'package:admin_panel/widgets/responsive_layout.dart';
import 'package:flutter/material.dart';

abstract final class AppRoutes {
  static const String initial = '/dashboard';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    final routeName = settings.name ?? initial;
    final menuItem = AdminMenuItem.fromRoute(routeName);

    if (menuItem == null) {
      return MaterialPageRoute<void>(
        settings: const RouteSettings(name: initial),
        builder: (_) => ResponsiveLayout(
          currentRoute: AdminMenuItem.dashboard.route,
          child: const DashboardPage(),
        ),
      );
    }

    return MaterialPageRoute<void>(
      settings: RouteSettings(name: menuItem.route),
      builder: (_) => ResponsiveLayout(
        currentRoute: menuItem.route,
        child: _buildPage(menuItem, settings),
      ),
    );
  }

  static Widget _buildPage(AdminMenuItem menuItem, RouteSettings settings) {
    final bookingFilter = _bookingStatusFilter(settings.arguments);

    return switch (menuItem) {
      AdminMenuItem.dashboard => const DashboardPage(),
      AdminMenuItem.services => const ServicesPage(),
      AdminMenuItem.bookings => BookingsPage(initialStatusFilter: bookingFilter),
      AdminMenuItem.workers => const WorkersPage(),
      AdminMenuItem.customers => const CustomersPage(),
      AdminMenuItem.settings => const SettingsPage(),
    };
  }

  static BookingStatus? _bookingStatusFilter(Object? arguments) {
    if (arguments is AdminRouteArgs) {
      return arguments.bookingsStatusFilter;
    }
    return null;
  }

  static void navigateTo(
    BuildContext context,
    AdminMenuItem item, {
    AdminRouteArgs? arguments,
  }) {
    final currentRoute = ModalRoute.of(context)?.settings.name;
    final currentArgs = ModalRoute.of(context)?.settings.arguments;
    if (currentRoute == item.route && currentArgs == arguments) return;

    Navigator.pushReplacementNamed(
      context,
      item.route,
      arguments: arguments,
    );
  }
}
