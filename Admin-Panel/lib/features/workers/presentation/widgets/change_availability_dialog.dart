import 'package:admin_panel/features/workers/models/worker.dart';
import 'package:admin_panel/features/workers/models/worker_availability.dart';
import 'package:flutter/material.dart';

class ChangeAvailabilityDialog extends StatefulWidget {
  const ChangeAvailabilityDialog({
    super.key,
    required this.worker,
  });

  final Worker worker;

  static Future<WorkerAvailability?> show(
    BuildContext context,
    Worker worker,
  ) {
    return showDialog<WorkerAvailability>(
      context: context,
      builder: (_) => ChangeAvailabilityDialog(worker: worker),
    );
  }

  @override
  State<ChangeAvailabilityDialog> createState() =>
      _ChangeAvailabilityDialogState();
}

class _ChangeAvailabilityDialogState extends State<ChangeAvailabilityDialog> {
  late WorkerAvailability _selectedAvailability;

  @override
  void initState() {
    super.initState();
    _selectedAvailability = widget.worker.availability;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return AlertDialog(
      title: const Text('Change Availability'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.worker.fullName,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<WorkerAvailability>(
            initialValue: _selectedAvailability,
            decoration: const InputDecoration(
              labelText: 'Availability Status',
              border: OutlineInputBorder(),
            ),
            items: WorkerAvailability.values
                .map(
                  (status) => DropdownMenuItem(
                    value: status,
                    child: Text(status.label),
                  ),
                )
                .toList(),
            onChanged: (value) {
              if (value != null) {
                setState(() => _selectedAvailability = value);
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
          onPressed: () => Navigator.pop(context, _selectedAvailability),
          child: const Text('Update'),
        ),
      ],
    );
  }
}
