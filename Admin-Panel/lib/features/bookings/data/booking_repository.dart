import 'package:admin_panel/core/utils/customer_name_resolver.dart';
import 'package:admin_panel/features/bookings/models/booking.dart';
import 'package:admin_panel/features/bookings/models/booking_status.dart';
import 'package:admin_panel/features/workers/models/worker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

class BookingRepository {
  BookingRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  static const String bookingsCollection = 'bookings';
  static const String usersCollection = 'users';
  static const String workersCollection = 'workers';

  CollectionReference<Map<String, dynamic>> get _bookings =>
      _firestore.collection(bookingsCollection);

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection(usersCollection);

  CollectionReference<Map<String, dynamic>> get _workers =>
      _firestore.collection(workersCollection);

  void logDebugConfiguration() {
    debugPrint('[BookingRepository] Project ID: ${Firebase.app().options.projectId}');
    debugPrint('[BookingRepository] Collection: $bookingsCollection');
  }

  /// One-shot probe for debugging (see console when opening Bookings page).
  Future<void> debugProbeBookings() async {
    logDebugConfiguration();
    try {
      final snapshot = await _bookings.get();
      debugPrint('[BookingRepository] Documents fetched: ${snapshot.docs.length}');
      if (snapshot.docs.isNotEmpty) {
        final first = snapshot.docs.first;
        debugPrint('[BookingRepository] First document ID: ${first.id}');
        debugPrint('[BookingRepository] First document: ${first.data()}');
      }
      final mapped = await _mapSnapshot(snapshot);
      debugPrint('[BookingRepository] Bookings after mapping: ${mapped.length}');
      if (mapped.isNotEmpty) {
        final firstBooking = mapped.first;
        debugPrint(
          '[BookingRepository] First mapped booking: id=${firstBooking.id}, '
          'customer=${firstBooking.customerName}, service=${firstBooking.serviceName}, '
          'status=${firstBooking.status.label}',
        );
      }
    } on FirebaseException catch (error) {
      debugPrint(
        '[BookingRepository] Firestore query failed: ${error.code} — ${error.message}',
      );
      rethrow;
    } catch (error, stackTrace) {
      debugPrint('[BookingRepository] debugProbeBookings failed: $error');
      debugPrint('[BookingRepository] $stackTrace');
      rethrow;
    }
  }

  /// Cached stream instance — create once per [BookingRepository] and reuse in UI.
  Stream<List<Booking>>? _cachedBookingsStream;

  Stream<List<Booking>> watchBookings() {
    _cachedBookingsStream ??= _createBookingsStream();
    return _cachedBookingsStream!;
  }

  Stream<List<Booking>> _createBookingsStream() {
    logDebugConfiguration();

    return _bookings.snapshots().asyncMap((snapshot) async {
      debugPrint('[BookingRepository] Snapshot docs: ${snapshot.docs.length}');

      try {
        final mapped = await _mapSnapshot(snapshot);
        for (final booking in mapped) {
          if (booking.hasWorkerAssigned) {
            debugPrint(
              '[BookingRepository] Booking ${booking.id} worker: '
              'id=${booking.workerId}, name=${booking.workerName}',
            );
          }
        }
        return mapped;
      } catch (error, stackTrace) {
        debugPrint('[BookingRepository] Mapping failed: $error');
        debugPrint('[BookingRepository] $stackTrace');
        rethrow;
      }
    });
  }

  Future<Booking?> fetchBookingById(String bookingId) async {
    try {
      final doc = await _bookings.doc(bookingId).get();
      if (!doc.exists) return null;

      final userId = doc.data()?['userId'] as String?;
      final users = userId != null && userId.isNotEmpty
          ? await _fetchUsers({userId})
          : <String, _UserInfo>{};

      return _documentToBooking(doc, users);
    } on FirebaseException catch (error) {
      throw BookingRepositoryException(
        _messageForFirebaseError('load booking', error),
      );
    } catch (error) {
      throw BookingRepositoryException('Failed to load booking: $error');
    }
  }

  Future<List<Booking>> fetchBookings() async {
    try {
      final snapshot = await _bookings.get();
      return _mapSnapshot(snapshot);
    } on FirebaseException catch (error) {
      throw BookingRepositoryException(
        _messageForFirebaseError('load bookings', error),
      );
    } catch (error) {
      throw BookingRepositoryException('Failed to load bookings: $error');
    }
  }

  Future<void> updateStatus(String bookingId, BookingStatus status) async {
    try {
      await _bookings.doc(bookingId).update({
        'status': status.firestoreValue,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseException catch (error) {
      throw BookingRepositoryException(
        _messageForFirebaseError('update booking status', error),
      );
    } catch (error) {
      throw BookingRepositoryException(
        'Failed to update booking status: $error',
      );
    }
  }

  Future<void> assignWorker(String bookingId, Worker worker) async {
    final bookingRef = _bookings.doc(bookingId);
    final workerRef = _workers.doc(worker.id);

    try {
      final beforeSnap = await bookingRef.get();
      debugPrint(
        '[BookingRepository] BEFORE assignWorker — bookingId=$bookingId',
      );
      debugPrint(
        '[BookingRepository] Before document exists=${beforeSnap.exists}',
      );
      if (beforeSnap.exists) {
        debugPrint('[BookingRepository] Before data: ${beforeSnap.data()}');
      }

      final assignmentFields = worker.toBookingAssignmentMap();
      debugPrint(
        '[BookingRepository] Writing to bookings/$bookingId: $assignmentFields',
      );
      debugPrint(
        '[BookingRepository] Upserting workers/${worker.id} for customer lookup',
      );

      await workerRef.set(worker.toFirestoreMap(), SetOptions(merge: true));
      await bookingRef.update({
        ...assignmentFields,
        'status': BookingStatus.workerAssigned.firestoreValue,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      final afterSnap = await bookingRef.get();
      debugPrint(
        '[BookingRepository] AFTER assignWorker — bookingId=$bookingId',
      );
      debugPrint(
        '[BookingRepository] After document exists=${afterSnap.exists}',
      );
      if (afterSnap.exists) {
        final after = afterSnap.data()!;
        debugPrint('[BookingRepository] After data: $after');
        debugPrint(
          '[BookingRepository] Verified worker fields on booking: '
          'workerId=${after['workerId']}, '
          'workerName=${after['workerName']}, '
          'workerExperience=${after['workerExperience']}, '
          'workerRating=${after['workerRating']}, '
          'status=${after['status']}',
        );
      }
    } on FirebaseException catch (error) {
      debugPrint(
        '[BookingRepository] assignWorker Firestore error: ${error.code} — ${error.message}',
      );
      throw BookingRepositoryException(
        _messageForFirebaseError('assign worker', error),
      );
    } catch (error) {
      debugPrint('[BookingRepository] assignWorker failed: $error');
      throw BookingRepositoryException(
        'Failed to assign worker: $error',
      );
    }
  }

  Future<List<Booking>> _mapSnapshot(
    QuerySnapshot<Map<String, dynamic>> snapshot,
  ) async {
    final userIds = <String>{};
    for (final doc in snapshot.docs) {
      final userId = doc.data()['userId'] as String?;
      if (userId != null && userId.isNotEmpty) {
        userIds.add(userId);
      }
    }

    final users = await _fetchUsers(userIds);

    final bookings = <Booking>[];
    for (final doc in snapshot.docs) {
      try {
        bookings.add(_documentToBooking(doc, users));
      } catch (error, stackTrace) {
        debugPrint(
          '[BookingRepository] Failed to map booking ${doc.id}: $error',
        );
        debugPrint('[BookingRepository] Raw data: ${doc.data()}');
        debugPrint('[BookingRepository] $stackTrace');
        rethrow;
      }
    }
    bookings.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return bookings;
  }

  Future<Map<String, _UserInfo>> _fetchUsers(Set<String> userIds) async {
    if (userIds.isEmpty) return {};

    final results = await Future.wait(
      userIds.map((id) async {
        try {
          final doc = await _users.doc(id).get();
          if (!doc.exists) return MapEntry(id, const _UserInfo());
          return MapEntry(id, _UserInfo.fromFirestore(doc.data()!));
        } catch (_) {
          return MapEntry(id, const _UserInfo());
        }
      }),
    );

    return Map.fromEntries(results);
  }

  Booking _documentToBooking(
    DocumentSnapshot<Map<String, dynamic>> doc,
    Map<String, _UserInfo> users,
  ) {
    final data = doc.data();
    if (data == null) {
      throw BookingRepositoryException('Booking ${doc.id} has no data.');
    }
    final userId = data['userId'] as String? ?? '';
    final user = users[userId] ?? const _UserInfo();

    final address = data['address'] as String? ?? '';
    final city = data['city'] as String? ?? '';
    final pincode = data['pincode'] as String? ?? '';
    final addressParts = [
      address,
      if (city.isNotEmpty) city,
      if (pincode.isNotEmpty) pincode,
    ].where((part) => part.trim().isNotEmpty).join(', ');

    final scheduledDate = data['scheduledDate'] as String? ?? '';
    final bookingDate = DateTime.tryParse(scheduledDate) ??
        DateTime.fromMillisecondsSinceEpoch(0);

    final createdAtRaw = data['createdAt'];
    DateTime createdAt;
    if (createdAtRaw is Timestamp) {
      createdAt = createdAtRaw.toDate();
    } else if (createdAtRaw is String) {
      createdAt = DateTime.tryParse(createdAtRaw) ?? DateTime.now();
    } else {
      createdAt = DateTime.now();
    }

    final storedPhone = (data['phoneNumber'] as String?)?.trim() ?? '';

    final customerName = CustomerNameResolver.fromBooking(
      bookingData: data,
      userDisplayName: user.fullName,
      bookingId: doc.id,
    );
    final customerPhone = storedPhone.isNotEmpty
        ? storedPhone
        : (user.phoneNumber.isNotEmpty ? user.phoneNumber : '—');

    return Booking(
      id: doc.id,
      userId: userId,
      customerName: customerName,
      customerPhone: customerPhone,
      customerAddress: addressParts.isNotEmpty ? addressParts : '—',
      serviceName: data['serviceName'] as String? ?? '—',
      categoryId: data['categoryId'] as String?,
      serviceCategory: (data['category'] as String?)?.trim().isNotEmpty == true
          ? (data['category'] as String).trim()
          : (data['serviceCategory'] as String?)?.trim(),
      bookingDate: bookingDate,
      bookingTime: data['timeSlot'] as String? ?? '—',
      status: BookingStatus.fromFirestore(data['status'] as String?),
      price: (data['estimatedPrice'] as num?)?.toDouble() ?? 0,
      createdAt: createdAt,
      workerId: data['workerId'] as String?,
      workerName: _resolveWorkerName(data),
      workerExperience: data['workerExperience'] as String?,
      workerRating: (data['workerRating'] as num?)?.toDouble(),
      workerProfileImage: data['workerProfileImage'] as String?,
      workerPhone: data['workerPhone'] as String?,
      workerSpecialization: data['workerSpecialization'] as String?,
      assignedWorker: data['assignedWorker'] as String?,
    );
  }

  String? _resolveWorkerName(Map<String, dynamic> data) {
    final name = (data['workerName'] as String?)?.trim();
    if (name != null && name.isNotEmpty) return name;
    final legacy = (data['assignedWorker'] as String?)?.trim();
    if (legacy != null && legacy.isNotEmpty) return legacy;
    return null;
  }

  String _messageForFirebaseError(String action, FirebaseException error) {
    if (error.code == 'permission-denied') {
      return 'Failed to $action: permission denied. Update Firestore rules to '
          'allow access to the "$bookingsCollection" and "$usersCollection" collections.';
    }

    return 'Failed to $action: ${error.message ?? error.code}';
  }
}

class _UserInfo {
  const _UserInfo({
    this.fullName = '',
    this.phoneNumber = '',
  });

  factory _UserInfo.fromFirestore(Map<String, dynamic> data) {
    return _UserInfo(
      fullName: CustomerNameResolver.nameFromUserDocument(data),
      phoneNumber: (data['phoneNumber'] as String?)?.trim() ?? '',
    );
  }

  final String fullName;
  final String phoneNumber;
}

class BookingRepositoryException implements Exception {
  BookingRepositoryException(this.message);

  final String message;

  @override
  String toString() => message;
}
