class SystemInfo {
  const SystemInfo({
    required this.appName,
    required this.appVersion,
    required this.firebaseProjectId,
    required this.totalServices,
    required this.totalWorkers,
    required this.totalCustomers,
    required this.totalBookings,
  });

  final String appName;
  final String appVersion;
  final String firebaseProjectId;
  final int totalServices;
  final int totalWorkers;
  final int totalCustomers;
  final int totalBookings;
}
