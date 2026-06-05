enum BookingStatus {
  pending('Pending', 'pending'),
  confirmed('Confirmed', 'confirmed'),
  workerAssigned('Worker Assigned', 'worker_assigned'),
  inProgress('In Progress', 'in_progress'),
  completed('Completed', 'completed'),
  cancelled('Cancelled', 'cancelled');

  const BookingStatus(this.label, this.firestoreValue);

  final String label;
  final String firestoreValue;

  static BookingStatus fromFirestore(String? value) {
    switch (value) {
      case 'confirmed':
        return BookingStatus.confirmed;
      case 'worker_assigned':
      case 'Worker Assigned':
        return BookingStatus.workerAssigned;
      case 'in_progress':
        return BookingStatus.inProgress;
      case 'completed':
        return BookingStatus.completed;
      case 'cancelled':
        return BookingStatus.cancelled;
      case 'pending':
        return BookingStatus.pending;
      case 'accepted':
      case 'assigned':
        return BookingStatus.confirmed;
      default:
        return BookingStatus.pending;
    }
  }
}
