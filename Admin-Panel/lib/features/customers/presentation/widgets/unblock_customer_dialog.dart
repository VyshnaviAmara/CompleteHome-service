import 'package:flutter/material.dart';

class UnblockCustomerDialog extends StatelessWidget {
  const UnblockCustomerDialog({super.key});

  static Future<bool?> show(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (_) => const UnblockCustomerDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      icon: const Icon(Icons.check_circle_outline, size: 32),
      title: const Text('Unblock Customer'),
      content: const Text('Are you sure you want to unblock this customer?'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Unblock'),
        ),
      ],
    );
  }
}
