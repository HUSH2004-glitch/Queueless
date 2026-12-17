import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/l10n/localized_text.dart';
import 'package:mobile/core/network/api_exception.dart';
import 'package:mobile/features/business_profile/application/business_profile_provider.dart';
import 'package:mobile/features/business_profile/data/owner_business.dart';
import 'package:mobile/shared/widgets/error_state.dart';

class BusinessProfileScreen extends ConsumerStatefulWidget {
  const BusinessProfileScreen({required this.business, super.key});

  final OwnerBusiness? business;

  @override
  ConsumerState<BusinessProfileScreen> createState() =>
      _BusinessProfileScreenState();
}

class _BusinessProfileScreenState extends ConsumerState<BusinessProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _nameUrController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _descriptionUrController;
  late final TextEditingController _addressController;
  late final TextEditingController _phoneController;
  late String _category;
  bool _savingBusiness = false;

  @override
  void initState() {
    super.initState();
    final business = widget.business;
    _nameController = TextEditingController(text: business?.name ?? '');
    _nameUrController = TextEditingController(text: business?.nameUr ?? '');
    _descriptionController = TextEditingController(
      text: business?.description ?? '',
    );
    _descriptionUrController = TextEditingController(
      text: business?.descriptionUr ?? '',
    );
    _addressController = TextEditingController(text: business?.address ?? '');
    _phoneController = TextEditingController(text: business?.phone ?? '');
    _category = business?.category ?? 'OTHER';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _nameUrController.dispose();
    _descriptionController.dispose();
    _descriptionUrController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final languageCode = Localizations.localeOf(context).languageCode;
    final business = widget.business;
    final services = business == null
        ? null
        : ref.watch(managedServicesProvider(business.id));
    return ListView(
      key: const PageStorageKey('business-profile'),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        Text(
          business == null
              ? strings.businessCreateTitle
              : strings.businessEditTitle,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        if (business == null) ...[
          const SizedBox(height: 8),
          Text(strings.businessSetupHint),
        ],
        const SizedBox(height: 16),
        _buildBusinessForm(strings, business),
        if (business != null) ...[
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: Text(
                  strings.businessServices,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              FilledButton.tonalIcon(
                key: const Key('add-service'),
                onPressed: () => _editService(strings, business, null),
                icon: const Icon(Icons.add),
                label: Text(strings.addService),
              ),
            ],
          ),
          const SizedBox(height: 8),
          services == null
              ? const Center(child: CircularProgressIndicator())
              : services.when(
                  loading: () => const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: CircularProgressIndicator(),
                    ),
                  ),
                  error: (error, stackTrace) => ErrorState(
                    message: error is ApiException
                        ? error.localizedMessage(strings)
                        : strings.serverError,
                    onRetry: () =>
                        ref.invalidate(managedServicesProvider(business.id)),
                  ),
                  data: (items) => items.isEmpty
                      ? Padding(
                          padding: const EdgeInsets.symmetric(vertical: 20),
                          child: Text(strings.noManagedServices),
                        )
                      : Column(
                          children: [
                            for (final service in items)
                              Card(
                                child: ListTile(
                                  key: Key('managed-service-${service.id}'),
                                  title: Text(
                                    localizedText(
                                      english: service.name,
                                      urdu: service.nameUr,
                                      languageCode: languageCode,
                                    ),
                                  ),
                                  subtitle: Text(
                                    strings.serviceDuration(
                                      service.expectedDurationMin,
                                    ),
                                  ),
                                  leading: Icon(
                                    service.isActive
                                        ? Icons.check_circle_outline
                                        : Icons.pause_circle_outline,
                                  ),
                                  trailing: Switch(
                                    key: Key('service-active-${service.id}'),
                                    value: service.isActive,
                                    onChanged: (active) => _setServiceActive(
                                      strings,
                                      business,
                                      service,
                                      active,
                                    ),
                                  ),
                                  onTap: () =>
                                      _editService(strings, business, service),
                                ),
                              ),
                          ],
                        ),
                ),
        ],
      ],
    );
  }

  Widget _buildBusinessForm(AppLocalizations strings, OwnerBusiness? business) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            key: const Key('business-name'),
            controller: _nameController,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              labelText: strings.businessNameField,
              border: const OutlineInputBorder(),
            ),
            validator: (value) => value == null || value.trim().isEmpty
                ? strings.businessNameRequired
                : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            key: const Key('business-name-ur'),
            controller: _nameUrController,
            textDirection: TextDirection.rtl,
            decoration: InputDecoration(
              labelText: strings.businessNameUrField,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            key: const Key('business-category'),
            initialValue: _category,
            decoration: InputDecoration(
              labelText: strings.businessCategoryField,
              border: const OutlineInputBorder(),
            ),
            items: [
              for (final value in const [
                'BARBER',
                'SALON',
                'CLINIC',
                'REPAIR',
                'GOVERNMENT',
                'OTHER',
              ])
                DropdownMenuItem(
                  value: value,
                  child: Text(_categoryLabel(strings, value)),
                ),
            ],
            onChanged: _savingBusiness
                ? null
                : (value) => setState(() => _category = value ?? _category),
          ),
          const SizedBox(height: 12),
          TextFormField(
            key: const Key('business-description'),
            controller: _descriptionController,
            minLines: 2,
            maxLines: 3,
            decoration: InputDecoration(
              labelText: strings.businessDescriptionField,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextFormField(
            key: const Key('business-description-ur'),
            controller: _descriptionUrController,
            textDirection: TextDirection.rtl,
            minLines: 2,
            maxLines: 3,
            decoration: InputDecoration(
              labelText: strings.businessDescriptionUrField,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextFormField(
            key: const Key('business-address'),
            controller: _addressController,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              labelText: strings.businessAddressField,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextFormField(
            key: const Key('business-phone'),
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.done,
            decoration: InputDecoration(
              labelText: strings.businessPhoneField,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 56,
            child: FilledButton(
              key: const Key('save-business'),
              onPressed: _savingBusiness
                  ? null
                  : () => _saveBusiness(strings, business),
              child: _savingBusiness
                  ? const SizedBox.square(
                      dimension: 22,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(
                      business == null
                          ? strings.createBusiness
                          : strings.saveBusiness,
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _saveBusiness(
    AppLocalizations strings,
    OwnerBusiness? business,
  ) async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _savingBusiness = true);
    final data = <String, Object?>{
      'name': _nameController.text.trim(),
      'name_ur': _nullable(_nameUrController.text),
      'category': _category,
      'description': _nullable(_descriptionController.text),
      'description_ur': _nullable(_descriptionUrController.text),
      'address': _nullable(_addressController.text),
      'phone': _nullable(_phoneController.text),
    };
    try {
      final repository = ref.read(businessProfileRepositoryProvider);
      if (business == null) {
        await repository.createBusiness(data);
      } else {
        await repository.updateBusiness(business.id, data);
        ref.invalidate(managedServicesProvider(business.id));
      }
      ref.invalidate(ownedBusinessProvider);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            business == null ? strings.businessCreated : strings.businessSaved,
          ),
        ),
      );
    } on ApiException catch (error) {
      if (!mounted) return;
      _showError(strings, error);
    } finally {
      if (mounted) setState(() => _savingBusiness = false);
    }
  }

  Future<void> _editService(
    AppLocalizations strings,
    OwnerBusiness business,
    ManagedService? service,
  ) async {
    final draft = await showDialog<_ServiceDraft>(
      context: context,
      builder: (context) => _ServiceEditorDialog(service: service),
    );
    if (draft == null) return;
    try {
      final repository = ref.read(businessProfileRepositoryProvider);
      if (service == null) {
        await repository.createService(business.id, {
          'name': draft.name,
          'name_ur': draft.nameUr,
          'expected_duration_min': draft.duration,
        });
      } else {
        await repository.updateService(service.id, {
          'name': draft.name,
          'name_ur': draft.nameUr,
          'expected_duration_min': draft.duration,
        });
      }
      ref.invalidate(managedServicesProvider(business.id));
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(strings.serviceSaved)));
    } on ApiException catch (error) {
      if (!mounted) return;
      _showError(strings, error);
    }
  }

  Future<void> _setServiceActive(
    AppLocalizations strings,
    OwnerBusiness business,
    ManagedService service,
    bool active,
  ) async {
    if (!active) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(strings.deactivateServiceTitle),
          content: Text(strings.deactivateServiceBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(strings.cancelAction),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(strings.confirmAction),
            ),
          ],
        ),
      );
      if (confirmed != true) return;
    }
    try {
      await ref.read(businessProfileRepositoryProvider).updateService(
        service.id,
        {'is_active': active},
      );
      ref.invalidate(managedServicesProvider(business.id));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            active ? strings.serviceSaved : strings.serviceDeactivated,
          ),
        ),
      );
    } on ApiException catch (error) {
      if (!mounted) return;
      _showError(strings, error);
    }
  }

  void _showError(AppLocalizations strings, ApiException error) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(error.localizedMessage(strings))));
  }

  String? _nullable(String value) {
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  String _categoryLabel(AppLocalizations strings, String category) {
    return switch (category) {
      'BARBER' => strings.categoryBarber,
      'SALON' => strings.categorySalon,
      'CLINIC' => strings.categoryClinic,
      'REPAIR' => strings.categoryRepair,
      'GOVERNMENT' => strings.categoryGovernment,
      _ => strings.categoryOther,
    };
  }
}

class _ServiceDraft {
  const _ServiceDraft(this.name, this.nameUr, this.duration);

  final String name;
  final String? nameUr;
  final int duration;
}

class _ServiceEditorDialog extends StatefulWidget {
  const _ServiceEditorDialog({required this.service});

  final ManagedService? service;

  @override
  State<_ServiceEditorDialog> createState() => _ServiceEditorDialogState();
}

class _ServiceEditorDialogState extends State<_ServiceEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _nameUrController;
  late final TextEditingController _durationController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.service?.name ?? '');
    _nameUrController = TextEditingController(text: widget.service?.nameUr ?? '');
    _durationController = TextEditingController(
      text: widget.service?.expectedDurationMin.toString() ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _nameUrController.dispose();
    _durationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(
        widget.service == null ? strings.addService : strings.editService,
      ),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              key: const Key('service-name'),
              controller: _nameController,
              decoration: InputDecoration(labelText: strings.serviceNameField),
              validator: (value) => value == null || value.trim().isEmpty
                  ? strings.serviceNameRequired
                  : null,
            ),
            TextFormField(
              key: const Key('service-name-ur'),
              controller: _nameUrController,
              textDirection: TextDirection.rtl,
              decoration: InputDecoration(labelText: strings.serviceNameUrField),
            ),
            TextFormField(
              key: const Key('service-duration'),
              controller: _durationController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: strings.serviceDurationField,
              ),
              validator: (value) {
                final duration = int.tryParse(value ?? '');
                return duration == null || duration <= 0
                    ? strings.serviceDurationInvalid
                    : null;
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(strings.cancelAction),
        ),
        FilledButton(
          key: const Key('save-service'),
          onPressed: () {
            if (!_formKey.currentState!.validate()) return;
            Navigator.pop(
              context,
                _ServiceDraft(
                _nameController.text.trim(),
                _nameUrController.text.trim().isEmpty ? null : _nameUrController.text.trim(),
                int.parse(_durationController.text),
              ),
            );
          },
          child: Text(strings.saveService),
        ),
      ],
    );
  }
}
