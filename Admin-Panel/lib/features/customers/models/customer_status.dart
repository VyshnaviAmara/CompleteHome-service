enum CustomerStatus {
  active('Active'),
  blocked('Blocked');

  const CustomerStatus(this.label);

  final String label;
}
