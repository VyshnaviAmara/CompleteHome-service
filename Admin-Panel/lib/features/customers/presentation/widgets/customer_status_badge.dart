import 'package:admin_panel/features/customers/models/customer_status.dart';
import 'package:flutter/material.dart';

class CustomerStatusBadge extends StatelessWidget {
  const CustomerStatusBadge({
    super.key,
    required this.status,
  });

  final CustomerStatus status;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final colors = switch (status) {
      CustomerStatus.active => _BadgeColors(
          background: const Color(0xFFE8F5E9),
          foreground: const Color(0xFF2E7D32),
          border: const Color(0xFF81C784),
        ),
      CustomerStatus.blocked => _BadgeColors(
          background: colorScheme.errorContainer.withValues(alpha: 0.7),
          foreground: colorScheme.onErrorContainer,
          border: colorScheme.error.withValues(alpha: 0.25),
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: colors.border),
      ),
      child: Text(
        status.label,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: colors.foreground,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }
}

class _BadgeColors {
  const _BadgeColors({
    required this.background,
    required this.foreground,
    required this.border,
  });

  final Color background;
  final Color foreground;
  final Color border;
}
