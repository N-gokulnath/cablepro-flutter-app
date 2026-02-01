/// Customer form screen for adding and editing customers
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/colors.dart';
import '../../../core/utils/validators.dart';
import '../../../data/models/customer_model.dart';
import '../../providers/customer_provider.dart';
import '../../providers/auth_provider.dart';

/// Customer form screen
class CustomerFormScreen extends ConsumerStatefulWidget {
  final String? customerId;

  const CustomerFormScreen({super.key, this.customerId});

  bool get isEditing => customerId != null;

  @override
  ConsumerState<CustomerFormScreen> createState() => _CustomerFormScreenState();
}

class _CustomerFormScreenState extends ConsumerState<CustomerFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _altPhoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _addressController = TextEditingController();
  final _landmarkController = TextEditingController();
  final _stbNumberController = TextEditingController();
  final _packageController = TextEditingController();
  final _monthlyChargeController = TextEditingController();

  CustomerStatus _status = CustomerStatus.active;
  DateTime? _installationDate;
  bool _isLoading = false;
  Customer? _existingCustomer;

  @override
  void initState() {
    super.initState();
    if (widget.isEditing) {
      _loadCustomer();
    }
  }

  void _loadCustomer() {
    // Get from selected customer provider or load from Firestore
    final selected = ref.read(selectedCustomerProvider);
    if (selected != null && selected.id.toString() == widget.customerId) {
      _populateForm(selected);
    }
  }

  void _populateForm(Customer customer) {
    _existingCustomer = customer;
    _nameController.text = customer.name;
    _phoneController.text = customer.phone;
    _altPhoneController.text = customer.altPhone ?? '';
    _emailController.text = customer.email ?? '';
    _addressController.text = customer.address;
    _landmarkController.text = customer.landmark ?? '';
    _stbNumberController.text = customer.stbNumber;
    _packageController.text = customer.package ?? '';
    _monthlyChargeController.text = customer.monthlyCharge.toStringAsFixed(0);
    _status = customer.status;
    _installationDate = customer.installationDate;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _altPhoneController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _landmarkController.dispose();
    _stbNumberController.dispose();
    _packageController.dispose();
    _monthlyChargeController.dispose();
    super.dispose();
  }

  Future<void> _saveCustomer() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final currentUser = ref.read(currentUserProvider);

    final customer = Customer(
      id: _existingCustomer?.id,
      name: _nameController.text.trim(),
      phone: _phoneController.text.trim(),
      altPhone: _altPhoneController.text.trim().isEmpty ? null : _altPhoneController.text.trim(),
      email: _emailController.text.trim().isEmpty ? null : _emailController.text.trim(),
      address: _addressController.text.trim(),
      landmark: _landmarkController.text.trim().isEmpty ? null : _landmarkController.text.trim(),
      stbNumber: _stbNumberController.text.trim(),
      package: _packageController.text.trim().isEmpty ? null : _packageController.text.trim(),
      monthlyCharge: double.tryParse(_monthlyChargeController.text) ?? 0,
      installationDate: _installationDate,
      status: _status,
      operatorId: currentUser?.id,
      createdAt: _existingCustomer?.createdAt ?? DateTime.now(),
      updatedAt: DateTime.now(),
    );

    bool success;
    if (widget.isEditing) {
      success = await ref.read(customerListProvider.notifier).updateCustomer(
        int.parse(widget.customerId!),
        customer,
      );
    } else {
      success = await ref.read(customerListProvider.notifier).addCustomer(customer);
    }

    setState(() => _isLoading = false);

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.isEditing ? 'Customer updated' : 'Customer added'),
          backgroundColor: AppColors.success,
        ),
      );
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'Edit Customer' : 'Add Customer'),
        actions: [
          if (_isLoading)
            const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            )
          else
            TextButton.icon(
              onPressed: _saveCustomer,
              icon: const Icon(Icons.check),
              label: const Text('Save'),
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Personal Information Section
            _buildSectionHeader(theme, 'Personal Information'),
            const SizedBox(height: 12),

            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Customer Name *',
                prefixIcon: Icon(Icons.person_outline),
              ),
              textCapitalization: TextCapitalization.words,
              validator: (v) => Validators.required(v, 'Name'),
              enabled: !_isLoading,
            ),
            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _phoneController,
                    decoration: const InputDecoration(
                      labelText: 'Phone Number *',
                      prefixIcon: Icon(Icons.phone_outlined),
                    ),
                    keyboardType: TextInputType.phone,
                    validator: (v) => Validators.phone(v),
                    enabled: !_isLoading,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextFormField(
                    controller: _altPhoneController,
                    decoration: const InputDecoration(
                      labelText: 'Alt Phone',
                      prefixIcon: Icon(Icons.phone_outlined),
                    ),
                    keyboardType: TextInputType.phone,
                    enabled: !_isLoading,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _emailController,
              decoration: const InputDecoration(
                labelText: 'Email',
                prefixIcon: Icon(Icons.email_outlined),
              ),
              keyboardType: TextInputType.emailAddress,
              validator: (v) => v?.isEmpty ?? true ? null : Validators.email(v),
              enabled: !_isLoading,
            ),
            const SizedBox(height: 24),

            // Address Section
            _buildSectionHeader(theme, 'Address'),
            const SizedBox(height: 12),

            TextFormField(
              controller: _addressController,
              decoration: const InputDecoration(
                labelText: 'Address *',
                prefixIcon: Icon(Icons.location_on_outlined),
              ),
              maxLines: 2,
              textCapitalization: TextCapitalization.sentences,
              validator: (v) => Validators.required(v, 'Address'),
              enabled: !_isLoading,
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _landmarkController,
              decoration: const InputDecoration(
                labelText: 'Landmark',
                prefixIcon: Icon(Icons.place_outlined),
              ),
              textCapitalization: TextCapitalization.sentences,
              enabled: !_isLoading,
            ),
            const SizedBox(height: 24),

            // Subscription Section
            _buildSectionHeader(theme, 'Subscription Details'),
            const SizedBox(height: 12),

            TextFormField(
              controller: _stbNumberController,
              decoration: const InputDecoration(
                labelText: 'STB Number *',
                prefixIcon: Icon(Icons.tv_outlined),
                hintText: 'e.g., STB-12345678',
              ),
              textCapitalization: TextCapitalization.characters,
              validator: (v) => Validators.stbNumber(v),
              enabled: !_isLoading,
            ),
            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _packageController,
                    decoration: const InputDecoration(
                      labelText: 'Package',
                      prefixIcon: Icon(Icons.subscriptions_outlined),
                    ),
                    enabled: !_isLoading,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextFormField(
                    controller: _monthlyChargeController,
                    decoration: const InputDecoration(
                      labelText: 'Monthly Charge *',
                      prefixIcon: Icon(Icons.currency_rupee),
                    ),
                    keyboardType: TextInputType.number,
                    validator: (v) => Validators.amount(v),
                    enabled: !_isLoading,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Installation date picker
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.calendar_today_outlined),
              title: const Text('Installation Date'),
              subtitle: Text(
                _installationDate != null
                    ? '${_installationDate!.day}/${_installationDate!.month}/${_installationDate!.year}'
                    : 'Not set',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: _isLoading ? null : _pickInstallationDate,
            ),
            const SizedBox(height: 16),

            // Status dropdown
            DropdownButtonFormField<CustomerStatus>(
              value: _status,
              decoration: const InputDecoration(
                labelText: 'Status',
                prefixIcon: Icon(Icons.info_outline),
              ),
              items: CustomerStatus.values.map((status) {
                return DropdownMenuItem(
                  value: status,
                  child: Row(
                    children: [
                      Icon(
                        Icons.circle,
                        size: 12,
                        color: _getStatusColor(status),
                      ),
                      const SizedBox(width: 8),
                      Text(status.name.toUpperCase()),
                    ],
                  ),
                );
              }).toList(),
              onChanged: _isLoading ? null : (value) {
                if (value != null) setState(() => _status = value);
              },
            ),
            const SizedBox(height: 32),

            // Save button (for keyboard users)
            FilledButton.icon(
              onPressed: _isLoading ? null : _saveCustomer,
              icon: _isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.check),
              label: Text(widget.isEditing ? 'Update Customer' : 'Add Customer'),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(ThemeData theme, String title) {
    return Text(
      title,
      style: theme.textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.bold,
        color: AppColors.primary,
      ),
    );
  }

  Future<void> _pickInstallationDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _installationDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => _installationDate = picked);
    }
  }

  Color _getStatusColor(CustomerStatus status) {
    switch (status) {
      case CustomerStatus.active:
        return AppColors.success;
      case CustomerStatus.inactive:
        return AppColors.warning;
    }
  }
}
