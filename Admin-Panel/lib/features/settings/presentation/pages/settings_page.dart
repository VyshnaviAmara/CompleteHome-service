import 'package:admin_panel/core/constants/app_constants.dart';
import 'package:admin_panel/features/settings/data/settings_repository.dart';
import 'package:admin_panel/features/settings/models/app_settings.dart';
import 'package:admin_panel/features/settings/models/system_info.dart';
import 'package:admin_panel/features/settings/presentation/widgets/image_url_preview.dart';
import 'package:admin_panel/features/settings/presentation/widgets/settings_card.dart';
import 'package:admin_panel/features/workers/models/worker_availability.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final _formKey = GlobalKey<FormState>();
  final SettingsRepository _repository = SettingsRepository();

  late final Stream<AppSettings> _settingsStream;
  late final Stream<SystemInfo> _systemInfoStream;

  bool _formInitialized = false;
  bool _isSaving = false;

  late TextEditingController _adminNameController;
  late TextEditingController _adminEmailController;
  late TextEditingController _adminPhoneController;
  late TextEditingController _profilePictureUrlController;
  late TextEditingController _companyNameController;
  late TextEditingController _supportEmailController;
  late TextEditingController _supportPhoneController;
  late TextEditingController _businessAddressController;
  late TextEditingController _maxBookingsPerDayController;

  bool _allowSameDayBooking = true;
  String _workingHoursStart = '09:00';
  String _workingHoursEnd = '18:00';
  WorkerAvailability _defaultWorkerStatus = WorkerAvailability.available;
  bool _newBookingNotifications = true;
  bool _cancellationNotifications = true;
  bool _workerAssignmentNotifications = false;

  @override
  void initState() {
    super.initState();
    _settingsStream = _repository.watchAdminSettings();
    _systemInfoStream = _repository.watchSystemInfo();
    _initEmptyControllers();
  }

  void _initEmptyControllers() {
    _adminNameController = TextEditingController();
    _adminEmailController = TextEditingController();
    _adminPhoneController = TextEditingController();
    _profilePictureUrlController = TextEditingController();
    _companyNameController = TextEditingController();
    _supportEmailController = TextEditingController();
    _supportPhoneController = TextEditingController();
    _businessAddressController = TextEditingController();
    _maxBookingsPerDayController = TextEditingController();
  }

  void _applySettingsToForm(AppSettings settings) {
    _adminNameController.text = settings.adminName;
    _adminEmailController.text = settings.adminEmail;
    _adminPhoneController.text = settings.adminPhone;
    _profilePictureUrlController.text = settings.profilePictureUrl;
    _companyNameController.text = settings.companyName;
    _supportEmailController.text = settings.supportEmail;
    _supportPhoneController.text = settings.supportPhone;
    _businessAddressController.text = settings.businessAddress;
    _maxBookingsPerDayController.text = settings.maxBookingsPerDay.toString();

    _allowSameDayBooking = settings.allowSameDayBooking;
    _workingHoursStart = settings.workingHoursStart;
    _workingHoursEnd = settings.workingHoursEnd;
    _defaultWorkerStatus = settings.defaultWorkerStatus;
    _newBookingNotifications = settings.newBookingNotifications;
    _cancellationNotifications = settings.bookingCancellationNotifications;
    _workerAssignmentNotifications = settings.workerAssignmentNotifications;
  }

  @override
  void dispose() {
    _adminNameController.dispose();
    _adminEmailController.dispose();
    _adminPhoneController.dispose();
    _profilePictureUrlController.dispose();
    _companyNameController.dispose();
    _supportEmailController.dispose();
    _supportPhoneController.dispose();
    _businessAddressController.dispose();
    _maxBookingsPerDayController.dispose();
    super.dispose();
  }

  AppSettings _settingsFromForm() {
    return AppSettings(
      adminName: _adminNameController.text.trim(),
      adminEmail: _adminEmailController.text.trim(),
      adminPhone: _adminPhoneController.text.trim(),
      profilePictureUrl: _profilePictureUrlController.text.trim(),
      companyName: _companyNameController.text.trim(),
      supportEmail: _supportEmailController.text.trim(),
      supportPhone: _supportPhoneController.text.trim(),
      businessAddress: _businessAddressController.text.trim(),
      allowSameDayBooking: _allowSameDayBooking,
      maxBookingsPerDay: int.parse(_maxBookingsPerDayController.text.trim()),
      workingHoursStart: _workingHoursStart,
      workingHoursEnd: _workingHoursEnd,
      defaultWorkerStatus: _defaultWorkerStatus,
      newBookingNotifications: _newBookingNotifications,
      bookingCancellationNotifications: _cancellationNotifications,
      workerAssignmentNotifications: _workerAssignmentNotifications,
    );
  }

  Future<void> _saveChanges() async {
    if (!_formKey.currentState!.validate() || _isSaving) return;

    setState(() => _isSaving = true);

    try {
      await _repository.saveAdminSettings(_settingsFromForm());
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Settings saved successfully.')),
      );
    } on SettingsRepositoryException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message)),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Future<void> _pickTime({required bool isStart}) async {
    final initial = _parseTimeOfDay(
      isStart ? _workingHoursStart : _workingHoursEnd,
    );
    final picked = await showTimePicker(
      context: context,
      initialTime: initial,
    );
    if (picked == null || !mounted) return;

    setState(() {
      final formatted = _formatTimeOfDay(picked);
      if (isStart) {
        _workingHoursStart = formatted;
      } else {
        _workingHoursEnd = formatted;
      }
    });
  }

  TimeOfDay _parseTimeOfDay(String value) {
    final parts = value.split(':');
    if (parts.length == 2) {
      final hour = int.tryParse(parts[0]);
      final minute = int.tryParse(parts[1]);
      if (hour != null && minute != null) {
        return TimeOfDay(hour: hour.clamp(0, 23), minute: minute.clamp(0, 59));
      }
    }
    return const TimeOfDay(hour: 9, minute: 0);
  }

  String _formatTimeOfDay(TimeOfDay time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  String _displayTime(String value) {
    final time = _parseTimeOfDay(value);
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute $period';
  }

  void _showChangePasswordDialog() {
    final currentController = TextEditingController();
    final newController = TextEditingController();
    final confirmController = TextEditingController();

    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Change Password'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: currentController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Current Password',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: newController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'New Password',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: confirmController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Confirm New Password',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Password change is not available yet. Authentication is not implemented.',
                    ),
                  ),
                );
              },
              child: const Text('Update Password'),
            ),
          ],
        );
      },
    ).whenComplete(() {
      currentController.dispose();
      newController.dispose();
      confirmController.dispose();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: StreamBuilder<AppSettings>(
        stream: _settingsStream,
        builder: (context, settingsSnapshot) {
          if (settingsSnapshot.hasError) {
            return _SettingsMessage(
              icon: Icons.error_outline,
              message: 'Could not load settings: ${settingsSnapshot.error}',
            );
          }

          if (!settingsSnapshot.hasData) {
            return const _SettingsMessage(
              icon: Icons.hourglass_empty,
              message: 'Loading settings...',
              showProgress: true,
            );
          }

          if (!_formInitialized) {
            _applySettingsToForm(settingsSnapshot.data!);
            _formInitialized = true;
          }

          return Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Settings',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Configure admin panel and application preferences.',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 24),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final isDesktop = constraints.maxWidth >=
                        AppConstants.desktopBreakpoint;

                    final leftColumn = Column(
                      children: [
                        _buildAdminProfileCard(),
                        const SizedBox(height: 24),
                        _buildBusinessInformationCard(),
                        const SizedBox(height: 24),
                        _buildBookingSettingsCard(),
                      ],
                    );

                    final rightColumn = Column(
                      children: [
                        _buildWorkerSettingsCard(),
                        const SizedBox(height: 24),
                        _buildNotificationSettingsCard(),
                        const SizedBox(height: 24),
                        _buildSystemInformationCard(),
                      ],
                    );

                    if (isDesktop) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: leftColumn),
                          const SizedBox(width: 24),
                          Expanded(child: rightColumn),
                        ],
                      );
                    }

                    return Column(
                      children: [
                        _buildAdminProfileCard(),
                        const SizedBox(height: 24),
                        _buildBusinessInformationCard(),
                        const SizedBox(height: 24),
                        _buildBookingSettingsCard(),
                        const SizedBox(height: 24),
                        _buildWorkerSettingsCard(),
                        const SizedBox(height: 24),
                        _buildNotificationSettingsCard(),
                        const SizedBox(height: 24),
                        _buildSystemInformationCard(),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 32),
                Align(
                  alignment: Alignment.centerRight,
                  child: FilledButton.icon(
                    onPressed: _isSaving ? null : _saveChanges,
                    icon: _isSaving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.save_outlined),
                    label: Text(_isSaving ? 'Saving...' : 'Save Changes'),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildAdminProfileCard() {
    return SettingsCard(
      title: 'Admin Profile',
      subtitle: 'Manage your administrator account details.',
      child: Column(
        children: [
          TextFormField(
            controller: _adminNameController,
            decoration: const InputDecoration(
              labelText: 'Admin Name',
              border: OutlineInputBorder(),
            ),
            validator: _requiredValidator('Admin name'),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _adminEmailController,
            decoration: const InputDecoration(
              labelText: 'Email',
              border: OutlineInputBorder(),
            ),
            keyboardType: TextInputType.emailAddress,
            validator: _emailValidator,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _adminPhoneController,
            decoration: const InputDecoration(
              labelText: 'Phone Number',
              border: OutlineInputBorder(),
            ),
            keyboardType: TextInputType.phone,
            validator: _requiredValidator('Phone number'),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _profilePictureUrlController,
            decoration: const InputDecoration(
              labelText: 'Profile Picture URL',
              border: OutlineInputBorder(),
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 16),
          ImageUrlPreview(
            imageUrl: _profilePictureUrlController.text,
            label: 'Profile Picture Preview',
            height: 120,
            fit: BoxFit.cover,
          ),
          const SizedBox(height: 16),
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              onPressed: _showChangePasswordDialog,
              icon: const Icon(Icons.lock_outline),
              label: const Text('Change Password'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBusinessInformationCard() {
    return SettingsCard(
      title: 'Business Information',
      subtitle: 'Company details shown to customers and support.',
      child: Column(
        children: [
          TextFormField(
            controller: _companyNameController,
            decoration: const InputDecoration(
              labelText: 'Company Name',
              border: OutlineInputBorder(),
            ),
            validator: _requiredValidator('Company name'),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _supportEmailController,
            decoration: const InputDecoration(
              labelText: 'Support Email',
              border: OutlineInputBorder(),
            ),
            keyboardType: TextInputType.emailAddress,
            validator: _emailValidator,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _supportPhoneController,
            decoration: const InputDecoration(
              labelText: 'Support Phone Number',
              border: OutlineInputBorder(),
            ),
            keyboardType: TextInputType.phone,
            validator: _requiredValidator('Support phone number'),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _businessAddressController,
            decoration: const InputDecoration(
              labelText: 'Business Address',
              border: OutlineInputBorder(),
            ),
            maxLines: 2,
            validator: _requiredValidator('Business address'),
          ),
        ],
      ),
    );
  }

  Widget _buildBookingSettingsCard() {
    return SettingsCard(
      title: 'Booking Settings',
      subtitle: 'Configure booking availability and working hours.',
      child: Column(
        children: [
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Allow Same Day Booking'),
            subtitle: const Text('Customers can book services for today.'),
            value: _allowSameDayBooking,
            onChanged: (value) {
              setState(() => _allowSameDayBooking = value);
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _maxBookingsPerDayController,
            decoration: const InputDecoration(
              labelText: 'Maximum Bookings Per Day',
              border: OutlineInputBorder(),
            ),
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Maximum bookings per day is required';
              }
              final count = int.tryParse(value.trim());
              if (count == null || count <= 0) {
                return 'Enter a valid number greater than 0';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _TimePickerField(
                  label: 'Working Hours Start Time',
                  displayValue: _displayTime(_workingHoursStart),
                  onTap: () => _pickTime(isStart: true),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _TimePickerField(
                  label: 'Working Hours End Time',
                  displayValue: _displayTime(_workingHoursEnd),
                  onTap: () => _pickTime(isStart: false),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildWorkerSettingsCard() {
    return SettingsCard(
      title: 'Worker Settings',
      subtitle: 'Default status applied to new workers.',
      child: DropdownButtonFormField<WorkerAvailability>(
        initialValue: _defaultWorkerStatus,
        decoration: const InputDecoration(
          labelText: 'Default Worker Status',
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
          if (value == null) return;
          setState(() => _defaultWorkerStatus = value);
        },
      ),
    );
  }

  Widget _buildNotificationSettingsCard() {
    final colorScheme = Theme.of(context).colorScheme;

    return SettingsCard(
      title: 'Notification Settings',
      subtitle: 'Choose which alerts you want to receive.',
      child: Column(
        children: [
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('New Booking Notifications'),
            subtitle: const Text('Get notified when a new booking is placed.'),
            value: _newBookingNotifications,
            onChanged: (value) {
              setState(() => _newBookingNotifications = value);
            },
          ),
          Divider(color: colorScheme.outlineVariant),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Worker Assignment Notifications'),
            subtitle: const Text('Get notified when a worker is assigned.'),
            value: _workerAssignmentNotifications,
            onChanged: (value) {
              setState(() => _workerAssignmentNotifications = value);
            },
          ),
          Divider(color: colorScheme.outlineVariant),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Booking Cancellation Notifications'),
            subtitle: const Text('Get notified when a booking is cancelled.'),
            value: _cancellationNotifications,
            onChanged: (value) {
              setState(() => _cancellationNotifications = value);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSystemInformationCard() {
    return SettingsCard(
      title: 'System Information',
      subtitle: 'Read-only application and platform details.',
      child: StreamBuilder<SystemInfo>(
        stream: _systemInfoStream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Text(
              'Could not load system information: ${snapshot.error}',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.error,
                  ),
            );
          }

          if (!snapshot.hasData) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: CircularProgressIndicator(),
              ),
            );
          }

          final info = snapshot.data!;

          return Column(
            children: [
              _ReadOnlyInfoRow(label: 'App Name', value: info.appName),
              _ReadOnlyInfoRow(label: 'App Version', value: info.appVersion),
              _ReadOnlyInfoRow(
                label: 'Firebase Project ID',
                value: info.firebaseProjectId,
              ),
              _ReadOnlyInfoRow(
                label: 'Total Services',
                value: info.totalServices.toString(),
              ),
              _ReadOnlyInfoRow(
                label: 'Total Workers',
                value: info.totalWorkers.toString(),
              ),
              _ReadOnlyInfoRow(
                label: 'Total Customers',
                value: info.totalCustomers.toString(),
              ),
              _ReadOnlyInfoRow(
                label: 'Total Bookings',
                value: info.totalBookings.toString(),
              ),
            ],
          );
        },
      ),
    );
  }

  String? Function(String?) _requiredValidator(String fieldName) {
    return (value) {
      if (value == null || value.trim().isEmpty) {
        return '$fieldName is required';
      }
      return null;
    };
  }

  String? _emailValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email is required';
    }
    if (!value.contains('@')) {
      return 'Enter a valid email';
    }
    return null;
  }
}

class _TimePickerField extends StatelessWidget {
  const _TimePickerField({
    required this.label,
    required this.displayValue,
    required this.onTap,
  });

  final String label;
  final String displayValue;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(4),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          suffixIcon: const Icon(Icons.schedule_outlined),
        ),
        child: Text(displayValue),
      ),
    );
  }
}

class _ReadOnlyInfoRow extends StatelessWidget {
  const _ReadOnlyInfoRow({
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
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsMessage extends StatelessWidget {
  const _SettingsMessage({
    required this.icon,
    required this.message,
    this.showProgress = false,
  });

  final IconData icon;
  final String message;
  final bool showProgress;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 48),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (showProgress)
              const CircularProgressIndicator()
            else
              Icon(icon, size: 48, color: colorScheme.onSurfaceVariant),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
        ),
      ),
    );
  }
}
