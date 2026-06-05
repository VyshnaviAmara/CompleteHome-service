import 'package:admin_panel/features/customers/data/customer_repository.dart';
import 'package:admin_panel/features/customers/models/customer.dart';
import 'package:admin_panel/features/customers/models/customer_status.dart';
import 'package:admin_panel/features/customers/presentation/widgets/block_customer_dialog.dart';
import 'package:admin_panel/features/customers/presentation/widgets/booking_history_dialog.dart';
import 'package:admin_panel/features/customers/presentation/widgets/customer_action_menu.dart';
import 'package:admin_panel/features/customers/presentation/widgets/customer_details_dialog.dart';
import 'package:admin_panel/features/customers/presentation/widgets/customer_table.dart';
import 'package:admin_panel/features/customers/presentation/widgets/unblock_customer_dialog.dart';
import 'package:flutter/material.dart';

class CustomersPage extends StatefulWidget {
  const CustomersPage({super.key});

  @override
  State<CustomersPage> createState() => _CustomersPageState();
}

class _CustomersPageState extends State<CustomersPage> {
  final CustomerRepository _repository = CustomerRepository();
  late final Stream<List<Customer>> _customersStream =
      _repository.watchCustomers();
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  CustomerStatus? _statusFilter;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text;
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Customer> _filteredCustomers(List<Customer> customers) {
    var results = customers;

    if (_statusFilter != null) {
      results =
          results.where((customer) => customer.status == _statusFilter).toList();
    }

    if (_searchQuery.trim().isNotEmpty) {
      final query = _searchQuery.trim().toLowerCase();
      results = results.where((customer) {
        return customer.fullName.toLowerCase().contains(query) ||
            customer.phoneNumber.toLowerCase().contains(query) ||
            customer.email.toLowerCase().contains(query);
      }).toList();
    }

    return results;
  }

  Future<void> _handleAction(
    Customer customer,
    CustomerAction action,
  ) async {
    switch (action) {
      case CustomerAction.viewDetails:
        await CustomerDetailsDialog.show(context, customer);
      case CustomerAction.viewBookingHistory:
        await BookingHistoryDialog.show(context, customer);
      case CustomerAction.blockCustomer:
        await _handleBlockCustomer(customer);
      case CustomerAction.unblockCustomer:
        await _handleUnblockCustomer(customer);
    }
  }

  Future<void> _handleBlockCustomer(Customer customer) async {
    final confirmed = await BlockCustomerDialog.show(context);
    if (confirmed != true || !mounted) return;

    try {
      await _repository.updateCustomerStatus(
        customer.id,
        CustomerStatus.blocked,
      );
      if (!mounted) return;
      _showSnackBar('${customer.fullName} has been blocked.');
    } on CustomerRepositoryException catch (error) {
      if (!mounted) return;
      _showSnackBar(error.message);
    }
  }

  Future<void> _handleUnblockCustomer(Customer customer) async {
    final confirmed = await UnblockCustomerDialog.show(context);
    if (confirmed != true || !mounted) return;

    try {
      await _repository.updateCustomerStatus(
        customer.id,
        CustomerStatus.active,
      );
      if (!mounted) return;
      _showSnackBar('${customer.fullName} has been unblocked.');
    } on CustomerRepositoryException catch (error) {
      if (!mounted) return;
      _showSnackBar(error.message);
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Customers',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'View and manage registered customers.',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 24),
          StreamBuilder<List<Customer>>(
            stream: _customersStream,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return _CustomersErrorState(
                  message: snapshot.error.toString(),
                );
              }

              if (!snapshot.hasData) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 48),
                  child: Center(child: CircularProgressIndicator()),
                );
              }

              final allCustomers = snapshot.data!;
              final filteredCustomers = _filteredCustomers(allCustomers);

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search by name, phone, or email...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: _searchController.clear,
                            )
                          : null,
                      border: const OutlineInputBorder(),
                      filled: true,
                    ),
                  ),
                  const SizedBox(height: 16),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _FilterChip(
                          label: 'All Customers',
                          isSelected: _statusFilter == null,
                          onSelected: () =>
                              setState(() => _statusFilter = null),
                        ),
                        ...CustomerStatus.values.map(
                          (status) => Padding(
                            padding: const EdgeInsets.only(left: 8),
                            child: _FilterChip(
                              label: status.label,
                              isSelected: _statusFilter == status,
                              onSelected: () =>
                                  setState(() => _statusFilter = status),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Material(
                    elevation: 1,
                    shadowColor: colorScheme.shadow.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(16),
                    color: colorScheme.surface,
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: colorScheme.outlineVariant),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(24, 20, 24, 12),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    'All Customers',
                                    style: theme.textTheme.titleLarge
                                        ?.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                Text(
                                  '${filteredCustomers.length} of ${allCustomers.length}',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Divider(height: 1),
                          CustomerTable(
                            customers: filteredCustomers,
                            collectionIsEmpty: allCustomers.isEmpty,
                            onCustomerTap: (customer) =>
                                CustomerDetailsDialog.show(context, customer),
                            onAction: (event) {
                              final (customer, action) = event;
                              _handleAction(customer, action);
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _CustomersErrorState extends StatelessWidget {
  const _CustomersErrorState({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Center(
        child: Column(
          children: [
            Icon(Icons.error_outline, size: 48, color: colorScheme.error),
            const SizedBox(height: 12),
            Text(
              'Could not load customers',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onSelected,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => onSelected(),
      showCheckmark: false,
    );
  }
}
