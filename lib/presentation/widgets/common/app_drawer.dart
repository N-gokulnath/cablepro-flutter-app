/// App navigation drawer
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../providers/auth_provider.dart';
import '../../routes/app_router.dart';
import '../../../core/theme/colors.dart';

/// Navigation drawer widget
class AppDrawer extends ConsumerWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);
    final user = authState.user;
    final isAdmin = authState.isAdmin;
    final theme = Theme.of(context);

    return Drawer(
      child: Column(
        children: [
          // User header
          UserAccountsDrawerHeader(
            decoration: BoxDecoration(
              color: AppColors.primary,
            ),
            accountName: Text(
              user?.displayName ?? 'CablePro User',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            accountEmail: Text(user?.email ?? ''),
            currentAccountPicture: CircleAvatar(
              backgroundColor: Colors.white,
              child: Text(
                user?.initials ?? 'U',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
            ),
            otherAccountsPictures: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: isAdmin ? AppColors.success : AppColors.secondary,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  isAdmin ? 'Admin' : 'Operator',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          // Navigation items
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _DrawerItem(
                  icon: Icons.dashboard_outlined,
                  label: 'Dashboard',
                  onTap: () {
                    Navigator.pop(context);
                    context.go(AppRoutes.dashboard);
                  },
                ),
                _DrawerItem(
                  icon: Icons.people_outline,
                  label: isAdmin ? 'All Customers' : 'My Customers',
                  onTap: () {
                    Navigator.pop(context);
                    context.push(AppRoutes.customers);
                  },
                ),
                _DrawerItem(
                  icon: Icons.payment_outlined,
                  label: isAdmin ? 'All Payments' : 'My Payments',
                  onTap: () {
                    Navigator.pop(context);
                    context.push(AppRoutes.payments);
                  },
                ),
                
                const Divider(),

                // Reports section
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Text(
                    'Reports',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondaryLight,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                _DrawerItem(
                  icon: Icons.account_balance_wallet_outlined,
                  label: 'Outstanding Dues',
                  onTap: () {
                    Navigator.pop(context);
                    // TODO: Navigate to outstanding report
                  },
                ),
                _DrawerItem(
                  icon: Icons.bar_chart_outlined,
                  label: 'Collection Report',
                  onTap: () {
                    Navigator.pop(context);
                    // TODO: Navigate to collection report
                  },
                ),

                // Admin-only section
                if (isAdmin) ...[
                  const Divider(),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Text(
                      'Administration',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondaryLight,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  _DrawerItem(
                    icon: Icons.people_alt_outlined,
                    label: 'Manage Operators',
                    onTap: () {
                      Navigator.pop(context);
                      // TODO: Navigate to user management
                    },
                  ),
                  _DrawerItem(
                    icon: Icons.upload_file_outlined,
                    label: 'Import/Export',
                    onTap: () {
                      Navigator.pop(context);
                      // TODO: Navigate to import/export
                    },
                  ),
                ],
              ],
            ),
          ),

          // Bottom section
          const Divider(),
          _DrawerItem(
            icon: Icons.settings_outlined,
            label: 'Settings',
            onTap: () {
              Navigator.pop(context);
              context.push(AppRoutes.settings);
            },
          ),
          _DrawerItem(
            icon: Icons.logout,
            label: 'Logout',
            isDestructive: true,
            onTap: () {
              Navigator.pop(context);
              _showLogoutConfirmation(context, ref);
            },
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  void _showLogoutConfirmation(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              ref.read(authStateProvider.notifier).logout();
              context.go(AppRoutes.login);
            },
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.error,
            ),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }
}

/// Individual drawer item
class _DrawerItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isDestructive;

  const _DrawerItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isDestructive = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = isDestructive ? AppColors.error : null;
    
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(
        label,
        style: TextStyle(color: color),
      ),
      onTap: onTap,
    );
  }
}
