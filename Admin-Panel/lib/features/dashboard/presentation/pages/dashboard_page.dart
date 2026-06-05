import 'package:admin_panel/features/bookings/data/booking_repository.dart';
import 'package:admin_panel/features/bookings/presentation/widgets/booking_details_dialog.dart';
import 'package:admin_panel/features/dashboard/data/dashboard_repository.dart';
import 'package:admin_panel/features/dashboard/models/dashboard_data.dart';
import 'package:admin_panel/features/dashboard/models/recent_booking.dart';
import 'package:admin_panel/features/dashboard/presentation/widgets/dashboard_stats_grid.dart';
import 'package:admin_panel/features/dashboard/presentation/widgets/recent_bookings_section.dart';
import 'package:flutter/material.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final DashboardRepository _dashboardRepository = DashboardRepository();
  final BookingRepository _bookingRepository = BookingRepository();
  late final Stream<DashboardData> _dashboardStream;

  @override
  void initState() {
    super.initState();
    _dashboardStream = _dashboardRepository.watchDashboard();
  }

  Future<void> _openBookingDetails(RecentBooking recent) async {
    try {
      final booking = await _bookingRepository.fetchBookingById(recent.id);
      if (!mounted) return;
      if (booking == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not load booking details.')),
        );
        return;
      }

      await BookingDetailsDialog.show(
        context,
        booking: booking,
        repository: _bookingRepository,
        onBookingUpdated: (_) {},
      );
    } on BookingRepositoryException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Dashboard',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Overview of your home services business at a glance.',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 24),
          StreamBuilder<DashboardData>(
            stream: _dashboardStream,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 48),
                  child: Center(
                    child: Text(
                      'Could not load dashboard: ${snapshot.error}',
                      textAlign: TextAlign.center,
                    ),
                  ),
                );
              }

              if (!snapshot.hasData) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 48),
                  child: Center(child: CircularProgressIndicator()),
                );
              }

              final data = snapshot.data!;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DashboardStatsGrid(stats: data.stats),
                  const SizedBox(height: 24),
                  RecentBookingsSection(
                    bookings: data.recentBookings,
                    onBookingTap: _openBookingDetails,
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
