import 'package:admin_panel/features/bookings/models/booking.dart';
import 'package:admin_panel/features/bookings/models/booking_status.dart';
import 'package:flutter/material.dart';

class StatusUpdateDialog extends StatefulWidget {
  const StatusUpdateDialog({
    super.key,
    required this.booking,
  });

  final Booking booking;

  static Future<BookingStatus?> show(BuildContext context, Booking booking) {
    return showDialog<BookingStatus>(
      context: context,
      builder: (_) => StatusUpdateDialog(booking: booking),
    );
  }

  @override
  State<StatusUpdateDialog> createState() => _StatusUpdateDialogState();
}

class _StatusUpdateDialogState extends State<StatusUpdateDialog> {
  late BookingStatus _selectedStatus;

  @override
  void initState() {
    super.initState();
    _selectedStatus = widget.booking.status;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return AlertDialog(
      title: const Text('Update Status'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Booking ${widget.booking.id}',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<BookingStatus>(
            initialValue: _selectedStatus,
            decoration: const InputDecoration(
              labelText: 'Status',
              border: OutlineInputBorder(),
            ),
            items: BookingStatus.values
                .map(
                  (status) => DropdownMenuItem(
                    value: status,
                    child: Text(status.label),
                  ),
                )
                .toList(),
            onChanged: (value) {
              if (value != null) {
                setState(() => _selectedStatus = value);
              }
            },
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _selectedStatus),
          child: const Text('Update'),
        ),
      ],
    );
  }
}
