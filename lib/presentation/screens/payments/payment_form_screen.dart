/// Payment form screen matching HTML mockup (code5.html)
/// Features: Customer card, quick amount chips, payment method dropdown, receipt options
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/payment_model.dart';
import '../../../data/models/customer_model.dart';
import '../../providers/payment_provider.dart';
import '../../providers/customer_provider.dart';

/// Payment form screen
class PaymentFormScreen extends ConsumerStatefulWidget {
  final String? customerId;

  const PaymentFormScreen({super.key, this.customerId});

  @override
  ConsumerState<PaymentFormScreen> createState() => _PaymentFormScreenState();
}

class _PaymentFormScreenState extends ConsumerState<PaymentFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _referenceController = TextEditingController();

  Customer? _selectedCustomer;
  PaymentMethod _paymentMethod = PaymentMethod.cash;
  DateTime _paymentDate = DateTime.now();
  String _billingPeriod = '';
  bool _isLoading = false;
  bool _sendWhatsApp = true;
  bool _sendSms = false;

  // Quick amount buttons
  final List<int> _quickAmounts = [100, 200, 450, 500, 1000];

  @override
  void initState() {
    super.initState();
    _initCustomer();
    _initBillingPeriod();
  }

  void _initCustomer() {
    if (widget.customerId != null) {
      final customerState = ref.read(customerListProvider);
      _selectedCustomer = customerState.customers.firstWhere(
        (c) => c.id.toString() == widget.customerId,
        orElse: () => ref.read(selectedCustomerProvider) ?? customerState.customers.first,
      );
      if (_selectedCustomer != null) {
        _amountController.text = _selectedCustomer!.monthlyCharge.toStringAsFixed(0);
      }
    }
  }

  void _initBillingPeriod() {
    final now = DateTime.now();
    _billingPeriod = Formatters.monthYear(now);
  }

  @override
  void dispose() {
    _amountController.dispose();
    _referenceController.dispose();
    super.dispose();
  }

  Future<void> _savePayment() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCustomer == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a customer')),
      );
      return;
    }

    setState(() => _isLoading = true);

    final payment = Payment(
      id: DateTime.now().millisecondsSinceEpoch,
      customerId: _selectedCustomer!.id ?? 0,
      amount: double.parse(_amountController.text),
      paymentDate: _paymentDate,
      paymentMethod: _paymentMethod,
      billingPeriod: _billingPeriod,
      referenceId: _referenceController.text.trim().isEmpty ? null : _referenceController.text.trim(),
      createdAt: DateTime.now(),
    );

    final success = await ref.read(paymentListProvider.notifier).addPayment(payment);

    setState(() => _isLoading = false);

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Payment recorded successfully'),
          backgroundColor: AppColors.success,
        ),
      );
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      body: Column(
        children: [
          // Top Navigation Bar
          _buildTopBar(context, isDark),
          
          // Scrollable Content
          Expanded(
            child: Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 100),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Customer Selector Card
                    _buildCustomerCard(theme, isDark),
                    
                    // Payment Details Header
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
                      child: Text(
                        'Payment Details',
                        style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ),
                    
                    // Payment Date
                    _buildInputField(
                      context,
                      isDark,
                      label: 'Payment Date',
                      child: InkWell(
                        onTap: _isLoading ? null : _selectPaymentDate,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                          decoration: _inputDecoration(isDark),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  Formatters.date(_paymentDate),
                                  style: theme.textTheme.bodyLarge,
                                ),
                              ),
                              Icon(Icons.calendar_today, color: AppColors.textSecondaryLight),
                            ],
                          ),
                        ),
                      ),
                    ),
                    
                    // Amount Paid
                    _buildInputField(
                      context,
                      isDark,
                      label: 'Amount Paid',
                      child: Container(
                        decoration: _inputDecoration(isDark),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                              child: Text(
                                '₹',
                                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w500),
                              ),
                            ),
                            Expanded(
                              child: TextFormField(
                                controller: _amountController,
                                decoration: const InputDecoration(
                                  hintText: '0.00',
                                  border: InputBorder.none,
                                  contentPadding: EdgeInsets.symmetric(horizontal: 0, vertical: 16),
                                ),
                                keyboardType: TextInputType.number,
                                style: theme.textTheme.bodyLarge,
                                validator: (v) {
                                  if (v == null || v.isEmpty) return 'Amount is required';
                                  final amount = double.tryParse(v);
                                  if (amount == null || amount <= 0) return 'Invalid amount';
                                  return null;
                                },
                                enabled: !_isLoading,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    
                    // Quick Amount Chips
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: _quickAmounts.map((amount) {
                            final isSelected = _amountController.text == amount.toString();
                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: GestureDetector(
                                onTap: _isLoading ? null : () {
                                  setState(() {
                                    _amountController.text = amount.toString();
                                  });
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                  decoration: BoxDecoration(
                                    color: isSelected 
                                        ? AppColors.primary.withValues(alpha: 0.1) 
                                        : (isDark ? AppColors.cardDark : Colors.white),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: isSelected ? AppColors.primary : AppColors.dividerLight,
                                    ),
                                  ),
                                  child: Text(
                                    '₹$amount',
                                    style: TextStyle(
                                      color: isSelected ? AppColors.primary : null,
                                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                    
                    // Payment Method
                    _buildInputField(
                      context,
                      isDark,
                      label: 'Payment Method',
                      child: Container(
                        decoration: _inputDecoration(isDark),
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<PaymentMethod>(
                            value: _paymentMethod,
                            isExpanded: true,
                            icon: Icon(Icons.expand_more, color: AppColors.textSecondaryLight),
                            style: theme.textTheme.bodyLarge,
                            dropdownColor: isDark ? AppColors.cardDark : Colors.white,
                            items: PaymentMethod.values.map((method) {
                              String label;
                              switch (method) {
                                case PaymentMethod.cash:
                                  label = 'Cash';
                                  break;
                                case PaymentMethod.upi:
                                  label = 'UPI / GPay / PhonePe';
                                  break;
                                case PaymentMethod.card:
                                  label = 'Credit / Debit Card';
                                  break;
                                case PaymentMethod.transfer:
                                  label = 'Net Banking';
                                  break;
                                case PaymentMethod.cheque:
                                  label = 'Cheque';
                                  break;
                              }
                              return DropdownMenuItem(
                                value: method,
                                child: Text(label),
                              );
                            }).toList(),
                            onChanged: _isLoading ? null : (value) {
                              if (value != null) {
                                setState(() => _paymentMethod = value);
                              }
                            },
                          ),
                        ),
                      ),
                    ),
                    
                    // Billing Period
                    _buildInputField(
                      context,
                      isDark,
                      label: 'Billing Period',
                      child: InkWell(
                        onTap: _isLoading ? null : _selectBillingPeriod,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                          decoration: _inputDecoration(isDark),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  _billingPeriod,
                                  style: theme.textTheme.bodyLarge,
                                ),
                              ),
                              Icon(Icons.event_note, color: AppColors.textSecondaryLight),
                            ],
                          ),
                        ),
                      ),
                    ),
                    
                    // Receipt Options
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
                      child: Text(
                        'Send Receipt via:',
                        style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ),
                    
                    // WhatsApp option
                    _buildReceiptOption(
                      context,
                      isDark,
                      icon: Icons.chat,
                      iconColor: const Color(0xFF25D366),
                      label: 'WhatsApp',
                      value: _sendWhatsApp,
                      onChanged: (val) => setState(() => _sendWhatsApp = val ?? false),
                    ),
                    const SizedBox(height: 12),
                    
                    // SMS option
                    _buildReceiptOption(
                      context,
                      isDark,
                      icon: Icons.sms,
                      iconColor: Colors.blue,
                      label: 'SMS',
                      value: _sendSms,
                      onChanged: (val) => setState(() => _sendSms = val ?? false),
                    ),
                  ],
                ),
              ),
            ),
          ),
          
          // Sticky Footer Button
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? AppColors.backgroundDark : Colors.white,
              border: Border(
                top: BorderSide(color: isDark ? AppColors.dividerDark : AppColors.dividerLight),
              ),
            ),
            child: SafeArea(
              top: false,
              child: FilledButton(
                onPressed: _isLoading ? null : _savePayment,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: _isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Text(
                        'SAVE PAYMENT',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                          fontSize: 16,
                        ),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar(BuildContext context, bool isDark) {
    return Container(
      color: isDark ? AppColors.backgroundDark : Colors.white,
      child: SafeArea(
        bottom: false,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(color: isDark ? AppColors.dividerDark : AppColors.dividerLight),
            ),
          ),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back_ios),
                onPressed: () => context.pop(),
              ),
              Expanded(
                child: Text(
                  'Record Payment',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 48), // Balance spacer
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCustomerCard(ThemeData theme, bool isDark) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: InkWell(
        onTap: _isLoading ? null : _selectCustomer,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDark ? AppColors.cardDark : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: isDark ? AppColors.dividerDark : AppColors.dividerLight),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.02),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _selectedCustomer?.name ?? 'Select Customer',
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    if (_selectedCustomer != null) ...[
                      Text(
                        'ID: ${_selectedCustomer!.id} • ${_selectedCustomer!.package ?? 'Standard Plan'}',
                        style: theme.textTheme.bodySmall?.copyWith(color: AppColors.textSecondaryLight),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Pending: ${Formatters.currency(_selectedCustomer!.balance ?? 0)}',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ] else
                      Text(
                        'Tap to select a customer',
                        style: theme.textTheme.bodySmall?.copyWith(color: AppColors.textSecondaryLight),
                      ),
                  ],
                ),
              ),
              if (_selectedCustomer != null)
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.primary.withValues(alpha: 0.2), width: 2),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    _selectedCustomer!.name.isNotEmpty ? _selectedCustomer!.name[0].toUpperCase() : '?',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                    ),
                  ),
                )
              else
                Icon(Icons.chevron_right, color: AppColors.textSecondaryLight),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInputField(BuildContext context, bool isDark, {required String label, required Widget child}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w500,
              color: isDark ? Colors.white70 : AppColors.textPrimaryLight,
            ),
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }

  BoxDecoration _inputDecoration(bool isDark) {
    return BoxDecoration(
      color: isDark ? AppColors.cardDark : Colors.white,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: isDark ? AppColors.dividerDark : AppColors.dividerLight),
    );
  }

  Widget _buildReceiptOption(
    BuildContext context,
    bool isDark, {
    required IconData icon,
    required Color iconColor,
    required String label,
    required bool value,
    required Function(bool?) onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: _inputDecoration(isDark),
        child: Row(
          children: [
            Icon(icon, color: iconColor),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w500),
              ),
            ),
            SizedBox(
              width: 20,
              height: 20,
              child: Checkbox(
                value: value,
                onChanged: onChanged,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _selectCustomer() {
    final customerState = ref.read(customerListProvider);
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.9,
        expand: false,
        builder: (context, scrollController) => Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Select Customer',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
            Expanded(
              child: ListView.builder(
                controller: scrollController,
                itemCount: customerState.customers.length,
                itemBuilder: (context, index) {
                  final customer = customerState.customers[index];
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                      child: Text(
                        customer.name[0].toUpperCase(),
                        style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold),
                      ),
                    ),
                    title: Text(customer.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text('STB: ${customer.stbNumber}'),
                    trailing: Text(
                      Formatters.currency(customer.monthlyCharge),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    onTap: () {
                      setState(() {
                        _selectedCustomer = customer;
                        _amountController.text = customer.monthlyCharge.toStringAsFixed(0);
                      });
                      Navigator.pop(context);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _selectBillingPeriod() {
    final now = DateTime.now();
    final months = List.generate(12, (i) {
      final date = DateTime(now.year, now.month - i);
      return Formatters.monthYear(date);
    });

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'Select Billing Period',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
          ),
          ...months.take(6).map((month) => ListTile(
            title: Text(month),
            trailing: _billingPeriod == month ? Icon(Icons.check, color: AppColors.primary) : null,
            onTap: () {
              setState(() => _billingPeriod = month);
              Navigator.pop(context);
            },
          )),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Future<void> _selectPaymentDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _paymentDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => _paymentDate = picked);
    }
  }
}
