import 'package:admin_panel/features/workers/data/workers_dummy_data.dart';
import 'package:admin_panel/features/workers/models/worker.dart';
import 'package:admin_panel/features/workers/models/worker_availability.dart';
import 'package:admin_panel/features/workers/presentation/widgets/change_availability_dialog.dart';
import 'package:admin_panel/features/workers/presentation/widgets/delete_worker_dialog.dart';
import 'package:admin_panel/features/workers/presentation/widgets/worker_details_dialog.dart';
import 'package:admin_panel/features/workers/presentation/widgets/worker_form_dialog.dart';
import 'package:admin_panel/features/workers/presentation/widgets/worker_table.dart';
import 'package:flutter/material.dart';

class WorkersPage extends StatefulWidget {
  const WorkersPage({super.key});

  @override
  State<WorkersPage> createState() => _WorkersPageState();
}

class _WorkersPageState extends State<WorkersPage> {
  late List<Worker> _workers;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  WorkerAvailability? _availabilityFilter;

  @override
  void initState() {
    super.initState();
    _workers = List<Worker>.from(WorkersDummyData.initialWorkers);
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

  List<Worker> get _filteredWorkers {
    var results = _workers;

    if (_availabilityFilter != null) {
      results = results
          .where((worker) => worker.availability == _availabilityFilter)
          .toList();
    }

    if (_searchQuery.trim().isNotEmpty) {
      final query = _searchQuery.trim().toLowerCase();
      results = results.where((worker) {
        return worker.fullName.toLowerCase().contains(query) ||
            worker.skill.toLowerCase().contains(query) ||
            worker.phoneNumber.toLowerCase().contains(query);
      }).toList();
    }

    return results;
  }

  void _updateWorker(Worker updatedWorker) {
    setState(() {
      final index =
          _workers.indexWhere((worker) => worker.id == updatedWorker.id);
      if (index != -1) {
        _workers[index] = updatedWorker;
      }
    });
  }

  Future<void> _handleAddWorker() async {
    final result = await WorkerFormDialog.show(context);
    if (result == null || !mounted) return;

    setState(() {
      _workers = [result, ..._workers];
    });

    _showSnackBar('Worker "${result.fullName}" added successfully.');
  }

  Future<void> _handleAction(Worker worker, WorkerAction action) async {
    switch (action) {
      case WorkerAction.viewDetails:
        await WorkerDetailsDialog.show(context, worker);
      case WorkerAction.editWorker:
        await _handleEditWorker(worker);
      case WorkerAction.changeAvailability:
        await _handleChangeAvailability(worker);
      case WorkerAction.deleteWorker:
        await _handleDeleteWorker(worker);
    }
  }

  Future<void> _handleEditWorker(Worker worker) async {
    final result = await WorkerFormDialog.show(context, worker: worker);
    if (result == null || !mounted) return;

    _updateWorker(result);
    _showSnackBar('Worker "${result.fullName}" updated successfully.');
  }

  Future<void> _handleChangeAvailability(Worker worker) async {
    final newAvailability =
        await ChangeAvailabilityDialog.show(context, worker);
    if (newAvailability == null || !mounted) return;

    _updateWorker(worker.copyWith(availability: newAvailability));
    _showSnackBar(
      '${worker.fullName} is now "${newAvailability.label}".',
    );
  }

  Future<void> _handleDeleteWorker(Worker worker) async {
    final confirmed = await DeleteWorkerDialog.show(context);
    if (confirmed != true || !mounted) return;

    setState(() {
      _workers.removeWhere((item) => item.id == worker.id);
    });

    _showSnackBar('Worker "${worker.fullName}" removed.');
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
    final filteredWorkers = _filteredWorkers;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Workers',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Manage service workers and their assignments.',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 24),
          LayoutBuilder(
            builder: (context, constraints) {
              final isMobile = constraints.maxWidth < 640;

              if (isMobile) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildSearchField(),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: _handleAddWorker,
                        icon: const Icon(Icons.person_add_outlined),
                        label: const Text('Add Worker'),
                      ),
                    ),
                  ],
                );
              }

              return Row(
                children: [
                  Expanded(child: _buildSearchField()),
                  const SizedBox(width: 16),
                  FilledButton.icon(
                    onPressed: _handleAddWorker,
                    icon: const Icon(Icons.person_add_outlined),
                    label: const Text('Add Worker'),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 16),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _FilterChip(
                  label: 'All Workers',
                  isSelected: _availabilityFilter == null,
                  onSelected: () =>
                      setState(() => _availabilityFilter = null),
                ),
                ...WorkerAvailability.values.map(
                  (status) => Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: _FilterChip(
                      label: status.label,
                      isSelected: _availabilityFilter == status,
                      onSelected: () =>
                          setState(() => _availabilityFilter = status),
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
                            'All Workers',
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Text(
                          '${filteredWorkers.length} of ${_workers.length}',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  WorkerTable(
                    workers: filteredWorkers,
                    onAction: _handleAction,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchField() {
    return TextField(
      controller: _searchController,
      decoration: InputDecoration(
        hintText: 'Search by name, skill, or phone...',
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
