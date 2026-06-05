import 'package:admin_panel/core/constants/app_constants.dart';
import 'package:admin_panel/features/customers/models/customer.dart';
import 'package:admin_panel/features/customers/presentation/widgets/customer_action_menu.dart';
import 'package:admin_panel/features/customers/presentation/widgets/customer_status_badge.dart';
import 'package:flutter/material.dart';

class CustomerTable extends StatelessWidget {
  const CustomerTable({
    super.key,
    required this.customers,
    required this.onAction,
    this.onCustomerTap,
    this.collectionIsEmpty = false,
  });

  final List<Customer> customers;
  final ValueChanged<(Customer customer, CustomerAction action)> onAction;
  final ValueChanged<Customer>? onCustomerTap;
  final bool collectionIsEmpty;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < AppConstants.mobileBreakpoint) {
          return _CustomerMobileList(
            customers: customers,
            onAction: onAction,
            onCustomerTap: onCustomerTap,
            collectionIsEmpty: collectionIsEmpty,
          );
        }

        return _CustomerDataTable(
          customers: customers,
          onAction: onAction,
          onCustomerTap: onCustomerTap,
          collectionIsEmpty: collectionIsEmpty,
          minWidth: constraints.maxWidth,
        );
      },
    );
  }
}

class _CustomerDataTable extends StatelessWidget {
  const _CustomerDataTable({
    required this.customers,
    required this.onAction,
    this.onCustomerTap,
    this.collectionIsEmpty = false,
    required this.minWidth,
  });

  final List<Customer> customers;
  final ValueChanged<(Customer customer, CustomerAction action)> onAction;
  final ValueChanged<Customer>? onCustomerTap;
  final bool collectionIsEmpty;
  final double minWidth;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    if (customers.isEmpty) {
      return _EmptyCustomersState(collectionIsEmpty: collectionIsEmpty);
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: ConstrainedBox(
        constraints: BoxConstraints(minWidth: minWidth),
        child: DataTable(
          headingRowHeight: 48,
          dataRowMinHeight: 64,
          dataRowMaxHeight: 72,
          columnSpacing: 24,
          horizontalMargin: 24,
          headingTextStyle: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
            color: colorScheme.onSurfaceVariant,
          ),
          columns: const [
            DataColumn(label: Text('Profile Image')),
            DataColumn(label: Text('Customer Name')),
            DataColumn(label: Text('Phone Number')),
            DataColumn(label: Text('Email')),
            DataColumn(label: Text('Total Orders')),
            DataColumn(label: Text('Last Booking Date')),
            DataColumn(label: Text('Status')),
            DataColumn(label: Text('Actions')),
          ],
          rows: customers.map((customer) {
            return DataRow(
              onSelectChanged: onCustomerTap == null
                  ? null
                  : (_) => onCustomerTap!(customer),
              cells: [
                DataCell(_ProfileImage(imageUrl: customer.profileImageUrl)),
                DataCell(
                  Text(
                    customer.fullName,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                DataCell(Text(customer.phoneNumber)),
                DataCell(Text(customer.email)),
                DataCell(Text(customer.totalOrders.toString())),
                DataCell(
                  Text(
                    customer.lastBookingDate != null
                        ? _formatDate(customer.lastBookingDate!)
                        : '—',
                  ),
                ),
                DataCell(CustomerStatusBadge(status: customer.status)),
                DataCell(
                  CustomerActionMenu(
                    customer: customer,
                    onAction: (action) => onAction((customer, action)),
                  ),
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }
}

class _CustomerMobileList extends StatelessWidget {
  const _CustomerMobileList({
    required this.customers,
    required this.onAction,
    this.onCustomerTap,
    this.collectionIsEmpty = false,
  });

  final List<Customer> customers;
  final ValueChanged<(Customer customer, CustomerAction action)> onAction;
  final ValueChanged<Customer>? onCustomerTap;
  final bool collectionIsEmpty;

  @override
  Widget build(BuildContext context) {
    if (customers.isEmpty) {
      return _EmptyCustomersState(collectionIsEmpty: collectionIsEmpty);
    }

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      itemCount: customers.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final customer = customers[index];

        return Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onCustomerTap == null ? null : () => onCustomerTap!(customer),
            borderRadius: BorderRadius.circular(12),
            child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: colorScheme.outlineVariant),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _ProfileImage(
                    imageUrl: customer.profileImageUrl,
                    size: 48,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          customer.fullName,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          customer.email,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  CustomerStatusBadge(status: customer.status),
                  CustomerActionMenu(
                    customer: customer,
                    onAction: (action) => onAction((customer, action)),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _InfoRow(
                icon: Icons.phone_outlined,
                label: customer.phoneNumber,
              ),
              const SizedBox(height: 6),
              _InfoRow(
                icon: Icons.shopping_bag_outlined,
                label: '${customer.totalOrders} orders',
              ),
              const SizedBox(height: 6),
              _InfoRow(
                icon: Icons.calendar_today_outlined,
                label: customer.lastBookingDate != null
                    ? 'Last booking: ${_formatDate(customer.lastBookingDate!)}'
                    : 'No bookings yet',
              ),
            ],
          ),
            ),
          ),
        );
      },
    );
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }
}

class _ProfileImage extends StatelessWidget {
  const _ProfileImage({
    required this.imageUrl,
    this.size = 44,
  });

  final String imageUrl;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    if (imageUrl.isEmpty) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: colorScheme.primaryContainer,
          borderRadius: BorderRadius.circular(size / 2),
        ),
        child: Icon(
          Icons.person,
          color: colorScheme.onPrimaryContainer,
          size: size * 0.5,
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(size / 2),
      child: Image.network(
        imageUrl,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => Container(
          width: size,
          height: size,
          color: colorScheme.primaryContainer,
          child: Icon(
            Icons.person,
            color: colorScheme.onPrimaryContainer,
            size: size * 0.5,
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Row(
      children: [
        Icon(icon, size: 16, color: colorScheme.onSurfaceVariant),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
          ),
        ),
      ],
    );
  }
}

class _EmptyCustomersState extends StatelessWidget {
  const _EmptyCustomersState({this.collectionIsEmpty = false});

  final bool collectionIsEmpty;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Center(
        child: Column(
          children: [
            Icon(
              Icons.people_outline,
              size: 48,
              color: colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 12),
            Text(
              'No customers found',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              collectionIsEmpty
                  ? 'Customers will appear here after users sign up in the Customer App.'
                  : 'Try adjusting your search or filter criteria.',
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
