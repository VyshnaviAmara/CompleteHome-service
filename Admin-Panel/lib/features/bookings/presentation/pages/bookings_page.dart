import 'package:admin_panel/core/constants/app_constants.dart';
import 'package:admin_panel/features/bookings/data/booking_repository.dart';
import 'package:admin_panel/features/bookings/models/booking.dart';
import 'package:admin_panel/features/bookings/models/booking_status.dart';
import 'package:admin_panel/features/bookings/presentation/widgets/assign_worker_dialog.dart';
import 'package:admin_panel/features/bookings/presentation/widgets/booking_details_dialog.dart';
import 'package:admin_panel/features/bookings/presentation/widgets/booking_table.dart';
import 'package:admin_panel/features/bookings/presentation/widgets/cancel_booking_dialog.dart';
import 'package:admin_panel/features/bookings/presentation/widgets/status_update_dialog.dart';
import 'package:admin_panel/features/dashboard/presentation/widgets/dashboard_stat_card.dart';
import 'package:flutter/material.dart';

class BookingsPage extends StatefulWidget {
  const BookingsPage({super.key, this.initialStatusFilter});

  final BookingStatus? initialStatusFilter;

  @override
  State<BookingsPage> createState() => _BookingsPageState();
}

class _BookingsPageState extends State<BookingsPage> {
  final BookingRepository _repository = BookingRepository();
  late final Stream<List<Booking>> _bookingsStream;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  BookingStatus? _statusFilter;

  @override
  void initState() {
    super.initState();
    _statusFilter = widget.initialStatusFilter;
    _bookingsStream = _repository.watchBookings();
    _repository.debugProbeBookings().catchError((Object error) {
      debugPrint('[BookingsPage] debugProbeBookings error: $error');
    });
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text;
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Booking> _filteredBookings(List<Booking> bookings) {
    var results = bookings;

    if (_statusFilter != null) {
      results =
          results.where((booking) => booking.status == _statusFilter).toList();
    }

    if (_searchQuery.trim().isNotEmpty) {
      final query = _searchQuery.trim().toLowerCase();
      results = results.where((booking) {
        return booking.id.toLowerCase().contains(query) ||
            booking.customerName.toLowerCase().contains(query) ||
            booking.serviceName.toLowerCase().contains(query) ||
            booking.customerPhone.toLowerCase().contains(query);
      }).toList();
    }

    return results;
  }

  _BookingStats _computeStats(List<Booking> bookings) {
    return _BookingStats(
      total: bookings.length,
      pending: bookings.where((b) => b.status == BookingStatus.pending).length,
      completed:
          bookings.where((b) => b.status == BookingStatus.completed).length,
      cancelled:
          bookings.where((b) => b.status == BookingStatus.cancelled).length,
    );
  }

  Future<void> _openBookingDetails(Booking booking) async {
    await BookingDetailsDialog.show(
      context,
      booking: booking,
      repository: _repository,
      onBookingUpdated: (_) {},
    );
  }

  Future<void> _handleAction(Booking booking, BookingAction action) async {
    switch (action) {
      case BookingAction.viewDetails:
        await _openBookingDetails(booking);
      case BookingAction.updateStatus:
        await _handleUpdateStatus(booking);
      case BookingAction.assignWorker:
        await _handleAssignWorker(booking);
      case BookingAction.cancelBooking:
        await _handleCancelBooking(booking);
    }
  }

  Future<void> _handleUpdateStatus(Booking booking) async {
    final newStatus = await StatusUpdateDialog.show(context, booking);
    if (newStatus == null || !mounted) return;

    try {
      await _repository.updateStatus(booking.id, newStatus);
      if (!mounted) return;
      _showSnackBar('Status updated to "${newStatus.label}".');
    } on BookingRepositoryException catch (error) {
      if (!mounted) return;
      _showSnackBar(error.message);
    }
  }

  Future<void> _handleAssignWorker(Booking booking) async {
    final worker = await AssignWorkerDialog.show(context, booking);
    if (worker == null || !mounted) return;

    try {
      await _repository.assignWorker(booking.id, worker);
      if (!mounted) return;
      _showSnackBar('Worker "${worker.fullName}" assigned to ${booking.id}.');
    } on BookingRepositoryException catch (error) {
      if (!mounted) return;
      _showSnackBar(error.message);
    }
  }

  Future<void> _handleCancelBooking(Booking booking) async {
    final confirmed = await CancelBookingDialog.show(context);
    if (confirmed != true || !mounted) return;

    try {
      await _repository.updateStatus(booking.id, BookingStatus.cancelled);
      if (!mounted) return;
      _showSnackBar('Booking ${booking.id} has been cancelled.');
    } on BookingRepositoryException catch (error) {
      if (!mounted) return;
      _showSnackBar(error.message);
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Bookings',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'View and manage customer service bookings.',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 24),
          StreamBuilder<List<Booking>>(
            stream: _bookingsStream,
            builder: (context, snapshot) {
              debugPrint(
                '[BookingsPage] StreamBuilder connection=${snapshot.connectionState}, '
                'hasData=${snapshot.hasData}, hasError=${snapshot.hasError}, '
                'count=${snapshot.data?.length ?? "null"}',
              );

              if (snapshot.hasError) {
                return _BookingsErrorState(
                  message: snapshot.error.toString(),
                );
              }

              if (!snapshot.hasData) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 48),
                  child: Center(child: CircularProgressIndicator()),
                );
              }

              final allBookings = snapshot.data!;
              final stats = _computeStats(allBookings);
              final filteredBookings = _filteredBookings(allBookings);

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _BookingsStatsGrid(stats: stats),
                  const SizedBox(height: 24),
                  TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText:
                          'Search by customer name, service, or phone number...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: _searchController.clear,
                            )
                          : null,
                      border: const OutlineInputBorder(),
                      filled: true,
                    ),
                  ),
                  const SizedBox(height: 16),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _FilterChip(
                          label: 'All',
                          isSelected: _statusFilter == null,
                          onSelected: () =>
                              setState(() => _statusFilter = null),
                        ),
                        ...BookingStatus.values.map(
                          (status) => Padding(
                            padding: const EdgeInsets.only(left: 8),
                            child: _FilterChip(
                              label: status.label,
                              isSelected: _statusFilter == status,
                              onSelected: () =>
                                  setState(() => _statusFilter = status),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Material(
                    elevation: 1,
                    shadowColor: colorScheme.shadow.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(16),
                    color: colorScheme.surface,
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: colorScheme.outlineVariant),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(24, 20, 24, 12),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    'All Bookings',
                                    style: theme.textTheme.titleLarge
                                        ?.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                Text(
                                  '${filteredBookings.length} of ${allBookings.length}',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Divider(height: 1),
                          BookingTable(
                            bookings: filteredBookings,
                            onAction: _handleAction,
                            onBookingTap: _openBookingDetails,
                            collectionIsEmpty: allBookings.isEmpty,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _BookingStats {
  const _BookingStats({
    required this.total,
    required this.pending,
    required this.completed,
    required this.cancelled,
  });

  final int total;
  final int pending;
  final int completed;
  final int cancelled;
}

class _BookingsStatsGrid extends StatelessWidget {
  const _BookingsStatsGrid({required this.stats});

  final _BookingStats stats;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final cards = [
      DashboardStatCard(
        title: 'Total Bookings',
        value: stats.total.toString(),
        icon: Icons.calendar_month_outlined,
        iconColor: colorScheme.primary,
        iconBackgroundColor: colorScheme.primaryContainer,
      ),
      DashboardStatCard(
        title: 'Pending Bookings',
        value: stats.pending.toString(),
        icon: Icons.pending_actions_outlined,
        iconColor: colorScheme.tertiary,
        iconBackgroundColor: colorScheme.tertiaryContainer,
      ),
      DashboardStatCard(
        title: 'Completed Bookings',
        value: stats.completed.toString(),
        icon: Icons.check_circle_outline,
        iconColor: const Color(0xFF2E7D32),
        iconBackgroundColor: const Color(0xFFE8F5E9),
      ),
      DashboardStatCard(
        title: 'Cancelled Bookings',
        value: stats.cancelled.toString(),
        icon: Icons.cancel_outlined,
        iconColor: colorScheme.error,
        iconBackgroundColor: colorScheme.errorContainer,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final columnCount = _columnCountForWidth(constraints.maxWidth);
        const spacing = 16.0;
        final itemWidth =
            (constraints.maxWidth - (spacing * (columnCount - 1))) /
                columnCount;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: cards.map((card) {
            return SizedBox(
              width: itemWidth,
              child: card,
            );
          }).toList(),
        );
      },
    );
  }

  int _columnCountForWidth(double width) {
    if (width < AppConstants.mobileBreakpoint) return 1;
    if (width < AppConstants.desktopBreakpoint) return 2;
    return 4;
  }
}

class _BookingsErrorState extends StatelessWidget {
  const _BookingsErrorState({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Center(
        child: Column(
          children: [
            Icon(Icons.error_outline, size: 48, color: colorScheme.error),
            const SizedBox(height: 12),
            Text(
              'Could not load bookings',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              message,
              textAlign: TextAlign.center,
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

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onSelected,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => onSelected(),
      showCheckmark: false,
    );
  }
}
