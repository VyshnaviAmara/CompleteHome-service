import 'package:admin_panel/features/bookings/models/booking_status.dart';

/// Optional arguments when navigating between admin sections.
class AdminRouteArgs {
  const AdminRouteArgs({this.bookingsStatusFilter});

  final BookingStatus? bookingsStatusFilter;
}
