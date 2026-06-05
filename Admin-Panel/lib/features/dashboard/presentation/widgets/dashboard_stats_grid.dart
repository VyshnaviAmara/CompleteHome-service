import 'package:admin_panel/core/constants/app_constants.dart';
import 'package:admin_panel/features/bookings/models/booking_status.dart';
import 'package:admin_panel/features/dashboard/models/dashboard_stats.dart';
import 'package:admin_panel/features/dashboard/presentation/utils/dashboard_navigation.dart';
import 'package:admin_panel/features/dashboard/presentation/widgets/dashboard_stat_card.dart';
import 'package:flutter/material.dart';

class DashboardStatsGrid extends StatelessWidget {
  const DashboardStatsGrid({
    super.key,
    required this.stats,
  });

  final DashboardStats stats;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final cards = _statCards(context, colorScheme);

    return LayoutBuilder(
      builder: (context, constraints) {
        final columnCount = _columnCountForWidth(constraints.maxWidth);
        const spacing = 16.0;
        final itemWidth =
            (constraints.maxWidth - (spacing * (columnCount - 1))) / columnCount;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: cards.map((card) {
            return SizedBox(
              width: itemWidth,
              child: card,
            );
          }).toList(),
        );
      },
    );
  }

  int _columnCountForWidth(double width) {
    if (width < AppConstants.mobileBreakpoint) return 1;
    if (width < AppConstants.desktopBreakpoint) return 2;
    return 3;
  }

  List<DashboardStatCard> _statCards(BuildContext context, ColorScheme colorScheme) {
    return [
      DashboardStatCard(
        title: 'Total Bookings',
        value: stats.totalBookings.toString(),
        icon: Icons.calendar_month_outlined,
        iconColor: colorScheme.primary,
        iconBackgroundColor: colorScheme.primaryContainer,
        onTap: () => DashboardNavigation.openBookings(context),
      ),
      DashboardStatCard(
        title: 'Pending Bookings',
        value: stats.pendingBookings.toString(),
        icon: Icons.pending_actions_outlined,
        iconColor: colorScheme.tertiary,
        iconBackgroundColor: colorScheme.tertiaryContainer,
        onTap: () => DashboardNavigation.openBookings(
          context,
          statusFilter: BookingStatus.pending,
        ),
      ),
      DashboardStatCard(
        title: 'Confirmed Bookings',
        value: stats.confirmedBookings.toString(),
        icon: Icons.verified_outlined,
        iconColor: const Color(0xFF1565C0),
        iconBackgroundColor: const Color(0xFFE3F2FD),
        onTap: () => DashboardNavigation.openBookings(
          context,
          statusFilter: BookingStatus.confirmed,
        ),
      ),
      DashboardStatCard(
        title: 'Worker Assigned',
        value: stats.workerAssignedBookings.toString(),
        icon: Icons.engineering_outlined,
        iconColor: const Color(0xFF3949AB),
        iconBackgroundColor: const Color(0xFFE8EAF6),
        onTap: () => DashboardNavigation.openBookings(
          context,
          statusFilter: BookingStatus.workerAssigned,
        ),
      ),
      DashboardStatCard(
        title: 'Completed Bookings',
        value: stats.completedBookings.toString(),
        icon: Icons.check_circle_outline,
        iconColor: const Color(0xFF2E7D32),
        iconBackgroundColor: const Color(0xFFE8F5E9),
        onTap: () => DashboardNavigation.openBookings(
          context,
          statusFilter: BookingStatus.completed,
        ),
      ),
      DashboardStatCard(
        title: 'Cancelled Bookings',
        value: stats.cancelledBookings.toString(),
        icon: Icons.cancel_outlined,
        iconColor: colorScheme.error,
        iconBackgroundColor: colorScheme.errorContainer,
        onTap: () => DashboardNavigation.openBookings(
          context,
          statusFilter: BookingStatus.cancelled,
        ),
      ),
      DashboardStatCard(
        title: 'Total Customers',
        value: stats.totalCustomers.toString(),
        icon: Icons.people_outline,
        iconColor: const Color(0xFF6A1B9A),
        iconBackgroundColor: const Color(0xFFF3E5F5),
        onTap: () => DashboardNavigation.openCustomers(context),
      ),
      DashboardStatCard(
        title: 'Total Services',
        value: stats.totalServices.toString(),
        icon: Icons.home_repair_service_outlined,
        iconColor: const Color(0xFF00695C),
        iconBackgroundColor: const Color(0xFFE0F2F1),
        onTap: () => DashboardNavigation.openServices(context),
      ),
      DashboardStatCard(
        title: 'Total Workers',
        value: stats.totalWorkers.toString(),
        icon: Icons.badge_outlined,
        iconColor: const Color(0xFF1565C0),
        iconBackgroundColor: const Color(0xFFE3F2FD),
        onTap: () => DashboardNavigation.openWorkers(context),
      ),
    ];
  }
}
