import 'package:admin_panel/features/customers/models/customer_booking_record.dart';
import 'package:admin_panel/features/customers/models/customer_status.dart';

class Customer {
  const Customer({
    required this.id,
    required this.fullName,
    required this.phoneNumber,
    required this.email,
    required this.address,
    required this.registrationDate,
    required this.status,
    required this.totalOrders,
    required this.completedOrders,
    required this.cancelledOrders,
    required this.lastBookingDate,
    required this.profileImageUrl,
    required this.bookingHistory,
  });

  final String id;
  final String fullName;
  final String phoneNumber;
  final String email;
  final String address;
  final DateTime registrationDate;
  final CustomerStatus status;
  final int totalOrders;
  final int completedOrders;
  final int cancelledOrders;
  final DateTime? lastBookingDate;
  final String profileImageUrl;
  final List<CustomerBookingRecord> bookingHistory;

  Customer copyWith({
    String? id,
    String? fullName,
    String? phoneNumber,
    String? email,
    String? address,
    DateTime? registrationDate,
    CustomerStatus? status,
    int? totalOrders,
    int? completedOrders,
    int? cancelledOrders,
    DateTime? lastBookingDate,
    String? profileImageUrl,
    List<CustomerBookingRecord>? bookingHistory,
  }) {
    return Customer(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      email: email ?? this.email,
      address: address ?? this.address,
      registrationDate: registrationDate ?? this.registrationDate,
      status: status ?? this.status,
      totalOrders: totalOrders ?? this.totalOrders,
      completedOrders: completedOrders ?? this.completedOrders,
      cancelledOrders: cancelledOrders ?? this.cancelledOrders,
      lastBookingDate: lastBookingDate ?? this.lastBookingDate,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      bookingHistory: bookingHistory ?? this.bookingHistory,
    );
  }
}
