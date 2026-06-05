import 'package:admin_panel/features/bookings/models/booking_status.dart';
import 'package:flutter/material.dart';

class BookingStatusBadge extends StatelessWidget {
  const BookingStatusBadge({
    super.key,
    required this.status,
  });

  final BookingStatus status;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final colors = switch (status) {
      BookingStatus.pending => _BadgeColors(
          background: colorScheme.tertiaryContainer.withValues(alpha: 0.6),
          foreground: colorScheme.onTertiaryContainer,
          border: colorScheme.tertiary.withValues(alpha: 0.3),
        ),
      BookingStatus.confirmed => _BadgeColors(
          background: const Color(0xFFE3F2FD),
          foreground: const Color(0xFF1565C0),
          border: const Color(0xFF90CAF9),
        ),
      BookingStatus.workerAssigned => _BadgeColors(
          background: const Color(0xFFE8EAF6),
          foreground: const Color(0xFF3949AB),
          border: const Color(0xFF9FA8DA),
        ),
      BookingStatus.inProgress => _BadgeColors(
          background: const Color(0xFFFFF3E0),
          foreground: const Color(0xFFE65100),
          border: const Color(0xFFFFB74D),
        ),
      BookingStatus.completed => _BadgeColors(
          background: const Color(0xFFE8F5E9),
          foreground: const Color(0xFF2E7D32),
          border: const Color(0xFF81C784),
        ),
      BookingStatus.cancelled => _BadgeColors(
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
