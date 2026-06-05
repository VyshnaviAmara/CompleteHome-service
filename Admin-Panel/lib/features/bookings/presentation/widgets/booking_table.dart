import 'package:admin_panel/core/constants/app_constants.dart';
import 'package:admin_panel/features/bookings/models/booking.dart';
import 'package:admin_panel/features/bookings/presentation/widgets/booking_status_badge.dart';
import 'package:flutter/material.dart';

enum BookingAction {
  viewDetails,
  updateStatus,
  assignWorker,
  cancelBooking,
}

class BookingTable extends StatelessWidget {
  const BookingTable({
    super.key,
    required this.bookings,
    required this.onAction,
    this.onBookingTap,
    this.collectionIsEmpty = false,
  });

  final List<Booking> bookings;
  final void Function(Booking booking, BookingAction action) onAction;
  final void Function(Booking booking)? onBookingTap;
  final bool collectionIsEmpty;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < AppConstants.mobileBreakpoint) {
          return _BookingMobileList(
            bookings: bookings,
            onAction: onAction,
            onBookingTap: onBookingTap,
            collectionIsEmpty: collectionIsEmpty,
          );
        }

        return _BookingDataTable(
          bookings: bookings,
          onAction: onAction,
          onBookingTap: onBookingTap,
          collectionIsEmpty: collectionIsEmpty,
          minWidth: constraints.maxWidth,
        );
      },
    );
  }
}

class _BookingDataTable extends StatelessWidget {
  const _BookingDataTable({
    required this.bookings,
    required this.onAction,
    this.onBookingTap,
    this.collectionIsEmpty = false,
    required this.minWidth,
  });

  final List<Booking> bookings;
  final void Function(Booking booking, BookingAction action) onAction;
  final void Function(Booking booking)? onBookingTap;
  final bool collectionIsEmpty;
  final double minWidth;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    if (bookings.isEmpty) {
      return _EmptyBookingsState(collectionIsEmpty: collectionIsEmpty);
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: ConstrainedBox(
        constraints: BoxConstraints(minWidth: minWidth),
        child: DataTable(
          headingRowHeight: 48,
          dataRowMinHeight: 56,
          dataRowMaxHeight: 64,
          columnSpacing: 24,
          horizontalMargin: 24,
          headingTextStyle: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
            color: colorScheme.onSurfaceVariant,
          ),
          columns: const [
            DataColumn(label: Text('Booking ID')),
            DataColumn(label: Text('Customer Name')),
            DataColumn(label: Text('Service Name')),
            DataColumn(label: Text('Date')),
            DataColumn(label: Text('Time Slot')),
            DataColumn(label: Text('Status')),
            DataColumn(label: Text('Worker')),
            DataColumn(label: Text('Price')),
            DataColumn(label: Text('Actions')),
          ],
          rows: bookings.map((booking) {
            return DataRow(
              onSelectChanged: onBookingTap == null
                  ? null
                  : (_) => onBookingTap!(booking),
              cells: [
                DataCell(Text(booking.id)),
                DataCell(Text(booking.customerName)),
                DataCell(Text(booking.serviceName)),
                DataCell(Text(_formatDate(booking.bookingDate))),
                DataCell(Text(booking.bookingTime)),
                DataCell(BookingStatusBadge(status: booking.status)),
                DataCell(Text(booking.workerTableLabel)),
                DataCell(Text(booking.formattedPrice)),
                DataCell(_BookingActionMenu(
                  booking: booking,
                  onAction: onAction,
                )),
              ],
            );
          }).toList(),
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

class _BookingMobileList extends StatelessWidget {
  const _BookingMobileList({
    required this.bookings,
    required this.onAction,
    this.onBookingTap,
    this.collectionIsEmpty = false,
  });

  final List<Booking> bookings;
  final void Function(Booking booking, BookingAction action) onAction;
  final void Function(Booking booking)? onBookingTap;
  final bool collectionIsEmpty;

  @override
  Widget build(BuildContext context) {
    if (bookings.isEmpty) {
      return _EmptyBookingsState(collectionIsEmpty: collectionIsEmpty);
    }

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      itemCount: bookings.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final booking = bookings[index];

        return Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onBookingTap == null ? null : () => onBookingTap!(booking),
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
                  Expanded(
                    child: Text(
                      booking.id,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  BookingStatusBadge(status: booking.status),
                  _BookingActionMenu(
                    booking: booking,
                    onAction: onAction,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                booking.customerName,
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                booking.serviceName,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(
                    Icons.engineering_outlined,
                    size: 16,
                    color: colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      booking.workerTableLabel,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: booking.hasWorkerAssigned
                            ? colorScheme.onSurface
                            : colorScheme.onSurfaceVariant,
                        fontWeight: booking.hasWorkerAssigned
                            ? FontWeight.w500
                            : FontWeight.normal,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(
                    Icons.calendar_today_outlined,
                    size: 16,
                    color: colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${_formatDate(booking.bookingDate)} · ${booking.bookingTime}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                booking.formattedPrice,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: colorScheme.primary,
                ),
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

class _BookingActionMenu extends StatelessWidget {
  const _BookingActionMenu({
    required this.booking,
    required this.onAction,
  });

  final Booking booking;
  final void Function(Booking booking, BookingAction action) onAction;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<BookingAction>(
      tooltip: 'Actions',
      icon: const Icon(Icons.more_vert),
      onSelected: (action) => onAction(booking, action),
      itemBuilder: (context) => const [
        PopupMenuItem(
          value: BookingAction.viewDetails,
          child: ListTile(
            leading: Icon(Icons.visibility_outlined),
            title: Text('View Details'),
            contentPadding: EdgeInsets.zero,
            dense: true,
          ),
        ),
        PopupMenuItem(
          value: BookingAction.updateStatus,
          child: ListTile(
            leading: Icon(Icons.sync_alt_outlined),
            title: Text('Update Status'),
            contentPadding: EdgeInsets.zero,
            dense: true,
          ),
        ),
        PopupMenuItem(
          value: BookingAction.assignWorker,
          child: ListTile(
            leading: Icon(Icons.person_add_outlined),
            title: Text('Assign Worker'),
            contentPadding: EdgeInsets.zero,
            dense: true,
          ),
        ),
        PopupMenuItem(
          value: BookingAction.cancelBooking,
          child: ListTile(
            leading: Icon(Icons.cancel_outlined),
            title: Text('Cancel Booking'),
            contentPadding: EdgeInsets.zero,
            dense: true,
          ),
        ),
      ],
    );
  }
}

class _EmptyBookingsState extends StatelessWidget {
  const _EmptyBookingsState({this.collectionIsEmpty = false});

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
              Icons.event_busy_outlined,
              size: 48,
              color: colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 12),
            Text(
              'No bookings found',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              collectionIsEmpty
                  ? 'New customer bookings will appear here after they are created.'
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
