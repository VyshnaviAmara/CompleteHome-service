import 'package:admin_panel/features/bookings/utils/booking_category_matcher.dart';
import 'package:admin_panel/features/workers/data/workers_catalog_data.dart';
import 'package:admin_panel/features/workers/models/worker.dart';
import 'package:admin_panel/features/workers/models/worker_availability.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

class WorkerRepository {
  WorkerRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  static const String collectionName = 'workers';

  CollectionReference<Map<String, dynamic>> get _collection =>
      _firestore.collection(collectionName);

  /// Adds any catalog workers that are not yet in Firestore.
  Future<void> ensureWorkersCatalogSeeded() async {
    try {
      final snapshot = await _collection.get();
      final existingIds = snapshot.docs.map((doc) => doc.id).toSet();
      final missing = WorkersCatalogData.allWorkers
          .where((worker) => !existingIds.contains(worker.id))
          .toList();

      if (missing.isEmpty) return;

      debugPrint('[WorkerRepository] Upserting ${missing.length} workers');

      final batch = _firestore.batch();
      for (final worker in missing) {
        batch.set(
          _collection.doc(worker.id),
          worker.toFirestoreMap(),
          SetOptions(merge: true),
        );
      }
      await batch.commit();
    } on FirebaseException catch (error) {
      debugPrint('[WorkerRepository] Seed failed: ${error.code}');
      rethrow;
    }
  }

  Future<List<Worker>> fetchWorkers() async {
    await ensureWorkersCatalogSeeded();
    return _fetchAllWorkers();
  }

  /// Available workers whose category matches the booking service category.
  Future<List<Worker>> fetchAssignableWorkers({
    required String? categoryId,
    required String serviceName,
    String? serviceCategory,
  }) async {
    await ensureWorkersCatalogSeeded();

    debugPrint(
      '[WorkerRepository] fetchAssignableWorkers — '
      'categoryId="$categoryId", serviceName="$serviceName", '
      'serviceCategory="$serviceCategory"',
    );

    final targetCategories = BookingCategoryMatcher.workerCategoriesForBooking(
      categoryId: categoryId,
      serviceName: serviceName,
      serviceCategory: serviceCategory,
    );

    final allWorkers = await _fetchAllWorkers();
    debugPrint('[WorkerRepository] Loaded ${allWorkers.length} workers from Firestore');

    final assignable = <Worker>[];

    for (final worker in allWorkers) {
      final isAvailable = worker.availability == WorkerAvailability.available;
      final categoryMatch = BookingCategoryMatcher.workerMatchesAnyCategory(
        worker.category,
        targetCategories,
      );

      debugPrint(
        '[WorkerRepository]   ${worker.fullName} | category="${worker.category}" | '
        '${worker.availability.label} → available=$isAvailable categoryMatch=$categoryMatch',
      );

      if (isAvailable && categoryMatch) {
        assignable.add(worker);
      }
    }

    assignable.sort((a, b) => a.fullName.compareTo(b.fullName));

    debugPrint(
      '[WorkerRepository] Filtered to ${assignable.length} assignable worker(s) '
      'for targets $targetCategories',
    );

    return assignable;
  }

  Future<List<Worker>> _fetchAllWorkers() async {
    try {
      final snapshot = await _collection.get();
      if (snapshot.docs.isNotEmpty) {
        return snapshot.docs.map(_documentToWorker).toList();
      }
    } on FirebaseException {
      rethrow;
    } catch (_) {
      // Fall through when Firestore is unreachable in local dev.
    }

    return List<Worker>.from(WorkersCatalogData.allWorkers);
  }

  Worker _documentToWorker(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    final category = (data['category'] as String?)?.trim() ??
        (data['skill'] as String?)?.trim() ??
        '';

    return Worker(
      id: doc.id,
      fullName: (data['name'] as String?)?.trim().isNotEmpty == true
          ? (data['name'] as String).trim()
          : (data['fullName'] as String? ?? '').trim(),
      phoneNumber: data['phoneNumber'] as String? ?? '',
      email: data['email'] as String? ?? '',
      category: category,
      experienceYears: (data['experienceYears'] as num?)?.toInt() ??
          (data['experience'] as num?)?.toInt() ??
          0,
      profileImageUrl: data['profileImageUrl'] as String? ?? '',
      availability: WorkerAvailability.fromFirestore(
        data['availabilityStatus'] as String? ?? data['availability'] as String?,
      ),
      rating: (data['rating'] as num?)?.toDouble() ?? 0,
      totalJobsCompleted: (data['totalJobsCompleted'] as num?)?.toInt() ?? 0,
      currentActiveJobs: (data['currentActiveJobs'] as num?)?.toInt() ?? 0,
    );
  }
}
