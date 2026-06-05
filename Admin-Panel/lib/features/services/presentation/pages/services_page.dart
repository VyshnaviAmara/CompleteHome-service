import 'package:admin_panel/features/services/data/service_repository.dart';

import 'package:admin_panel/features/services/models/service.dart';

import 'package:admin_panel/features/services/presentation/widgets/delete_confirmation_dialog.dart';

import 'package:admin_panel/features/services/presentation/widgets/service_form_dialog.dart';

import 'package:admin_panel/features/services/presentation/widgets/service_table.dart';

import 'package:flutter/material.dart';



class ServicesPage extends StatefulWidget {

  const ServicesPage({super.key});



  @override

  State<ServicesPage> createState() => _ServicesPageState();

}



class _ServicesPageState extends State<ServicesPage> {

  final ServiceRepository _repository = ServiceRepository();

  final TextEditingController _searchController = TextEditingController();



  List<Service> _services = [];

  String _searchQuery = '';

  bool _isLoading = true;

  String? _errorMessage;



  @override

  void initState() {

    super.initState();

    _loadServices();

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



  List<Service> get _filteredServices {

    if (_searchQuery.trim().isEmpty) return _services;



    final query = _searchQuery.trim().toLowerCase();

    return _services

        .where((service) => service.name.toLowerCase().contains(query))

        .toList();

  }



  Future<void> _loadServices() async {

    setState(() {

      _isLoading = true;

      _errorMessage = null;

    });



    try {

      final services = await _repository.fetchServices();

      if (!mounted) return;



      setState(() {

        _services = services;

        _isLoading = false;

      });

    } on ServiceRepositoryException catch (error) {

      if (!mounted) return;



      setState(() {

        _isLoading = false;

        _errorMessage = error.message;

      });

    } catch (error) {

      if (!mounted) return;



      setState(() {

        _isLoading = false;

        _errorMessage = 'An unexpected error occurred: $error';

      });

    }

  }



  Future<void> _handleAddService() async {
    final result = await ServiceFormDialog.show(context);
    if (result == null || !mounted) return;

    try {
      await _repository.addService(result);
      if (!mounted) return;

      await _loadServices();
      if (!mounted) return;

      final wasSaved =
          _services.any((service) => service.id == result.id);
      if (wasSaved) {
        _showSnackBar('Service "${result.name}" added successfully.');
      } else {
        _showSnackBar(
          'Service could not be confirmed in Firestore. Please retry.',
          isError: true,
        );
      }
    } on ServiceRepositoryException catch (error) {
      if (!mounted) return;
      _showSnackBar(error.message, isError: true);
    } catch (error) {
      if (!mounted) return;
      _showSnackBar('Failed to add service: $error', isError: true);
    }
  }



  Future<void> _handleEditService(Service service) async {

    final result = await ServiceFormDialog.show(context, service: service);

    if (result == null || !mounted) return;



    try {

      await _repository.updateService(result);

      if (!mounted) return;



      await _loadServices();

      if (!mounted) return;



      _showSnackBar('Service "${result.name}" updated successfully.');

    } on ServiceRepositoryException catch (error) {

      if (!mounted) return;

      _showSnackBar(error.message, isError: true);

    } catch (error) {

      if (!mounted) return;

      _showSnackBar('Failed to update service: $error', isError: true);

    }

  }



  Future<void> _handleDeleteService(Service service) async {

    final confirmed = await DeleteConfirmationDialog.show(

      context,

      title: 'Delete Service',

      message: 'Are you sure you want to delete this service?',

    );



    if (confirmed != true || !mounted) return;



    try {

      await _repository.deleteService(service.id);

      if (!mounted) return;



      await _loadServices();

      if (!mounted) return;



      _showSnackBar('Service "${service.name}" deleted.');

    } on ServiceRepositoryException catch (error) {

      if (!mounted) return;

      _showSnackBar(error.message, isError: true);

    } catch (error) {

      if (!mounted) return;

      _showSnackBar('Failed to delete service: $error', isError: true);

    }

  }



  void _showSnackBar(String message, {bool isError = false}) {

    ScaffoldMessenger.of(context).showSnackBar(

      SnackBar(

        content: Text(message),

        backgroundColor: isError ? Theme.of(context).colorScheme.error : null,

      ),

    );

  }



  @override

  Widget build(BuildContext context) {

    final theme = Theme.of(context);

    final colorScheme = theme.colorScheme;

    final filteredServices = _filteredServices;



    return SingleChildScrollView(

      padding: const EdgeInsets.all(24),

      child: Column(

        crossAxisAlignment: CrossAxisAlignment.start,

        children: [

          Text(

            'Services',

            style: theme.textTheme.headlineSmall?.copyWith(

              fontWeight: FontWeight.w600,

            ),

          ),

          const SizedBox(height: 8),

          Text(

            'Manage the services offered by your home services platform.',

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

                        onPressed: _isLoading ? null : _handleAddService,

                        icon: const Icon(Icons.add),

                        label: const Text('Add Service'),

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

                    onPressed: _isLoading ? null : _handleAddService,

                    icon: const Icon(Icons.add),

                    label: const Text('Add Service'),

                  ),

                ],

              );

            },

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

                            'All Services',

                            style: theme.textTheme.titleLarge?.copyWith(

                              fontWeight: FontWeight.w600,

                            ),

                          ),

                        ),

                        Text(

                          '${filteredServices.length} of ${_services.length}',

                          style: theme.textTheme.bodyMedium?.copyWith(

                            color: colorScheme.onSurfaceVariant,

                          ),

                        ),

                      ],

                    ),

                  ),

                  const Divider(height: 1),

                  Padding(

                    padding: const EdgeInsets.only(bottom: 8),

                    child: _buildServicesContent(filteredServices),

                  ),

                ],

              ),

            ),

          ),

        ],

      ),

    );

  }



  Widget _buildServicesContent(List<Service> filteredServices) {

    if (_isLoading) {

      return const Padding(

        padding: EdgeInsets.symmetric(vertical: 64),

        child: Center(child: CircularProgressIndicator()),

      );

    }



    if (_errorMessage != null) {

      return Padding(

        padding: const EdgeInsets.all(24),

        child: Center(

          child: Column(

            children: [

              Icon(

                Icons.error_outline,

                size: 48,

                color: Theme.of(context).colorScheme.error,

              ),

              const SizedBox(height: 12),

              Text(

                _errorMessage!,

                textAlign: TextAlign.center,

                style: Theme.of(context).textTheme.bodyMedium,

              ),

              const SizedBox(height: 16),

              FilledButton.icon(

                onPressed: _loadServices,

                icon: const Icon(Icons.refresh),

                label: const Text('Retry'),

              ),

            ],

          ),

        ),

      );

    }



    return ServiceTable(

      services: filteredServices,

      onEdit: _handleEditService,

      onDelete: _handleDeleteService,

    );

  }



  Widget _buildSearchField() {

    return TextField(

      controller: _searchController,

      decoration: InputDecoration(

        hintText: 'Search services by name...',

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


