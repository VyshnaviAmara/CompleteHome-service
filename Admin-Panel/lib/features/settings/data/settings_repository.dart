import 'dart:async';

import 'package:admin_panel/core/constants/app_constants.dart';
import 'package:admin_panel/features/settings/models/app_settings.dart';
import 'package:admin_panel/features/settings/models/system_info.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

class SettingsRepositoryException implements Exception {
  SettingsRepositoryException(this.message);

  final String message;

  @override
  String toString() => message;
}

class SettingsRepository {
  SettingsRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  static const String settingsCollection = 'settings';
  static const String adminSettingsDocId = 'admin_settings';
  static const String bookingsCollection = 'bookings';
  static const String usersCollection = 'users';
  static const String servicesCollection = 'services';
  static const String workersCollection = 'workers';

  DocumentReference<Map<String, dynamic>> get _adminSettingsDoc => _firestore
      .collection(settingsCollection)
      .doc(adminSettingsDocId);

  CollectionReference<Map<String, dynamic>> get _bookings =>
      _firestore.collection(bookingsCollection);

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection(usersCollection);

  CollectionReference<Map<String, dynamic>> get _services =>
      _firestore.collection(servicesCollection);

  CollectionReference<Map<String, dynamic>> get _workers =>
      _firestore.collection(workersCollection);

  Stream<AppSettings>? _cachedSettingsStream;
  Stream<SystemInfo>? _cachedSystemInfoStream;

  Stream<AppSettings> watchAdminSettings() {
    _cachedSettingsStream ??= _adminSettingsDoc.snapshots().map((snapshot) {
      if (!snapshot.exists || snapshot.data() == null) {
        return AppSettings.defaults();
      }
      return AppSettings.fromFirestore(snapshot.data()!);
    });
    return _cachedSettingsStream!;
  }

  Future<void> saveAdminSettings(AppSettings settings) async {
    try {
      await _adminSettingsDoc.set(
        settings.toFirestore(),
        SetOptions(merge: true),
      );
    } on FirebaseException catch (error) {
      throw SettingsRepositoryException(
        _messageForFirebaseError('save settings', error),
      );
    } catch (error) {
      throw SettingsRepositoryException('Failed to save settings: $error');
    }
  }

  Stream<SystemInfo> watchSystemInfo() {
    _cachedSystemInfoStream ??= _createSystemInfoStream();
    return _cachedSystemInfoStream!;
  }

  Stream<SystemInfo> _createSystemInfoStream() {
    final controller = StreamController<SystemInfo>();
    StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? bookingsSub;
    StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? usersSub;
    StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? servicesSub;
    StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? workersSub;

    Future<void> emit() async {
      try {
        final info = await _fetchSystemInfo();
        if (!controller.isClosed) {
          controller.add(info);
        }
      } catch (error, stackTrace) {
        debugPrint('[SettingsRepository] Failed to load system info: $error');
        debugPrint('[SettingsRepository] $stackTrace');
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

  Future<SystemInfo> _fetchSystemInfo() async {
    final results = await Future.wait([
      _bookings.get(),
      _users.get(),
      _services.get(),
      _workers.get(),
    ]);

    return SystemInfo(
      appName: AppConstants.appName,
      appVersion: AppConstants.appVersion,
      firebaseProjectId: Firebase.app().options.projectId,
      totalBookings: results[0].docs.length,
      totalCustomers: results[1].docs.length,
      totalServices: results[2].docs.length,
      totalWorkers: results[3].docs.length,
    );
  }

  String _messageForFirebaseError(String action, FirebaseException error) {
    if (error.code == 'permission-denied') {
      return 'Permission denied. Check Firestore security rules for settings.';
    }
    return 'Failed to $action: ${error.message ?? error.code}';
  }
}
