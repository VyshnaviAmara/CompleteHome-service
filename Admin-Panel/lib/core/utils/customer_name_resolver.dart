import 'package:flutter/foundation.dart';

/// Resolves a display name for bookings from booking fields and [users] documents.
abstract final class CustomerNameResolver {
  /// Reads a display name from a Firestore `users/{userId}` document.
  static String nameFromUserDocument(Map<String, dynamic>? userData) {
    if (userData == null) return '';

    final profile = userData['profile'] as Map<String, dynamic>?;
    final fromProfile = (profile?['fullName'] as String?)?.trim();
    if (fromProfile != null && fromProfile.isNotEmpty) {
      return fromProfile;
    }

    final fromRoot = (userData['fullName'] as String?)?.trim() ??
        (userData['name'] as String?)?.trim() ??
        (userData['displayName'] as String?)?.trim();
    if (fromRoot != null && fromRoot.isNotEmpty) {
      return fromRoot;
    }

    return '';
  }

  /// Booking display name: booking.customerName → users profile → Unknown.
  static String fromBooking({
    required Map<String, dynamic> bookingData,
    required String userDisplayName,
    String? bookingId,
  }) {
    final storedName = (bookingData['customerName'] as String?)?.trim() ?? '';
    if (storedName.isNotEmpty) {
      return storedName;
    }

    final userId = (bookingData['userId'] as String?)?.trim() ?? '';

    if (userDisplayName.isNotEmpty) {
      debugPrint(
        '[CustomerNameResolver] Booking ${bookingId ?? "?"}: '
        'using users/$userId name "$userDisplayName" (customerName missing on booking)',
      );
      return userDisplayName;
    }

    if (userId.isEmpty) {
      debugPrint(
        '[CustomerNameResolver] Booking ${bookingId ?? "?"}: '
        'Unknown Customer — no customerName and no userId on booking document',
      );
    } else {
      debugPrint(
        '[CustomerNameResolver] Booking ${bookingId ?? "?"}: '
        'Unknown Customer — customerName missing and users/$userId has no name',
      );
    }

    return 'Unknown Customer';
  }
}
