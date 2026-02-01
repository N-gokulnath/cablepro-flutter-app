/// Customer list screen matching HTML mockup (code3.html)
/// Features: Sticky header, horizontal filter chips, enhanced cards with quick actions
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/customer_model.dart';
import '../../providers/customer_provider.dart';
import '../../routes/app_router.dart';

/// Customer list screen
class CustomerListScreen extends ConsumerStatefulWidget {
  const CustomerListScreen({super.key});

  @override
  ConsumerState<CustomerListScreen> createState() => _CustomerListScreenState();
}

class _CustomerListScreenState extends ConsumerState<CustomerListScreen> {
  final _searchController = TextEditingController();
  String _selectedFilter = 'All';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final customerState = ref.watch(customerListProvider);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      body: Column(
        children: [
          // Sticky Top Navigation Bar
          _buildTopBar(context, isDark),
          
          // Filter Chips
          _buildFilterChips(isDark),
          
          // Customer List
          Expanded(
            child: _buildCustomerList(customerState, theme, isDark),
          ),
        ],
      ),
      // Teal FAB
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push(AppRoutes.customerAdd),
        backgroundColor: AppColors.fabTeal,
        child: const Icon(Icons.person_add, color: Colors.white, size: 28),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context, bool isDark) {
    return Container(
      color: isDark ? AppColors.backgroundDark.withValues(alpha: 0.8) : Colors.white.withValues(alpha: 0.8),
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
                icon: Icon(Icons.search, color: AppColors.primary, size: 24),
                onPressed: () => _showSearchDialog(context),
              ),
              Expanded(
                child: Text(
                  'Customers',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              IconButton(
                icon: Icon(Icons.more_vert, color: isDark ? Colors.white70 : Colors.grey.shade700),
                onPressed: () => _showOptionsMenu(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterChips(bool isDark) {
    final filters = ['All', 'Active', 'Inactive', 'Overdue'];
    
    return Container(
      color: isDark ? AppColors.backgroundDark.withValues(alpha: 0.95) : AppColors.backgroundLight,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: filters.map((filter) {
            final isSelected = _selectedFilter == filter;
            return Padding(
              padding: const EdgeInsets.only(right: 12),
              child: GestureDetector(
                onTap: () {
                  setState(() => _selectedFilter = filter);
                  // Apply filter
                  if (filter == 'All') {
                    ref.read(customerListProvider.notifier).setStatusFilter(null);
                  } else if (filter == 'Active') {
                    ref.read(customerListProvider.notifier).setStatusFilter(CustomerStatus.active);
                  } else if (filter == 'Inactive') {
                    ref.read(customerListProvider.notifier).setStatusFilter(CustomerStatus.inactive);
                  }
                },
                child: Container(
                  height: 36,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  decoration: BoxDecoration(
                    color: isSelected 
                        ? AppColors.primary 
                        : (isDark ? AppColors.cardDark : Colors.white),
                    borderRadius: BorderRadius.circular(18),
                    border: isSelected 
                        ? null 
                        : Border.all(color: isDark ? AppColors.dividerDark : AppColors.dividerLight),
                    boxShadow: isSelected ? [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ] : null,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    filter,
                    style: TextStyle(
                      color: isSelected 
                          ? Colors.white 
                          : (isDark ? Colors.grey.shade300 : Colors.grey.shade600),
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildCustomerList(CustomerListState state, ThemeData theme, bool isDark) {
    if (state.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: AppColors.error),
            const SizedBox(height: 16),
            Text(state.error!, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => ref.read(customerListProvider.notifier).refresh(),
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    final customers = state.filteredCustomers;

    if (customers.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.people_outline, size: 64, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            Text(
              'No customers found',
              style: theme.textTheme.titleMedium?.copyWith(color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => ref.read(customerListProvider.notifier).refresh(),
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
        itemCount: customers.length,
        itemBuilder: (context, index) {
          return _CustomerCard(
            customer: customers[index],
            isDark: isDark,
            onTap: () {
              ref.read(selectedCustomerProvider.notifier).state = customers[index];
              context.push('${AppRoutes.customers}/${customers[index].id}');
            },
            onEdit: () => context.push('${AppRoutes.customerEdit}/${customers[index].id}'),
            onPayment: () => context.push('${AppRoutes.paymentAdd}?customerId=${customers[index].id}'),
          );
        },
      ),
    );
  }

  void _showSearchDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Search Customers'),
        content: TextField(
          controller: _searchController,
          autofocus: true,
          decoration: InputDecoration(
            hintText: 'Name, STB, or phone...',
            prefixIcon: const Icon(Icons.search),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
          onSubmitted: (value) {
            ref.read(customerListProvider.notifier).setSearchQuery(value);
            Navigator.pop(context);
          },
        ),
        actions: [
          TextButton(
            onPressed: () {
              _searchController.clear();
              ref.read(customerListProvider.notifier).setSearchQuery('');
              Navigator.pop(context);
            },
            child: const Text('Clear'),
          ),
          FilledButton(
            onPressed: () {
              ref.read(customerListProvider.notifier).setSearchQuery(_searchController.text);
              Navigator.pop(context);
            },
            child: const Text('Search'),
          ),
        ],
      ),
    );
  }

  void _showOptionsMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.sort),
              title: const Text('Sort'),
              onTap: () {
                Navigator.pop(context);
                _showSortSheet(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.refresh),
              title: const Text('Refresh'),
              onTap: () {
                Navigator.pop(context);
                ref.read(customerListProvider.notifier).refresh();
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showSortSheet(BuildContext context) {
    final currentFilter = ref.read(customerListProvider).filter;
    
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Sort by', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            ...CustomerSortField.values.map((field) => ListTile(
              title: Text(field.displayName),
              trailing: currentFilter.sortField == field
                  ? Icon(
                      currentFilter.sortAscending ? Icons.arrow_upward : Icons.arrow_downward,
                      color: AppColors.primary,
                    )
                  : null,
              selected: currentFilter.sortField == field,
              onTap: () {
                ref.read(customerListProvider.notifier).setSortField(field);
                Navigator.pop(context);
              },
            )),
          ],
        ),
      ),
    );
  }
}

/// Enhanced Customer card widget matching HTML mockup
class _CustomerCard extends StatelessWidget {
  final Customer customer;
  final bool isDark;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onPayment;

  const _CustomerCard({
    required this.customer,
    required this.isDark,
    required this.onTap,
    required this.onEdit,
    required this.onPayment,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasOutstanding = (customer.balance ?? 0) > 0;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isDark ? AppColors.dividerDark : AppColors.dividerLight),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // Main content row
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Initials Avatar
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: _getAvatarColor().withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      _getInitials(),
                      style: TextStyle(
                        color: _getAvatarColor(),
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  
                  // Details
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Name and Status
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                customer.name,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            _buildStatusBadge(),
                          ],
                        ),
                        const SizedBox(height: 4),
                        // Phone
                        Text(
                          customer.phone,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: AppColors.textSecondaryLight,
                          ),
                        ),
                        const SizedBox(height: 2),
                        // STB
                        Text(
                          'STB ID: ${customer.stbNumber}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppColors.textSecondaryLight,
                          ),
                        ),
                        const SizedBox(height: 4),
                        // Outstanding
                        Text(
                          'Outstanding: ${Formatters.currency(customer.balance ?? 0)}',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: hasOutstanding ? AppColors.orangeAccent : null,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              
              // Quick Actions Row
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.only(top: 12),
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(color: isDark ? AppColors.dividerDark.withValues(alpha: 0.5) : AppColors.dividerLight.withValues(alpha: 0.5)),
                  ),
                ),
                child: Row(
                  children: [
                    // View and Edit buttons
                    _buildQuickAction(Icons.visibility_outlined, 'View', onTap),
                    const SizedBox(width: 8),
                    _buildQuickAction(Icons.edit_outlined, 'Edit', onEdit),
                    const Spacer(),
                    // Payment button
                    _buildPaymentButton(hasOutstanding),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBadge() {
    final isActive = customer.status == CustomerStatus.active;
    final color = isActive ? AppColors.activeStatus : AppColors.inactiveStatus;
    final label = isActive ? 'ACTIVE' : 'INACTIVE';
    
    // Check for outstanding to show different badge
    if ((customer.balance ?? 0) > 0 && isActive) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: AppColors.orangeAccent.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(
          'OUTSTANDING',
          style: TextStyle(
            color: AppColors.orangeAccent,
            fontSize: 10,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
      );
    }
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildQuickAction(IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(
          children: [
            Icon(icon, size: 20, color: AppColors.textSecondaryLight),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondaryLight,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentButton(bool hasOutstanding) {
    if (hasOutstanding) {
      return ElevatedButton.icon(
        onPressed: onPayment,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.orangeAccent,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          elevation: 2,
        ),
        icon: const Icon(Icons.payments_outlined, size: 18),
        label: const Text('Pay Now', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
      );
    }
    
    return OutlinedButton.icon(
      onPressed: onPayment,
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.primary,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        side: BorderSide(color: AppColors.primary.withValues(alpha: 0.3)),
      ),
      icon: const Icon(Icons.payments_outlined, size: 18),
      label: const Text('Payment', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
    );
  }

  String _getInitials() {
    final parts = customer.name.split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return customer.name.isNotEmpty ? customer.name[0].toUpperCase() : '?';
  }

  Color _getAvatarColor() {
    if ((customer.balance ?? 0) > 0) return AppColors.orangeAccent;
    if (customer.status == CustomerStatus.active) return AppColors.primary;
    return AppColors.inactiveStatus;
  }
}
