import 'dart:async';

import 'package:admin_panel/features/bookings/models/booking_status.dart';
import 'package:admin_panel/features/customers/models/customer.dart';
import 'package:admin_panel/features/customers/models/customer_booking_record.dart';
import 'package:admin_panel/features/customers/models/customer_status.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class CustomerRepository {
  CustomerRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  static const String usersCollection = 'users';
  static const String bookingsCollection = 'bookings';

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection(usersCollection);

  CollectionReference<Map<String, dynamic>> get _bookings =>
      _firestore.collection(bookingsCollection);

  Stream<List<Customer>> watchCustomers() {
    return Stream.multi((multi) {
      StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? usersSub;
      StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? bookingsSub;

      Future<void> publish() async {
        try {
          final usersSnap = await _users.get();
          final bookingsSnap = await _bookings.get();
          if (!multi.isClosed) {
            multi.add(_mapCustomers(usersSnap, bookingsSnap));
          }
        } on FirebaseException catch (error) {
          if (!multi.isClosed) {
            multi.addError(
              CustomerRepositoryException(
                _messageForFirebaseError('load customers', error),
              ),
            );
          }
        } catch (error) {
          if (!multi.isClosed) {
            multi.addError(
              CustomerRepositoryException('Failed to load customers: $error'),
            );
          }
        }
      }

      usersSub = _users.snapshots().listen((_) => publish());
      bookingsSub = _bookings.snapshots().listen((_) => publish());
      publish();

      multi.onCancel = () async {
        await usersSub?.cancel();
        await bookingsSub?.cancel();
      };
    });
  }

  Future<void> updateCustomerStatus(
    String userId,
    CustomerStatus status,
  ) async {
    try {
      await _users.doc(userId).update({
        'adminBlocked': status == CustomerStatus.blocked,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseException catch (error) {
      throw CustomerRepositoryException(
        _messageForFirebaseError('update customer status', error),
      );
    } catch (error) {
      throw CustomerRepositoryException(
        'Failed to update customer status: $error',
      );
    }
  }

  List<Customer> _mapCustomers(
    QuerySnapshot<Map<String, dynamic>> usersSnapshot,
    QuerySnapshot<Map<String, dynamic>> bookingsSnapshot,
  ) {
    final bookingsByUser = <String, List<QueryDocumentSnapshot<Map<String, dynamic>>>>{};

    for (final bookingDoc in bookingsSnapshot.docs) {
      final userId = bookingDoc.data()['userId'] as String?;
      if (userId == null || userId.isEmpty) continue;
      bookingsByUser.putIfAbsent(userId, () => []).add(bookingDoc);
    }

    final customers = usersSnapshot.docs
        .map((userDoc) => _documentToCustomer(
              userDoc,
              bookingsByUser[userDoc.id] ?? const [],
            ))
        .toList();

    customers.sort((a, b) => b.registrationDate.compareTo(a.registrationDate));
    return customers;
  }

  Customer _documentToCustomer(
    QueryDocumentSnapshot<Map<String, dynamic>> userDoc,
    List<QueryDocumentSnapshot<Map<String, dynamic>>> userBookings,
  ) {
    final data = userDoc.data();
    final profile = data['profile'] as Map<String, dynamic>?;

    final fullName = (profile?['fullName'] as String?)?.trim() ?? '';
    final address = (profile?['address'] as String?)?.trim() ?? '';
    final city = (profile?['city'] as String?)?.trim() ?? '';
    final pincode = (profile?['pincode'] as String?)?.trim() ?? '';
    final addressParts = [
      address,
      if (city.isNotEmpty) city,
      if (pincode.isNotEmpty) pincode,
    ].where((part) => part.isNotEmpty).join(', ');

    final phoneNumber = (data['phoneNumber'] as String?)?.trim() ?? '';
    final email = _resolveEmail(data, userBookings);

    final registrationDate = _parseDateTime(data['createdAt']) ?? DateTime.now();

    final bookingHistory = userBookings
        .map(_bookingToRecord)
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));

    var completedOrders = 0;
    var cancelledOrders = 0;
    DateTime? lastBookingDate;

    for (final record in bookingHistory) {
      final status = record.status.toLowerCase();
      if (status == 'completed') completedOrders++;
      if (status == 'cancelled') cancelledOrders++;
    }

    if (bookingHistory.isNotEmpty) {
      lastBookingDate = bookingHistory.first.date;
    }

    final displayName = fullName.isNotEmpty
        ? fullName
        : _fallbackNameFromBookings(userBookings);

    return Customer(
      id: userDoc.id,
      fullName: displayName.isNotEmpty ? displayName : 'Unknown Customer',
      phoneNumber: phoneNumber.isNotEmpty ? phoneNumber : '—',
      email: email,
      address: addressParts.isNotEmpty ? addressParts : '—',
      registrationDate: registrationDate,
      status: _parseCustomerStatus(data),
      totalOrders: userBookings.length,
      completedOrders: completedOrders,
      cancelledOrders: cancelledOrders,
      lastBookingDate: lastBookingDate,
      profileImageUrl: (data['profileImageUrl'] as String?)?.trim() ?? '',
      bookingHistory: bookingHistory,
    );
  }

  String _resolveEmail(
    Map<String, dynamic> userData,
    List<QueryDocumentSnapshot<Map<String, dynamic>>> userBookings,
  ) {
    final fromUser = (userData['email'] as String?)?.trim();
    if (fromUser != null && fromUser.isNotEmpty) return fromUser;

    final sorted = List<QueryDocumentSnapshot<Map<String, dynamic>>>.from(
      userBookings,
    )..sort((a, b) {
        final aDate = _bookingSortDate(a.data());
        final bDate = _bookingSortDate(b.data());
        return bDate.compareTo(aDate);
      });

    for (final booking in sorted) {
      final fromBooking = (booking.data()['email'] as String?)?.trim();
      if (fromBooking != null && fromBooking.isNotEmpty) return fromBooking;
    }

    return '—';
  }

  String _fallbackNameFromBookings(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> userBookings,
  ) {
    for (final booking in userBookings) {
      final name = (booking.data()['customerName'] as String?)?.trim();
      if (name != null && name.isNotEmpty) return name;
    }
    return '';
  }

  CustomerBookingRecord _bookingToRecord(
    QueryDocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data();
    final status = BookingStatus.fromFirestore(data['status'] as String?);

    return CustomerBookingRecord(
      bookingId: doc.id,
      service: data['serviceName'] as String? ?? '—',
      date: _bookingSortDate(data),
      status: status.label,
      amount: (data['estimatedPrice'] as num?)?.toDouble() ?? 0,
    );
  }

  DateTime _bookingSortDate(Map<String, dynamic> data) {
    final scheduled = data['scheduledDate'] as String?;
    final parsedScheduled = scheduled != null ? DateTime.tryParse(scheduled) : null;
    if (parsedScheduled != null) return parsedScheduled;

    return _parseDateTime(data['createdAt']) ?? DateTime.fromMillisecondsSinceEpoch(0);
  }

  DateTime? _parseDateTime(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is String) return DateTime.tryParse(value);
    return null;
  }

  CustomerStatus _parseCustomerStatus(Map<String, dynamic> data) {
    if (data['adminBlocked'] == true) return CustomerStatus.blocked;
    final status = data['customerStatus'] as String?;
    if (status == 'blocked') return CustomerStatus.blocked;
    return CustomerStatus.active;
  }

  String _messageForFirebaseError(String action, FirebaseException error) {
    if (error.code == 'permission-denied') {
      return 'Failed to $action: permission denied. Update Firestore rules to '
          'allow access to the "$usersCollection" and "$bookingsCollection" collections.';
    }

    return 'Failed to $action: ${error.message ?? error.code}';
  }
}

class CustomerRepositoryException implements Exception {
  CustomerRepositoryException(this.message);

  final String message;

  @override
  String toString() => message;
}
