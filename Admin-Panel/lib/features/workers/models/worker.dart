import 'package:admin_panel/features/workers/models/worker_availability.dart';

class Worker {
  const Worker({
    required this.id,
    required this.fullName,
    required this.phoneNumber,
    required this.email,
    required this.category,
    required this.experienceYears,
    required this.profileImageUrl,
    required this.availability,
    required this.rating,
    required this.totalJobsCompleted,
    required this.currentActiveJobs,
    String? skill,
  }) : skill = skill ?? category;

  final String id;
  final String fullName;
  final String phoneNumber;
  final String email;
  final String category;
  final String skill;
  final int experienceYears;
  final String profileImageUrl;
  final WorkerAvailability availability;
  final double rating;
  final int totalJobsCompleted;
  final int currentActiveJobs;

  String get dropdownLabel =>
      '$fullName | $category | ${availability.label}';

  Worker copyWith({
    String? id,
    String? fullName,
    String? phoneNumber,
    String? email,
    String? category,
    String? skill,
    int? experienceYears,
    String? profileImageUrl,
    WorkerAvailability? availability,
    double? rating,
    int? totalJobsCompleted,
    int? currentActiveJobs,
  }) {
    final nextCategory = category ?? this.category;
    return Worker(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      email: email ?? this.email,
      category: nextCategory,
      skill: skill ?? nextCategory,
      experienceYears: experienceYears ?? this.experienceYears,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      availability: availability ?? this.availability,
      rating: rating ?? this.rating,
      totalJobsCompleted: totalJobsCompleted ?? this.totalJobsCompleted,
      currentActiveJobs: currentActiveJobs ?? this.currentActiveJobs,
    );
  }

  Map<String, dynamic> toFirestoreMap() {
    return {
      'workerId': id,
      'name': fullName,
      'fullName': fullName,
      'category': category,
      'skill': category,
      'phoneNumber': phoneNumber,
      'email': email,
      'experience': experienceYears,
      'experienceYears': experienceYears,
      'profileImageUrl': profileImageUrl,
      'availabilityStatus': availability.firestoreValue,
      'availability': availability.firestoreValue,
      'rating': rating,
      'totalJobsCompleted': totalJobsCompleted,
      'currentActiveJobs': currentActiveJobs,
    };
  }

  /// Snapshot fields stored on the booking document for list UI and offline display.
  Map<String, dynamic> toBookingAssignmentMap() {
    return {
      'workerId': id,
      'workerName': fullName,
      'workerCategory': category,
      'workerExperience': '$experienceYears years',
      'workerRating': rating,
      'workerProfileImage': profileImageUrl,
      'workerPhone': phoneNumber,
      'workerSpecialization': category,
      'assignedWorker': fullName,
    };
  }
}
