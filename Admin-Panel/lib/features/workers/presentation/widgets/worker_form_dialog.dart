import 'package:admin_panel/features/workers/data/workers_dummy_data.dart';
import 'package:admin_panel/features/workers/models/worker.dart';
import 'package:admin_panel/features/workers/models/worker_availability.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class WorkerFormDialog extends StatefulWidget {
  const WorkerFormDialog({
    super.key,
    this.worker,
  });

  final Worker? worker;

  static Future<Worker?> show(
    BuildContext context, {
    Worker? worker,
  }) {
    return showDialog<Worker>(
      context: context,
      builder: (_) => WorkerFormDialog(worker: worker),
    );
  }

  bool get isEditing => worker != null;

  @override
  State<WorkerFormDialog> createState() => _WorkerFormDialogState();
}

class _WorkerFormDialogState extends State<WorkerFormDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _emailController;
  late final TextEditingController _experienceController;
  late final TextEditingController _imageUrlController;

  late String _skill;
  late WorkerAvailability _availability;

  @override
  void initState() {
    super.initState();
    final worker = widget.worker;

    _nameController = TextEditingController(text: worker?.fullName ?? '');
    _phoneController = TextEditingController(text: worker?.phoneNumber ?? '');
    _emailController = TextEditingController(text: worker?.email ?? '');
    _experienceController = TextEditingController(
      text: worker != null ? worker.experienceYears.toString() : '',
    );
    _imageUrlController =
        TextEditingController(text: worker?.profileImageUrl ?? '');
    _skill = worker?.skill ?? WorkersDummyData.skills.first;
    _availability = worker?.availability ?? WorkerAvailability.available;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _experienceController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final worker = Worker(
      id: widget.worker?.id ?? _generateId(),
      fullName: _nameController.text.trim(),
      phoneNumber: _phoneController.text.trim(),
      email: _emailController.text.trim(),
      category: _skill,
      experienceYears: int.parse(_experienceController.text.trim()),
      profileImageUrl: _imageUrlController.text.trim(),
      availability: _availability,
      rating: widget.worker?.rating ?? 4.5,
      totalJobsCompleted: widget.worker?.totalJobsCompleted ?? 0,
      currentActiveJobs: widget.worker?.currentActiveJobs ?? 0,
    );

    Navigator.pop(context, worker);
  }

  String _generateId() {
    return 'WRK-${DateTime.now().millisecondsSinceEpoch}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  widget.isEditing ? 'Edit Worker' : 'Add Worker',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  widget.isEditing
                      ? 'Update the worker profile details below.'
                      : 'Fill in the details to add a new worker.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 24),
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Full Name',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Full name is required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _phoneController,
                  decoration: const InputDecoration(
                    labelText: 'Phone Number',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.phone,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Phone number is required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _emailController,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Email is required';
                    }
                    if (!value.contains('@')) {
                      return 'Enter a valid email';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: _skill,
                  decoration: const InputDecoration(
                    labelText: 'Skill',
                    border: OutlineInputBorder(),
                  ),
                  items: WorkersDummyData.skills
                      .map(
                        (skill) => DropdownMenuItem(
                          value: skill,
                          child: Text(skill),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _skill = value);
                    }
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _experienceController,
                  decoration: const InputDecoration(
                    labelText: 'Experience (Years)',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Experience is required';
                    }
                    final years = int.tryParse(value.trim());
                    if (years == null || years < 0) {
                      return 'Enter valid years of experience';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _imageUrlController,
                  decoration: const InputDecoration(
                    labelText: 'Profile Image URL',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Profile image URL is required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<WorkerAvailability>(
                  initialValue: _availability,
                  decoration: const InputDecoration(
                    labelText: 'Availability Status',
                    border: OutlineInputBorder(),
                  ),
                  items: WorkerAvailability.values
                      .map(
                        (status) => DropdownMenuItem(
                          value: status,
                          child: Text(status.label),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _availability = value);
                    }
                  },
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancel'),
                    ),
                    const SizedBox(width: 12),
                    FilledButton(
                      onPressed: _submit,
                      child: Text(
                        widget.isEditing ? 'Save Changes' : 'Add Worker',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
