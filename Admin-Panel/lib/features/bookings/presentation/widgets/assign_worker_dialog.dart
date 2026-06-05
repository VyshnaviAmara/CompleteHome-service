import 'package:admin_panel/features/bookings/models/booking.dart';

import 'package:admin_panel/features/workers/data/worker_repository.dart';

import 'package:admin_panel/features/workers/models/worker.dart';

import 'package:flutter/material.dart';



class AssignWorkerDialog extends StatefulWidget {

  const AssignWorkerDialog({

    super.key,

    required this.booking,

  });



  final Booking booking;



  static Future<Worker?> show(BuildContext context, Booking booking) {

    return showDialog<Worker>(

      context: context,

      builder: (_) => AssignWorkerDialog(booking: booking),

    );

  }



  @override

  State<AssignWorkerDialog> createState() => _AssignWorkerDialogState();

}



class _AssignWorkerDialogState extends State<AssignWorkerDialog> {

  final WorkerRepository _workerRepository = WorkerRepository();

  List<Worker> _workers = [];

  Worker? _selectedWorker;

  bool _isLoading = true;

  String? _errorMessage;



  @override

  void initState() {

    super.initState();

    _loadWorkers();

  }



  Worker? _dropdownValue() {

    final selected = _selectedWorker;

    if (selected == null) return null;

    for (final worker in _workers) {

      if (worker.id == selected.id) return worker;

    }

    return null;

  }



  Future<void> _loadWorkers() async {

    try {

      final workers = await _workerRepository.fetchAssignableWorkers(
        categoryId: widget.booking.categoryId,
        serviceName: widget.booking.serviceName,
        serviceCategory: widget.booking.serviceCategory,
      );

      if (!mounted) return;



      Worker? initial;

      final currentWorkerId = widget.booking.workerId;

      if (currentWorkerId != null) {

        for (final worker in workers) {

          if (worker.id == currentWorkerId) {

            initial = worker;

            break;

          }

        }

      }

      if (initial == null && widget.booking.workerName != null) {

        for (final worker in workers) {

          if (worker.fullName == widget.booking.workerName) {

            initial = worker;

            break;

          }

        }

      }

      initial ??= workers.isNotEmpty ? workers.first : null;



      setState(() {

        _workers = workers;

        _selectedWorker = initial;

        _isLoading = false;

      });

    } catch (error) {

      if (!mounted) return;

      setState(() {

        _errorMessage = error.toString();

        _isLoading = false;

      });

    }

  }



  @override

  Widget build(BuildContext context) {

    final theme = Theme.of(context);

    final colorScheme = theme.colorScheme;



    return AlertDialog(

      title: const Text('Assign Worker'),

      content: _isLoading

          ? const SizedBox(

              height: 120,

              child: Center(child: CircularProgressIndicator()),

            )

          : _errorMessage != null

              ? Text(_errorMessage!)

              : _workers.isEmpty

                  ? const Text('No available workers for this service category')

                  : Column(

                      mainAxisSize: MainAxisSize.min,

                      crossAxisAlignment: CrossAxisAlignment.stretch,

                      children: [

                        Text(

                          'Booking ${widget.booking.id} · ${widget.booking.serviceName}',

                          style: theme.textTheme.bodyMedium?.copyWith(

                            color: colorScheme.onSurfaceVariant,

                          ),

                        ),

                        const SizedBox(height: 16),

                        DropdownButtonFormField<Worker>(

                          key: ValueKey(_selectedWorker?.id ?? 'none'),

                          initialValue: _dropdownValue(),

                          decoration: const InputDecoration(

                            labelText: 'Worker',

                            border: OutlineInputBorder(),

                          ),

                          items: _workers

                              .map(

                                (worker) => DropdownMenuItem(

                                  value: worker,

                                  child: Text(worker.dropdownLabel),

                                ),

                              )

                              .toList(),

                          onChanged: (value) {

                            if (value != null) {

                              setState(() => _selectedWorker = value);

                            }

                          },

                        ),

                      ],

                    ),

      actions: [

        TextButton(

          onPressed: () => Navigator.pop(context),

          child: const Text('Cancel'),

        ),

        FilledButton(

          onPressed: _selectedWorker == null || _isLoading

              ? null

              : () => Navigator.pop(context, _selectedWorker),

          child: const Text('Assign'),

        ),

      ],

    );

  }

}

