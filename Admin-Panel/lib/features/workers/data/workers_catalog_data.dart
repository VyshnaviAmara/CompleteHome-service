import 'package:admin_panel/features/workers/models/worker.dart';
import 'package:admin_panel/features/workers/models/worker_availability.dart';

/// Canonical worker catalog seeded to Firestore when the collection is empty.
abstract final class WorkersCatalogData {
  static const List<String> categories = [
    'Cleaning',
    'Plumbing',
    'Electrical',
    'HVAC / AC Repair',
    'Painting',
    'Pest Control',
    'Pet Walking',
    'Appliance Repair',
  ];

  static final List<Worker> allWorkers = [
    // Cleaning
    _w(
      id: 'WRK-CLEAN-01',
      name: 'Rajesh Kumar',
      category: 'Cleaning',
      years: 5,
      rating: 4.8,
      phone: '+91 98765 10001',
      availability: WorkerAvailability.available,
    ),
    _w(
      id: 'WRK-CLEAN-02',
      name: 'Priya Sharma',
      category: 'Cleaning',
      years: 4,
      rating: 4.7,
      phone: '+91 98765 10002',
      availability: WorkerAvailability.available,
    ),
    _w(
      id: 'WRK-CLEAN-03',
      name: 'Anita Desai',
      category: 'Cleaning',
      years: 6,
      rating: 4.6,
      phone: '+91 98765 10003',
      availability: WorkerAvailability.busy,
    ),
    // Plumbing
    _w(
      id: 'WRK-PLUMB-01',
      name: 'Suresh Patel',
      category: 'Plumbing',
      years: 8,
      rating: 4.9,
      phone: '+91 98765 20001',
      availability: WorkerAvailability.available,
    ),
    _w(
      id: 'WRK-PLUMB-02',
      name: 'Vikram Singh',
      category: 'Plumbing',
      years: 6,
      rating: 4.5,
      phone: '+91 98765 20002',
      availability: WorkerAvailability.available,
    ),
    _w(
      id: 'WRK-PLUMB-03',
      name: 'Ramesh Nair',
      category: 'Plumbing',
      years: 10,
      rating: 4.8,
      phone: '+91 98765 20003',
      availability: WorkerAvailability.onLeave,
    ),
    // Electrical
    _w(
      id: 'WRK-ELEC-01',
      name: 'Kiran Mehta',
      category: 'Electrical',
      years: 7,
      rating: 4.7,
      phone: '+91 98765 30001',
      availability: WorkerAvailability.available,
    ),
    _w(
      id: 'WRK-ELEC-02',
      name: 'Arjun Reddy',
      category: 'Electrical',
      years: 5,
      rating: 4.6,
      phone: '+91 98765 30002',
      availability: WorkerAvailability.available,
    ),
    _w(
      id: 'WRK-ELEC-03',
      name: 'Deepak Joshi',
      category: 'Electrical',
      years: 9,
      rating: 4.9,
      phone: '+91 98765 30003',
      availability: WorkerAvailability.busy,
    ),
    // HVAC / AC Repair
    _w(
      id: 'WRK-HVAC-01',
      name: 'Anil Verma',
      category: 'HVAC / AC Repair',
      years: 7,
      rating: 4.8,
      phone: '+91 98765 40001',
      availability: WorkerAvailability.available,
    ),
    _w(
      id: 'WRK-HVAC-02',
      name: 'Manoj Gupta',
      category: 'HVAC / AC Repair',
      years: 6,
      rating: 4.5,
      phone: '+91 98765 40002',
      availability: WorkerAvailability.available,
    ),
    _w(
      id: 'WRK-HVAC-03',
      name: 'Sanjay Rao',
      category: 'HVAC / AC Repair',
      years: 8,
      rating: 4.7,
      phone: '+91 98765 40003',
      availability: WorkerAvailability.onLeave,
    ),
    // Painting
    _w(
      id: 'WRK-PAINT-01',
      name: 'Ravi Sharma',
      category: 'Painting',
      years: 10,
      rating: 4.9,
      phone: '+91 98765 50001',
      availability: WorkerAvailability.available,
    ),
    _w(
      id: 'WRK-PAINT-02',
      name: 'Nitin Bose',
      category: 'Painting',
      years: 5,
      rating: 4.4,
      phone: '+91 98765 50002',
      availability: WorkerAvailability.busy,
    ),
    // Pest Control
    _w(
      id: 'WRK-PEST-01',
      name: 'Harish Iyer',
      category: 'Pest Control',
      years: 5,
      rating: 4.6,
      phone: '+91 98765 60001',
      availability: WorkerAvailability.available,
    ),
    _w(
      id: 'WRK-PEST-02',
      name: 'Gopal Das',
      category: 'Pest Control',
      years: 4,
      rating: 4.5,
      phone: '+91 98765 60002',
      availability: WorkerAvailability.available,
    ),
    // Pet Walking
    _w(
      id: 'WRK-PET-01',
      name: 'Meera Krishnan',
      category: 'Pet Walking',
      years: 3,
      rating: 4.9,
      phone: '+91 98765 70001',
      availability: WorkerAvailability.available,
    ),
    _w(
      id: 'WRK-PET-02',
      name: 'Rohan Kapoor',
      category: 'Pet Walking',
      years: 2,
      rating: 4.7,
      phone: '+91 98765 70002',
      availability: WorkerAvailability.available,
    ),
    _w(
      id: 'WRK-PET-03',
      name: 'Sneha Pillai',
      category: 'Pet Walking',
      years: 4,
      rating: 4.8,
      phone: '+91 98765 70003',
      availability: WorkerAvailability.busy,
    ),
    // Appliance Repair
    _w(
      id: 'WRK-APPL-01',
      name: 'Imran Khan',
      category: 'Appliance Repair',
      years: 6,
      rating: 4.7,
      phone: '+91 98765 80001',
      availability: WorkerAvailability.available,
    ),
    _w(
      id: 'WRK-APPL-02',
      name: 'Farhan Ali',
      category: 'Appliance Repair',
      years: 5,
      rating: 4.6,
      phone: '+91 98765 80002',
      availability: WorkerAvailability.available,
    ),
    _w(
      id: 'WRK-APPL-03',
      name: 'Yusuf Malik',
      category: 'Appliance Repair',
      years: 8,
      rating: 4.8,
      phone: '+91 98765 80003',
      availability: WorkerAvailability.onLeave,
    ),
  ];

  static Worker _w({
    required String id,
    required String name,
    required String category,
    required int years,
    required double rating,
    required String phone,
    required WorkerAvailability availability,
  }) {
    final slug = name.toLowerCase().replaceAll(' ', '');
    return Worker(
      id: id,
      fullName: name,
      phoneNumber: phone,
      email: '$slug@homeservices.com',
      category: category,
      skill: category,
      experienceYears: years,
      profileImageUrl: 'https://picsum.photos/seed/$id/200/200',
      availability: availability,
      rating: rating,
      totalJobsCompleted: years * 12,
      currentActiveJobs: availability == WorkerAvailability.busy ? 2 : 0,
    );
  }
}
