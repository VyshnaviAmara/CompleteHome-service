import 'package:admin_panel/features/bookings/data/booking_repository.dart';
import 'package:admin_panel/features/bookings/models/booking.dart';
import 'package:admin_panel/features/bookings/models/booking_status.dart';
import 'package:admin_panel/features/bookings/presentation/widgets/booking_status_badge.dart';
import 'package:flutter/material.dart';

class BookingDetailsDialog extends StatefulWidget {
  const BookingDetailsDialog({
    super.key,
    required this.booking,
    required this.repository,
    required this.onBookingUpdated,
  });

  final Booking booking;
  final BookingRepository repository;
  final ValueChanged<Booking> onBookingUpdated;

  static Future<void> show(
    BuildContext context, {
    required Booking booking,
    required BookingRepository repository,
    required ValueChanged<Booking> onBookingUpdated,
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (_) => BookingDetailsDialog(
        booking: booking,
        repository: repository,
        onBookingUpdated: onBookingUpdated,
      ),
    );
  }

  @override
  State<BookingDetailsDialog> createState() => _BookingDetailsDialogState();
}

class _BookingDetailsDialogState extends State<BookingDetailsDialog> {
  late BookingStatus _selectedStatus;
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _selectedStatus = widget.booking.status;
  }

  Future<void> _updateStatus(BookingStatus status) async {
    if (status == widget.booking.status && _errorMessage == null) return;

    setState(() {
      _selectedStatus = status;
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      await widget.repository.updateStatus(widget.booking.id, status);
      if (!mounted) return;

      final updated = widget.booking.copyWith(status: status);
      widget.onBookingUpdated(updated);
      setState(() => _isSaving = false);
    } on BookingRepositoryException catch (error) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _errorMessage = error.message;
        _selectedStatus = widget.booking.status;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _errorMessage = 'Failed to update status: $error';
        _selectedStatus = widget.booking.status;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final booking = widget.booking;

    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Booking Details',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: _isSaving ? null : () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              BookingStatusBadge(status: _selectedStatus),
              const SizedBox(height: 24),
              _SectionTitle(title: 'Customer Information'),
              const SizedBox(height: 12),
              _DetailRow(label: 'Booking ID', value: booking.id),
              _DetailRow(label: 'Name', value: booking.customerName),
              _DetailRow(label: 'Phone', value: booking.customerPhone),
              _DetailRow(label: 'Address', value: booking.customerAddress),
              const SizedBox(height: 24),
              _SectionTitle(title: 'Service Information'),
              const SizedBox(height: 12),
              _DetailRow(label: 'Service', value: booking.serviceName),
              _DetailRow(label: 'Service Price', value: booking.formattedPrice),
              _DetailRow(
                label: 'Booking Date',
                value: _formatDate(booking.bookingDate),
              ),
              _DetailRow(label: 'Time Slot', value: booking.bookingTime),
              const SizedBox(height: 24),
              _SectionTitle(title: 'Status'),
              const SizedBox(height: 12),
              DropdownButtonFormField<BookingStatus>(
                initialValue: _selectedStatus,
                decoration: const InputDecoration(
                  labelText: 'Current Status',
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
                onChanged: _isSaving
                    ? null
                    : (value) {
                        if (value != null) {
                          _updateStatus(value);
                        }
                      },
              ),
              if (_isSaving) ...[
                const SizedBox(height: 12),
                const LinearProgressIndicator(),
              ],
              if (_errorMessage != null) ...[
                const SizedBox(height: 12),
                Text(
                  _errorMessage!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.error,
                  ),
                ),
              ],
              if (booking.hasWorkerAssigned) ...[
                const SizedBox(height: 16),
                _DetailRow(
                  label: 'Assigned Worker',
                  value: booking.workerName ?? booking.assignedWorker ?? '—',
                ),
                if (booking.workerSpecialization != null) ...[
                  const SizedBox(height: 10),
                  _DetailRow(
                    label: 'Specialization',
                    value: booking.workerSpecialization!,
                  ),
                ],
                if (booking.workerExperience != null) ...[
                  const SizedBox(height: 10),
                  _DetailRow(
                    label: 'Experience',
                    value: booking.workerExperience!,
                  ),
                ],
                if (booking.workerRating != null) ...[
                  const SizedBox(height: 10),
                  _DetailRow(
                    label: 'Rating',
                    value: booking.workerRating!.toStringAsFixed(1),
                  ),
                ],
              ],
              const SizedBox(height: 24),
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton(
                  onPressed: _isSaving ? null : () => Navigator.pop(context),
                  child: const Text('Close'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    if (date.millisecondsSinceEpoch == 0) return '—';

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

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
