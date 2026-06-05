import 'package:admin_panel/features/workers/models/worker_availability.dart';
import 'package:flutter/material.dart';

class WorkerStatusBadge extends StatelessWidget {
  const WorkerStatusBadge({
    super.key,
    required this.availability,
  });

  final WorkerAvailability availability;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final colors = switch (availability) {
      WorkerAvailability.available => _BadgeColors(
          background: const Color(0xFFE8F5E9),
          foreground: const Color(0xFF2E7D32),
          border: const Color(0xFF81C784),
        ),
      WorkerAvailability.busy => _BadgeColors(
          background: const Color(0xFFFFF3E0),
          foreground: const Color(0xFFE65100),
          border: const Color(0xFFFFB74D),
        ),
      WorkerAvailability.onLeave => _BadgeColors(
          background: colorScheme.surfaceContainerHighest,
          foreground: colorScheme.onSurfaceVariant,
          border: colorScheme.outlineVariant,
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
        availability.label,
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
