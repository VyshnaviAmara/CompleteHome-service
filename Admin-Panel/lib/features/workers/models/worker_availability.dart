enum WorkerAvailability {
  available('Available'),
  busy('Busy'),
  onLeave('On Leave');

  const WorkerAvailability(this.label);

  final String label;

  String get firestoreValue => name;

  /// Firestore field: [availabilityStatus] or legacy [availability].
  static WorkerAvailability fromFirestore(String? value) {
    final normalized = value?.trim().toLowerCase();
    return switch (normalized) {
      'busy' => WorkerAvailability.busy,
      'on_leave' || 'onleave' || 'on leave' || 'offline' => WorkerAvailability.onLeave,
      'available' => WorkerAvailability.available,
      _ => WorkerAvailability.available,
    };
  }
}
