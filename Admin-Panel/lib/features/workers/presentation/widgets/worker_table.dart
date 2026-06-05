import 'package:admin_panel/core/constants/app_constants.dart';
import 'package:admin_panel/features/workers/models/worker.dart';
import 'package:admin_panel/features/workers/presentation/widgets/worker_status_badge.dart';
import 'package:flutter/material.dart';

enum WorkerAction {
  viewDetails,
  editWorker,
  changeAvailability,
  deleteWorker,
}

class WorkerTable extends StatelessWidget {
  const WorkerTable({
    super.key,
    required this.workers,
    required this.onAction,
  });

  final List<Worker> workers;
  final void Function(Worker worker, WorkerAction action) onAction;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < AppConstants.mobileBreakpoint) {
          return _WorkerMobileList(
            workers: workers,
            onAction: onAction,
          );
        }

        return _WorkerDataTable(
          workers: workers,
          onAction: onAction,
          minWidth: constraints.maxWidth,
        );
      },
    );
  }
}

class _WorkerDataTable extends StatelessWidget {
  const _WorkerDataTable({
    required this.workers,
    required this.onAction,
    required this.minWidth,
  });

  final List<Worker> workers;
  final void Function(Worker worker, WorkerAction action) onAction;
  final double minWidth;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    if (workers.isEmpty) {
      return const _EmptyWorkersState();
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: ConstrainedBox(
        constraints: BoxConstraints(minWidth: minWidth),
        child: DataTable(
          headingRowHeight: 48,
          dataRowMinHeight: 64,
          dataRowMaxHeight: 72,
          columnSpacing: 24,
          horizontalMargin: 24,
          headingTextStyle: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
            color: colorScheme.onSurfaceVariant,
          ),
          columns: const [
            DataColumn(label: Text('Profile Photo')),
            DataColumn(label: Text('Worker Name')),
            DataColumn(label: Text('Phone Number')),
            DataColumn(label: Text('Skill')),
            DataColumn(label: Text('Experience')),
            DataColumn(label: Text('Availability Status')),
            DataColumn(label: Text('Actions')),
          ],
          rows: workers.map((worker) {
            return DataRow(
              cells: [
                DataCell(_ProfilePhoto(imageUrl: worker.profileImageUrl)),
                DataCell(
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        worker.fullName,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        worker.email,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                DataCell(Text(worker.phoneNumber)),
                DataCell(Text(worker.skill)),
                DataCell(Text('${worker.experienceYears} yrs')),
                DataCell(WorkerStatusBadge(availability: worker.availability)),
                DataCell(_WorkerActionMenu(
                  worker: worker,
                  onAction: onAction,
                )),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }
}

class _WorkerMobileList extends StatelessWidget {
  const _WorkerMobileList({
    required this.workers,
    required this.onAction,
  });

  final List<Worker> workers;
  final void Function(Worker worker, WorkerAction action) onAction;

  @override
  Widget build(BuildContext context) {
    if (workers.isEmpty) {
      return const _EmptyWorkersState();
    }

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      itemCount: workers.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final worker = workers[index];

        return Container(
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
                  _ProfilePhoto(imageUrl: worker.profileImageUrl, size: 48),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          worker.fullName,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          worker.skill,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  WorkerStatusBadge(availability: worker.availability),
                  _WorkerActionMenu(
                    worker: worker,
                    onAction: onAction,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _InfoRow(
                icon: Icons.phone_outlined,
                label: worker.phoneNumber,
              ),
              const SizedBox(height: 6),
              _InfoRow(
                icon: Icons.work_history_outlined,
                label: '${worker.experienceYears} years experience',
              ),
              const SizedBox(height: 6),
              _InfoRow(
                icon: Icons.task_alt_outlined,
                label:
                    '${worker.totalJobsCompleted} completed · ${worker.currentActiveJobs} active',
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ProfilePhoto extends StatelessWidget {
  const _ProfilePhoto({
    required this.imageUrl,
    this.size = 44,
  });

  final String imageUrl;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return ClipRRect(
      borderRadius: BorderRadius.circular(size / 2),
      child: Image.network(
        imageUrl,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => Container(
          width: size,
          height: size,
          color: colorScheme.primaryContainer,
          child: Icon(
            Icons.person,
            color: colorScheme.onPrimaryContainer,
            size: size * 0.5,
          ),
        ),
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Container(
            width: size,
            height: size,
            color: colorScheme.surfaceContainerHighest,
            child: Center(
              child: SizedBox(
                width: size * 0.4,
                height: size * 0.4,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: colorScheme.primary,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Row(
      children: [
        Icon(icon, size: 16, color: colorScheme.onSurfaceVariant),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
          ),
        ),
      ],
    );
  }
}

class _WorkerActionMenu extends StatelessWidget {
  const _WorkerActionMenu({
    required this.worker,
    required this.onAction,
  });

  final Worker worker;
  final void Function(Worker worker, WorkerAction action) onAction;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<WorkerAction>(
      tooltip: 'Actions',
      icon: const Icon(Icons.more_vert),
      onSelected: (action) => onAction(worker, action),
      itemBuilder: (context) => [
        const PopupMenuItem(
          value: WorkerAction.viewDetails,
          child: ListTile(
            leading: Icon(Icons.visibility_outlined),
            title: Text('View Details'),
            contentPadding: EdgeInsets.zero,
            dense: true,
          ),
        ),
        const PopupMenuItem(
          value: WorkerAction.editWorker,
          child: ListTile(
            leading: Icon(Icons.edit_outlined),
            title: Text('Edit Worker'),
            contentPadding: EdgeInsets.zero,
            dense: true,
          ),
        ),
        const PopupMenuItem(
          value: WorkerAction.changeAvailability,
          child: ListTile(
            leading: Icon(Icons.sync_alt_outlined),
            title: Text('Change Availability'),
            contentPadding: EdgeInsets.zero,
            dense: true,
          ),
        ),
        const PopupMenuItem(
          value: WorkerAction.deleteWorker,
          child: ListTile(
            leading: Icon(Icons.delete_outline),
            title: Text('Delete Worker'),
            contentPadding: EdgeInsets.zero,
            dense: true,
          ),
        ),
      ],
    );
  }
}

class _EmptyWorkersState extends StatelessWidget {
  const _EmptyWorkersState();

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
              Icons.engineering_outlined,
              size: 48,
              color: colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 12),
            Text(
              'No workers found',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Try adjusting your search or filter criteria.',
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
