import 'package:admin_panel/features/dashboard/models/dashboard_stats.dart';
import 'package:admin_panel/features/dashboard/models/recent_booking.dart';

class DashboardData {
  const DashboardData({
    required this.stats,
    required this.recentBookings,
  });

  final DashboardStats stats;
  final List<RecentBooking> recentBookings;
}
