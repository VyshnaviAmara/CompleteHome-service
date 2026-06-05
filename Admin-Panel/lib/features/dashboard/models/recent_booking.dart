import 'package:admin_panel/features/bookings/models/booking_status.dart';

class RecentBooking {
  const RecentBooking({
    required this.id,
    required this.customerName,
    required this.service,
    required this.date,
    required this.status,
  });

  final String id;
  final String customerName;
  final String service;
  final DateTime date;
  final BookingStatus status;
}
