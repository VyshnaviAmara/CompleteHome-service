import 'package:flutter/material.dart';

class BlockCustomerDialog extends StatelessWidget {
  const BlockCustomerDialog({super.key});

  static Future<bool?> show(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (_) => const BlockCustomerDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return AlertDialog(
      icon: Icon(Icons.block, color: colorScheme.error, size: 32),
      title: const Text('Block Customer'),
      content: const Text('Are you sure you want to block this customer?'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: colorScheme.error,
            foregroundColor: colorScheme.onError,
          ),
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Block'),
        ),
      ],
    );
  }
}
