import 'package:admin_panel/features/customers/models/customer.dart';
import 'package:admin_panel/features/customers/models/customer_status.dart';
import 'package:flutter/material.dart';

enum CustomerAction {
  viewDetails,
  viewBookingHistory,
  blockCustomer,
  unblockCustomer,
}

class CustomerActionMenu extends StatelessWidget {
  const CustomerActionMenu({
    super.key,
    required this.customer,
    required this.onAction,
  });

  final Customer customer;
  final ValueChanged<CustomerAction> onAction;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<CustomerAction>(
      tooltip: 'Actions',
      icon: const Icon(Icons.more_vert),
      onSelected: onAction,
      itemBuilder: (context) {
        final isActive = customer.status == CustomerStatus.active;

        return [
          const PopupMenuItem(
            value: CustomerAction.viewDetails,
            child: ListTile(
              leading: Icon(Icons.visibility_outlined),
              title: Text('View Details'),
              contentPadding: EdgeInsets.zero,
              dense: true,
            ),
          ),
          const PopupMenuItem(
            value: CustomerAction.viewBookingHistory,
            child: ListTile(
              leading: Icon(Icons.history_outlined),
              title: Text('View Booking History'),
              contentPadding: EdgeInsets.zero,
              dense: true,
            ),
          ),
          if (isActive)
            const PopupMenuItem(
              value: CustomerAction.blockCustomer,
              child: ListTile(
                leading: Icon(Icons.block),
                title: Text('Block Customer'),
                contentPadding: EdgeInsets.zero,
                dense: true,
              ),
            ),
          if (!isActive)
            const PopupMenuItem(
              value: CustomerAction.unblockCustomer,
              child: ListTile(
                leading: Icon(Icons.check_circle_outline),
                title: Text('Unblock Customer'),
                contentPadding: EdgeInsets.zero,
                dense: true,
              ),
            ),
        ];
      },
    );
  }
}
