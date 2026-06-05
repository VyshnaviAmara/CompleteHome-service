class DashboardStats {
  const DashboardStats({
    required this.totalBookings,
    required this.pendingBookings,
    required this.confirmedBookings,
    required this.workerAssignedBookings,
    required this.completedBookings,
    required this.cancelledBookings,
    required this.totalCustomers,
    required this.totalServices,
    required this.totalWorkers,
  });

  final int totalBookings;
  final int pendingBookings;
  final int confirmedBookings;
  final int workerAssignedBookings;
  final int completedBookings;
  final int cancelledBookings;
  final int totalCustomers;
  final int totalServices;
  final int totalWorkers;
}
