import 'package:admin_panel/features/bookings/models/booking_status.dart';

class Booking {
  const Booking({
    required this.id,
    required this.userId,
    required this.customerName,
    required this.customerPhone,
    required this.customerAddress,
    required this.serviceName,
    this.categoryId,
    this.serviceCategory,
    required this.bookingDate,
    required this.bookingTime,
    required this.status,
    required this.price,
    required this.createdAt,
    this.workerId,
    this.workerName,
    this.workerExperience,
    this.workerRating,
    this.workerProfileImage,
    this.workerPhone,
    this.workerSpecialization,
    this.assignedWorker,
  });

  final String id;
  final String userId;
  final String customerName;
  final String customerPhone;
  final String customerAddress;
  final String serviceName;
  final String? categoryId;
  final String? serviceCategory;
  final DateTime bookingDate;
  final String bookingTime;
  final BookingStatus status;
  final double price;
  final DateTime createdAt;
  final String? workerId;
  final String? workerName;
  final String? workerExperience;
  final double? workerRating;
  final String? workerProfileImage;
  final String? workerPhone;
  final String? workerSpecialization;
  final String? assignedWorker;

  bool get hasWorkerAssigned =>
      (workerId != null && workerId!.isNotEmpty) ||
      (workerName != null && workerName!.isNotEmpty) ||
      (assignedWorker != null && assignedWorker!.isNotEmpty);

  /// Label for the bookings table Worker column.
  String get workerTableLabel {
    if (!hasWorkerAssigned) return 'Not Assigned';
    return workerName ?? assignedWorker ?? 'Assigned';
  }

  String get formattedPrice => '₹${price.round()}';

  Booking copyWith({
    String? id,
    String? userId,
    String? customerName,
    String? customerPhone,
    String? customerAddress,
    String? serviceName,
    String? categoryId,
    String? serviceCategory,
    DateTime? bookingDate,
    String? bookingTime,
    BookingStatus? status,
    double? price,
    DateTime? createdAt,
    String? workerId,
    String? workerName,
    String? workerExperience,
    double? workerRating,
    String? workerProfileImage,
    String? workerPhone,
    String? workerSpecialization,
    String? assignedWorker,
    bool clearWorker = false,
  }) {
    return Booking(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      customerName: customerName ?? this.customerName,
      customerPhone: customerPhone ?? this.customerPhone,
      customerAddress: customerAddress ?? this.customerAddress,
      serviceName: serviceName ?? this.serviceName,
      categoryId: categoryId ?? this.categoryId,
      serviceCategory: serviceCategory ?? this.serviceCategory,
      bookingDate: bookingDate ?? this.bookingDate,
      bookingTime: bookingTime ?? this.bookingTime,
      status: status ?? this.status,
      price: price ?? this.price,
      createdAt: createdAt ?? this.createdAt,
      workerId: clearWorker ? null : (workerId ?? this.workerId),
      workerName: clearWorker ? null : (workerName ?? this.workerName),
      workerExperience:
          clearWorker ? null : (workerExperience ?? this.workerExperience),
      workerRating: clearWorker ? null : (workerRating ?? this.workerRating),
      workerProfileImage: clearWorker
          ? null
          : (workerProfileImage ?? this.workerProfileImage),
      workerPhone: clearWorker ? null : (workerPhone ?? this.workerPhone),
      workerSpecialization: clearWorker
          ? null
          : (workerSpecialization ?? this.workerSpecialization),
      assignedWorker:
          clearWorker ? null : (assignedWorker ?? this.assignedWorker),
    );
  }
}
