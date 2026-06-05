import 'package:admin_panel/features/workers/models/worker_availability.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AppSettings {
  const AppSettings({
    required this.adminName,
    required this.adminEmail,
    required this.adminPhone,
    required this.profilePictureUrl,
    required this.companyName,
    required this.supportEmail,
    required this.supportPhone,
    required this.businessAddress,
    required this.allowSameDayBooking,
    required this.maxBookingsPerDay,
    required this.workingHoursStart,
    required this.workingHoursEnd,
    required this.defaultWorkerStatus,
    required this.newBookingNotifications,
    required this.bookingCancellationNotifications,
    required this.workerAssignmentNotifications,
    this.updatedAt,
  });

  final String adminName;
  final String adminEmail;
  final String adminPhone;
  final String profilePictureUrl;
  final String companyName;
  final String supportEmail;
  final String supportPhone;
  final String businessAddress;
  final bool allowSameDayBooking;
  final int maxBookingsPerDay;
  final String workingHoursStart;
  final String workingHoursEnd;
  final WorkerAvailability defaultWorkerStatus;
  final bool newBookingNotifications;
  final bool bookingCancellationNotifications;
  final bool workerAssignmentNotifications;
  final DateTime? updatedAt;

  static AppSettings defaults() {
    return const AppSettings(
      adminName: 'Admin User',
      adminEmail: 'admin@homeservicespro.com',
      adminPhone: '+1 800-555-0100',
      profilePictureUrl: '',
      companyName: 'Home Services Pro',
      supportEmail: 'support@homeservicespro.com',
      supportPhone: '+1 800-555-0199',
      businessAddress: '1200 Commerce Street, Suite 400, Austin, TX 78701',
      allowSameDayBooking: true,
      maxBookingsPerDay: 50,
      workingHoursStart: '09:00',
      workingHoursEnd: '18:00',
      defaultWorkerStatus: WorkerAvailability.available,
      newBookingNotifications: true,
      bookingCancellationNotifications: true,
      workerAssignmentNotifications: false,
    );
  }

  factory AppSettings.fromFirestore(Map<String, dynamic> data) {
    final defaults = AppSettings.defaults();

    return AppSettings(
      adminName: data['adminName'] as String? ?? defaults.adminName,
      adminEmail: data['adminEmail'] as String? ?? defaults.adminEmail,
      adminPhone: data['adminPhone'] as String? ?? defaults.adminPhone,
      profilePictureUrl:
          data['profilePictureUrl'] as String? ?? defaults.profilePictureUrl,
      companyName: data['companyName'] as String? ?? defaults.companyName,
      supportEmail: data['supportEmail'] as String? ??
          data['companyEmail'] as String? ??
          defaults.supportEmail,
      supportPhone: data['supportPhone'] as String? ?? defaults.supportPhone,
      businessAddress: data['businessAddress'] as String? ??
          data['companyAddress'] as String? ??
          defaults.businessAddress,
      allowSameDayBooking:
          data['allowSameDayBooking'] as bool? ?? defaults.allowSameDayBooking,
      maxBookingsPerDay: (data['maxBookingsPerDay'] as num?)?.toInt() ??
          defaults.maxBookingsPerDay,
      workingHoursStart: _readWorkingHoursStart(data) ?? defaults.workingHoursStart,
      workingHoursEnd: _readWorkingHoursEnd(data) ?? defaults.workingHoursEnd,
      defaultWorkerStatus: WorkerAvailability.fromFirestore(
        data['defaultWorkerStatus'] as String?,
      ),
      newBookingNotifications: data['newBookingNotifications'] as bool? ??
          data['notificationsEnabled'] as bool? ??
          defaults.newBookingNotifications,
      bookingCancellationNotifications:
          data['bookingCancellationNotifications'] as bool? ??
              defaults.bookingCancellationNotifications,
      workerAssignmentNotifications:
          data['workerAssignmentNotifications'] as bool? ??
              defaults.workerAssignmentNotifications,
      updatedAt: _parseTimestamp(data['updatedAt']),
    );
  }

  static String? _readWorkingHoursStart(Map<String, dynamic> data) {
    final direct = data['workingHoursStart'] as String?;
    if (direct != null && direct.trim().isNotEmpty) return direct.trim();
    final hours = data['workingHours'];
    if (hours is Map<String, dynamic>) {
      return hours['start'] as String?;
    }
    return data['businessHours'] as String?;
  }

  static String? _readWorkingHoursEnd(Map<String, dynamic> data) {
    final direct = data['workingHoursEnd'] as String?;
    if (direct != null && direct.trim().isNotEmpty) return direct.trim();
    final hours = data['workingHours'];
    if (hours is Map<String, dynamic>) {
      return hours['end'] as String?;
    }
    return null;
  }

  static DateTime? _parseTimestamp(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return null;
  }

  Map<String, dynamic> toFirestore() {
    return {
      'adminName': adminName,
      'adminEmail': adminEmail,
      'adminPhone': adminPhone,
      'profilePictureUrl': profilePictureUrl,
      'companyName': companyName,
      'supportEmail': supportEmail,
      'supportPhone': supportPhone,
      'businessAddress': businessAddress,
      'allowSameDayBooking': allowSameDayBooking,
      'maxBookingsPerDay': maxBookingsPerDay,
      'workingHoursStart': workingHoursStart,
      'workingHoursEnd': workingHoursEnd,
      'workingHours': {
        'start': workingHoursStart,
        'end': workingHoursEnd,
      },
      'defaultWorkerStatus': defaultWorkerStatus.firestoreValue,
      'newBookingNotifications': newBookingNotifications,
      'bookingCancellationNotifications': bookingCancellationNotifications,
      'workerAssignmentNotifications': workerAssignmentNotifications,
      'notificationsEnabled': newBookingNotifications ||
          bookingCancellationNotifications ||
          workerAssignmentNotifications,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  AppSettings copyWith({
    String? adminName,
    String? adminEmail,
    String? adminPhone,
    String? profilePictureUrl,
    String? companyName,
    String? supportEmail,
    String? supportPhone,
    String? businessAddress,
    bool? allowSameDayBooking,
    int? maxBookingsPerDay,
    String? workingHoursStart,
    String? workingHoursEnd,
    WorkerAvailability? defaultWorkerStatus,
    bool? newBookingNotifications,
    bool? bookingCancellationNotifications,
    bool? workerAssignmentNotifications,
    DateTime? updatedAt,
  }) {
    return AppSettings(
      adminName: adminName ?? this.adminName,
      adminEmail: adminEmail ?? this.adminEmail,
      adminPhone: adminPhone ?? this.adminPhone,
      profilePictureUrl: profilePictureUrl ?? this.profilePictureUrl,
      companyName: companyName ?? this.companyName,
      supportEmail: supportEmail ?? this.supportEmail,
      supportPhone: supportPhone ?? this.supportPhone,
      businessAddress: businessAddress ?? this.businessAddress,
      allowSameDayBooking: allowSameDayBooking ?? this.allowSameDayBooking,
      maxBookingsPerDay: maxBookingsPerDay ?? this.maxBookingsPerDay,
      workingHoursStart: workingHoursStart ?? this.workingHoursStart,
      workingHoursEnd: workingHoursEnd ?? this.workingHoursEnd,
      defaultWorkerStatus: defaultWorkerStatus ?? this.defaultWorkerStatus,
      newBookingNotifications:
          newBookingNotifications ?? this.newBookingNotifications,
      bookingCancellationNotifications: bookingCancellationNotifications ??
          this.bookingCancellationNotifications,
      workerAssignmentNotifications: workerAssignmentNotifications ??
          this.workerAssignmentNotifications,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
