import 'package:admin_panel/core/constants/app_constants.dart';
import 'package:admin_panel/core/routes/admin_route_args.dart';
import 'package:admin_panel/core/routes/app_routes.dart';
import 'package:admin_panel/features/bookings/models/booking_status.dart';
import 'package:flutter/material.dart';

abstract final class DashboardNavigation {
  static void openCustomers(BuildContext context) {
    AppRoutes.navigateTo(context, AdminMenuItem.customers);
  }

  static void openBookings(
    BuildContext context, {
    BookingStatus? statusFilter,
  }) {
    AppRoutes.navigateTo(
      context,
      AdminMenuItem.bookings,
      arguments: statusFilter != null
          ? AdminRouteArgs(bookingsStatusFilter: statusFilter)
          : null,
    );
  }

  static void openServices(BuildContext context) {
    AppRoutes.navigateTo(context, AdminMenuItem.services);
  }

  static void openWorkers(BuildContext context) {
    AppRoutes.navigateTo(context, AdminMenuItem.workers);
  }
}
