/// Dashboard screen matching HTML mockup (code4.html)
/// Features: Primary app bar, stats grid, quick actions, activity feed
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../providers/auth_provider.dart';
import '../../routes/app_router.dart';
import '../../../core/theme/colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/dashboard_model.dart';

/// Dashboard metrics provider (mock data for now)
final dashboardMetricsProvider = FutureProvider<DashboardData>((ref) async {
  await Future.delayed(const Duration(milliseconds: 500));
  
  return DashboardData(
    metrics: const DashboardMetrics(
      totalCustomers: 248,
      activeCustomers: 242,
      inactiveCustomers: 6,
      totalOutstanding: 45600,
      todayCollection: 8200,
      weekCollection: 28400,
      monthCollection: 125600,
      overdueCustomers: 18,
    ),
    operatorBreakdown: const [],
  );
});

/// Dashboard screen widget
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);
    final dashboardAsync = ref.watch(dashboardMetricsProvider);
    final theme = Theme.of(context);

    return Scaffold(
      body: Column(
        children: [
          // Primary App Bar
          _buildAppBar(context, authState, ref),
          
          // Main Content
          Expanded(
            child: dashboardAsync.when(
              data: (data) => _buildContent(context, data, theme),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
            ),
          ),
        ],
      ),
      // Bottom Navigation with FAB
      bottomNavigationBar: _buildBottomNav(context),
    );
  }

  Widget _buildAppBar(BuildContext context, AuthState authState, WidgetRef ref) {
    return Container(
      color: AppColors.primary,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Menu button
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: IconButton(
                  icon: const Icon(Icons.menu, color: Colors.white, size: 20),
                  onPressed: () => Scaffold.of(context).openDrawer(),
                ),
              ),
              const SizedBox(width: 12),
              // Title
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'CablePro',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Admin Dashboard',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
              // Notifications
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: IconButton(
                  icon: const Icon(Icons.notifications_outlined, color: Colors.white, size: 20),
                  onPressed: () {},
                ),
              ),
              const SizedBox(width: 8),
              // Profile
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: const Color(0xFFA5B4FC),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.4), width: 2),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Icon(Icons.person, color: Colors.white, size: 20),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, DashboardData data, ThemeData theme) {
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 16),
          
          // Stats Grid (2x2)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.3,
              children: [
                _buildStatCard(
                  context,
                  icon: Icons.groups_outlined,
                  iconColor: AppColors.primary,
                  label: 'TOTAL CUSTOMERS',
                  value: data.metrics.totalCustomers.toString(),
                  change: '+0%',
                  changePositive: true,
                ),
                _buildStatCard(
                  context,
                  icon: Icons.check_circle_outline,
                  iconColor: AppColors.success,
                  label: 'ACTIVE',
                  value: data.metrics.activeCustomers.toString(),
                  change: '+2%',
                  changePositive: true,
                ),
                _buildStatCard(
                  context,
                  icon: Icons.pending_actions_outlined,
                  iconColor: AppColors.warning,
                  label: 'OUTSTANDING',
                  value: Formatters.currency(data.metrics.totalOutstanding),
                  change: '-5%',
                  changePositive: false,
                ),
                _buildStatCard(
                  context,
                  icon: Icons.payments_outlined,
                  iconColor: AppColors.primary,
                  label: 'TODAY',
                  value: Formatters.currency(data.metrics.todayCollection),
                  change: '+12%',
                  changePositive: true,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          
          // Quick Actions Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Quick Actions',
              style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 12),
          
          // Quick Actions Grid
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 2.2,
              children: [
                _buildActionCard(
                  context,
                  icon: Icons.person_add_outlined,
                  iconBgColor: AppColors.primary.withValues(alpha: 0.1),
                  iconColor: AppColors.primary,
                  label: 'Add Customer',
                  onTap: () => context.push(AppRoutes.customerAdd),
                ),
                _buildActionCard(
                  context,
                  icon: Icons.currency_rupee,
                  iconBgColor: AppColors.success.withValues(alpha: 0.1),
                  iconColor: AppColors.success,
                  label: 'Payment',
                  onTap: () => context.push(AppRoutes.paymentAdd),
                ),
                _buildActionCard(
                  context,
                  icon: Icons.description_outlined,
                  iconBgColor: Colors.blue.withValues(alpha: 0.1),
                  iconColor: Colors.blue,
                  label: 'Reports',
                  onTap: () => context.push(AppRoutes.reports),
                ),
                _buildActionCard(
                  context,
                  icon: Icons.download_outlined,
                  iconBgColor: AppColors.orangeAccent.withValues(alpha: 0.1),
                  iconColor: AppColors.orangeAccent,
                  label: 'Export',
                  onTap: () {},
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          
          // Recent Activity Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Recent Activity',
                  style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                TextButton(
                  onPressed: () {},
                  child: const Text('View All'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          
          // Activity List
          _buildActivityItem(
            context,
            icon: Icons.receipt_long,
            iconBgColor: AppColors.success.withValues(alpha: 0.1),
            iconColor: AppColors.success,
            title: 'Payment Received',
            subtitle: 'Rahul S. • ₹500 via UPI',
            time: '5 mins ago',
          ),
          _buildActivityItem(
            context,
            icon: Icons.person_add_alt,
            iconBgColor: AppColors.primary.withValues(alpha: 0.1),
            iconColor: AppColors.primary,
            title: 'New Customer Added',
            subtitle: 'Amit Kumar • Sector 14',
            time: '1 hour ago',
          ),
          _buildActivityItem(
            context,
            icon: Icons.error_outline,
            iconBgColor: AppColors.warning.withValues(alpha: 0.1),
            iconColor: AppColors.warning,
            title: 'Overdue Alert',
            subtitle: 'Vikram Singh • 3 months pending',
            time: '3 hours ago',
            isWarning: true,
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required String label,
    required String value,
    required String change,
    required bool changePositive,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    
    return Container(
      padding: const EdgeInsets.all(16),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: iconColor, size: 24),
              Text(
                change,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: changePositive ? AppColors.success : AppColors.warning,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const Spacer(),
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: AppColors.textSecondaryLight,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildActionCard(
    BuildContext context, {
    required IconData icon,
    required Color iconBgColor,
    required Color iconColor,
    required String label,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? AppColors.cardDark : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isDark ? AppColors.dividerDark : AppColors.dividerLight),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: iconBgColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActivityItem(
    BuildContext context, {
    required IconData icon,
    required Color iconBgColor,
    required Color iconColor,
    required String title,
    required String subtitle,
    required String time,
    bool isWarning = false,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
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
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: iconBgColor,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondaryLight,
                  ),
                ),
              ],
            ),
          ),
          Text(
            time,
            style: theme.textTheme.labelSmall?.copyWith(
              color: AppColors.textSecondaryLight,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNav(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark 
            ? AppColors.cardDark 
            : Colors.white,
        border: Border(
          top: BorderSide(color: AppColors.dividerLight),
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildNavItem(context, Icons.grid_view, 'Home', true),
              _buildNavItem(context, Icons.group_outlined, 'Customers', false, 
                  onTap: () => context.push(AppRoutes.customers)),
              // FAB Space
              const SizedBox(width: 56),
              _buildNavItem(context, Icons.account_balance_wallet_outlined, 'Billing', false,
                  onTap: () => context.push(AppRoutes.payments)),
              _buildNavItem(context, Icons.settings_outlined, 'Settings', false,
                  onTap: () => context.push(AppRoutes.settings)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(BuildContext context, IconData icon, String label, bool isActive, {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: isActive ? AppColors.primary : AppColors.textSecondaryLight,
            size: 24,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: isActive ? AppColors.primary : AppColors.textSecondaryLight,
              fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}
