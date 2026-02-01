/// Customer detail screen matching HTML mockup (code.html)
/// Features: Profile header, quick actions, outstanding balance card, payment history
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/colors.dart';
import '../../../core/utils/formatters.dart';
import '../../providers/customer_provider.dart';
import '../../routes/app_router.dart';

/// Customer detail screen
class CustomerDetailScreen extends ConsumerWidget {
  final String customerId;

  const CustomerDetailScreen({super.key, required this.customerId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final customer = ref.watch(selectedCustomerProvider);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    if (customer == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Customer Details')),
        body: const Center(child: Text('Customer not found')),
      );
    }

    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      body: Stack(
        children: [
          // Scrollable content
          CustomScrollView(
            slivers: [
              // Top Navigation Bar
              SliverToBoxAdapter(
                child: _buildTopBar(context, isDark),
              ),
              
              // Profile Header
              SliverToBoxAdapter(
                child: _buildProfileHeader(context, theme, isDark),
              ),
              
              // Outstanding Balance Card
              SliverToBoxAdapter(
                child: _buildBalanceCard(context, theme, isDark),
              ),
              
              // Subscription Details
              SliverToBoxAdapter(
                child: _buildSection(
                  context,
                  theme,
                  isDark,
                  title: 'Subscription Details',
                  icon: Icons.settings_input_component,
                  children: [
                    _buildInfoRow(
                      context,
                      icon: Icons.tv,
                      label: 'STB Number',
                      value: customer.stbNumber,
                      isDark: isDark,
                    ),
                    _buildInfoRow(
                      context,
                      icon: Icons.inventory_2_outlined,
                      label: 'Current Plan',
                      value: customer.package ?? 'Standard Pack',
                      isDark: isDark,
                    ),
                  ],
                ),
              ),
              
              // Personal Information
              SliverToBoxAdapter(
                child: _buildSection(
                  context,
                  theme,
                  isDark,
                  title: 'Personal Information',
                  children: [
                    _buildInfoRow(
                      context,
                      icon: Icons.phone_iphone,
                      label: 'Mobile Number',
                      value: customer.phone,
                      isDark: isDark,
                    ),
                    _buildInfoRow(
                      context,
                      icon: Icons.location_on_outlined,
                      label: 'Installation Address',
                      value: customer.address,
                      isDark: isDark,
                    ),
                  ],
                ),
              ),
              
              // Recent Payments Header
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Recent Payments',
                        style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      TextButton(
                        onPressed: () => context.push('${AppRoutes.payments}?customerId=$customerId'),
                        child: Text(
                          'See All',
                          style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              
              // Recent Payments Table
              SliverToBoxAdapter(
                child: _buildPaymentsTable(context, theme, isDark),
              ),
              
              // Bottom padding for FAB
              const SliverToBoxAdapter(
                child: SizedBox(height: 100),
              ),
            ],
          ),
          
          // Floating Action Button
          Positioned(
            bottom: 24,
            right: 24,
            child: FloatingActionButton.extended(
              onPressed: () => context.push('${AppRoutes.paymentAdd}?customerId=$customerId'),
              backgroundColor: AppColors.tealAccent,
              icon: const Icon(Icons.payments, color: Colors.white),
              label: const Text(
                'RECORD PAYMENT',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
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
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
                  'Customer Details',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              TextButton(
                onPressed: () => context.push('${AppRoutes.customerEdit}/$customerId'),
                child: Text(
                  'Edit',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileHeader(BuildContext context, ThemeData theme, bool isDark) {
    final customer = ProviderScope.containerOf(context).read(selectedCustomerProvider)!;
    final isActive = customer.status == CustomerStatus.active;
    
    return Container(
      color: isDark ? AppColors.cardDark : Colors.white,
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          // Avatar with status indicator
          Stack(
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    width: 2,
                  ),
                  color: AppColors.primary.withValues(alpha: 0.1),
                ),
                alignment: Alignment.center,
                child: Text(
                  _getInitials(customer.name),
                  style: TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                    fontSize: 24,
                  ),
                ),
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    color: isActive ? AppColors.greenAccent : Colors.grey,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Name
          Text(
            customer.name,
            style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          // Status Badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: (isActive ? AppColors.greenAccent : Colors.grey).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              isActive ? 'Active' : 'Inactive',
              style: TextStyle(
                color: isActive ? AppColors.greenAccent : Colors.grey,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Customer ID: CP-${customer.id.toString().padLeft(4, '0')}',
            style: theme.textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondaryLight,
            ),
          ),
          const SizedBox(height: 20),
          // Quick Action Buttons
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _makePhoneCall(customer.phone),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.greenAccent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  icon: const Icon(Icons.call),
                  label: const Text('Call', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _openWhatsApp(customer.phone),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.tealAccent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  icon: const Icon(Icons.chat),
                  label: const Text('Chat', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBalanceCard(BuildContext context, ThemeData theme, bool isDark) {
    final customer = ProviderScope.containerOf(context).read(selectedCustomerProvider)!;
    final balance = customer.balance ?? 0.0;
    
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isDark ? AppColors.cardDark : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border(
            left: BorderSide(color: AppColors.orangeAccent, width: 4),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'OUTSTANDING BALANCE',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: AppColors.textSecondaryLight,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      Formatters.currency(balance),
                      style: theme.textTheme.headlineMedium?.copyWith(
                        color: AppColors.orangeAccent,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.orangeAccent.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.account_balance_wallet, color: AppColors.orangeAccent),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.only(top: 16),
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(color: isDark ? AppColors.dividerDark : AppColors.dividerLight.withValues(alpha: 0.5)),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Last payment: ${customer.updatedAt != null ? Formatters.shortDate(customer.updatedAt!) : 'N/A'}',
                    style: theme.textTheme.bodySmall?.copyWith(color: AppColors.textSecondaryLight),
                  ),
                  TextButton(
                    onPressed: () {},
                    child: Text(
                      'View Ledger',
                      style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(
    BuildContext context,
    ThemeData theme,
    bool isDark, {
    required String title,
    IconData? icon,
    required List<Widget> children,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Row(
            children: [
              if (icon != null) ...[
                Icon(icon, color: AppColors.primary, size: 20),
                const SizedBox(width: 8),
              ],
              Text(
                title,
                style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: isDark ? AppColors.cardDark : Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.02),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(children: children),
        ),
      ],
    );
  }

  Widget _buildInfoRow(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: isDark ? AppColors.dividerDark.withValues(alpha: 0.5) : AppColors.dividerLight.withValues(alpha: 0.5)),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            alignment: Alignment.center,
            child: Icon(icon, color: AppColors.primary, size: 20),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w500),
              ),
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textSecondaryLight),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentsTable(BuildContext context, ThemeData theme, bool isDark) {
    // Mock payment data
    final payments = [
      {'date': 'Oct 12, 2023', 'method': 'UPI', 'amount': 450.0},
      {'date': 'Sep 10, 2023', 'method': 'Cash', 'amount': 450.0},
      {'date': 'Aug 08, 2023', 'method': 'Credit Card', 'amount': 450.0},
    ];
    
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Table(
          columnWidths: const {
            0: FlexColumnWidth(2),
            1: FlexColumnWidth(2),
            2: FlexColumnWidth(1.5),
          },
          children: [
            // Header
            TableRow(
              decoration: BoxDecoration(
                color: isDark ? AppColors.backgroundDark.withValues(alpha: 0.5) : Colors.grey.shade50,
              ),
              children: [
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text('Date', style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.textSecondaryLight, fontSize: 13)),
                ),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text('Method', style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.textSecondaryLight, fontSize: 13)),
                ),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text('Amount', style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.textSecondaryLight, fontSize: 13), textAlign: TextAlign.right),
                ),
              ],
            ),
            // Data rows
            ...payments.map((payment) => TableRow(
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: isDark ? AppColors.dividerDark.withValues(alpha: 0.5) : AppColors.dividerLight.withValues(alpha: 0.5))),
              ),
              children: [
                Padding(padding: const EdgeInsets.all(12), child: Text(payment['date'] as String)),
                Padding(padding: const EdgeInsets.all(12), child: Text(payment['method'] as String)),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    Formatters.currency(payment['amount'] as double),
                    style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.greenAccent),
                    textAlign: TextAlign.right,
                  ),
                ),
              ],
            )),
          ],
        ),
      ),
    );
  }

  String _getInitials(String name) {
    final parts = name.split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.isNotEmpty ? name[0].toUpperCase() : '?';
  }

  Future<void> _makePhoneCall(String phone) async {
    final uri = Uri.parse('tel:$phone');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  Future<void> _openWhatsApp(String phone) async {
    String cleanPhone = phone.replaceAll(RegExp(r'[^\d]'), '');
    if (cleanPhone.startsWith('0')) {
      cleanPhone = '91${cleanPhone.substring(1)}';
    } else if (!cleanPhone.startsWith('91')) {
      cleanPhone = '91$cleanPhone';
    }
    
    final uri = Uri.parse('https://wa.me/$cleanPhone');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}
