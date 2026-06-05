import 'dart:async';

import 'package:admin_panel/core/utils/customer_name_resolver.dart';
import 'package:admin_panel/features/bookings/models/booking_status.dart';
import 'package:admin_panel/features/dashboard/models/dashboard_data.dart';
import 'package:admin_panel/features/dashboard/models/dashboard_stats.dart';
import 'package:admin_panel/features/dashboard/models/recent_booking.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

class DashboardRepository {
  DashboardRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  static const String bookingsCollection = 'bookings';
  static const String usersCollection = 'users';
  static const String servicesCollection = 'services';
  static const String workersCollection = 'workers';

  static const int recentBookingsLimit = 8;

  CollectionReference<Map<String, dynamic>> get _bookings =>
      _firestore.collection(bookingsCollection);

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection(usersCollection);

  CollectionReference<Map<String, dynamic>> get _services =>
      _firestore.collection(servicesCollection);

  CollectionReference<Map<String, dynamic>> get _workers =>
      _firestore.collection(workersCollection);

  Stream<DashboardData>? _cachedStream;

  /// Live dashboard data — refreshes when any source collection changes.
  Stream<DashboardData> watchDashboard() {
    _cachedStream ??= _createDashboardStream();
    return _cachedStream!;
  }

  Stream<DashboardData> _createDashboardStream() {
    final controller = StreamController<DashboardData>();
    StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? bookingsSub;
    StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? usersSub;
    StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? servicesSub;
    StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? workersSub;

    Future<void> emit() async {
      try {
        final data = await _fetchDashboardData();
        if (!controller.isClosed) {
          controller.add(data);
        }
      } catch (error, stackTrace) {
        debugPrint('[DashboardRepository] Failed to build dashboard: $error');
        debugPrint('[DashboardRepository] $stackTrace');
        if (!controller.isClosed) {
          controller.addError(error);
        }
      }
    }

    controller.onListen = () {
      bookingsSub = _bookings.snapshots().listen((_) => emit());
      usersSub = _users.snapshots().listen((_) => emit());
      servicesSub = _services.snapshots().listen((_) => emit());
      workersSub = _workers.snapshots().listen((_) => emit());
      emit();
    };

    controller.onCancel = () async {
      await bookingsSub?.cancel();
      await usersSub?.cancel();
      await servicesSub?.cancel();
      await workersSub?.cancel();
    };

    return controller.stream;
  }

  Future<DashboardData> _fetchDashboardData() async {
    final results = await Future.wait([
      _bookings.get(),
      _users.get(),
      _services.get(),
      _workers.get(),
    ]);

    final bookingsSnap = results[0];
    final usersSnap = results[1];
    final servicesSnap = results[2];
    final workersSnap = results[3];

    debugPrint('[DashboardRepository] Firestore document counts:');
    debugPrint('  bookings ($bookingsCollection): ${bookingsSnap.docs.length}');
    debugPrint('  users ($usersCollection): ${usersSnap.docs.length}');
    debugPrint('  services ($servicesCollection): ${servicesSnap.docs.length}');
    debugPrint('  workers ($workersCollection): ${workersSnap.docs.length}');

    var pending = 0;
    var confirmed = 0;
    var workerAssigned = 0;
    var completed = 0;
    var cancelled = 0;

    final userNamesById = <String, String>{};
    for (final userDoc in usersSnap.docs) {
      userNamesById[userDoc.id] =
          CustomerNameResolver.nameFromUserDocument(userDoc.data());
    }

    final recentCandidates = <RecentBooking>[];

    for (final doc in bookingsSnap.docs) {
      final data = doc.data();
      final status = BookingStatus.fromFirestore(data['status'] as String?);

      switch (status) {
        case BookingStatus.pending:
          pending++;
        case BookingStatus.confirmed:
          confirmed++;
        case BookingStatus.workerAssigned:
          workerAssigned++;
        case BookingStatus.completed:
          completed++;
        case BookingStatus.cancelled:
          cancelled++;
        case BookingStatus.inProgress:
          break;
      }

      final userId = data['userId'] as String? ?? '';
      recentCandidates.add(
        RecentBooking(
          id: doc.id,
          customerName: CustomerNameResolver.fromBooking(
            bookingData: data,
            userDisplayName: userNamesById[userId] ?? '',
            bookingId: doc.id,
          ),
          service: data['serviceName'] as String? ?? '—',
          date: _resolveBookingDate(data),
          status: status,
        ),
      );
    }

    debugPrint('[DashboardRepository] Booking status breakdown:');
    debugPrint('  Pending: $pending');
    debugPrint('  Confirmed: $confirmed');
    debugPrint('  Worker Assigned: $workerAssigned');
    debugPrint('  Completed: $completed');
    debugPrint('  Cancelled: $cancelled');

    recentCandidates.sort((a, b) => b.date.compareTo(a.date));
    final recentBookings = recentCandidates.take(recentBookingsLimit).toList();

    final stats = DashboardStats(
      totalBookings: bookingsSnap.docs.length,
      pendingBookings: pending,
      confirmedBookings: confirmed,
      workerAssignedBookings: workerAssigned,
      completedBookings: completed,
      cancelledBookings: cancelled,
      totalCustomers: usersSnap.docs.length,
      totalServices: servicesSnap.docs.length,
      totalWorkers: workersSnap.docs.length,
    );

    return DashboardData(stats: stats, recentBookings: recentBookings);
  }

  DateTime _resolveBookingDate(Map<String, dynamic> data) {
    final createdAtRaw = data['createdAt'];
    if (createdAtRaw is Timestamp) {
      return createdAtRaw.toDate();
    }
    if (createdAtRaw is String) {
      final parsed = DateTime.tryParse(createdAtRaw);
      if (parsed != null) return parsed;
    }

    final scheduled = data['scheduledDate'] as String?;
    if (scheduled != null) {
      final parsedScheduled = DateTime.tryParse(scheduled);
      if (parsedScheduled != null) return parsedScheduled;
    }

    return DateTime.fromMillisecondsSinceEpoch(0);
  }
}
