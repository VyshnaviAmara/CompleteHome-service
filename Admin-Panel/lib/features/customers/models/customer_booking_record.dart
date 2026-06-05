class CustomerBookingRecord {
  const CustomerBookingRecord({
    required this.bookingId,
    required this.service,
    required this.date,
    required this.status,
    required this.amount,
  });

  final String bookingId;
  final String service;
  final DateTime date;
  final String status;
  final double amount;

  String get formattedAmount => '₹${amount.round()}';
}
