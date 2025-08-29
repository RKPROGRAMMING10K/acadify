import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme.dart';
import '../../../providers/auth_provider.dart';
import '../../../widgets/dashboard_card.dart';
import '../../../widgets/user_avatar.dart';

class AdminDashboard extends ConsumerWidget {
  const AdminDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        backgroundColor: AppColors.adminColor,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {
              // TODO: Implement notifications
            },
          ),
          PopupMenuButton(
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: UserAvatar(
                name: user?.name ?? 'Admin',
                size: 32,
              ),
            ),
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'profile',
                child: ListTile(
                  leading: Icon(Icons.person),
                  title: Text('Profile'),
                ),
              ),
              const PopupMenuItem(
                value: 'system',
                child: ListTile(
                  leading: Icon(Icons.settings),
                  title: Text('System Settings'),
                ),
              ),
              const PopupMenuItem(
                value: 'backup',
                child: ListTile(
                  leading: Icon(Icons.backup),
                  title: Text('Backup & Restore'),
                ),
              ),
              const PopupMenuItem(
                value: 'logout',
                child: ListTile(
                  leading: Icon(Icons.logout),
                  title: Text('Logout'),
                ),
              ),
            ],
            onSelected: (value) async {
              if (value == 'logout') {
                await ref.read(authProvider.notifier).logout();
              }
              // TODO: Handle other menu items
            },
          ),
        ],
      ),
      drawer: _buildAdminDrawer(context, ref),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome Section
            Card(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.adminColor.withOpacity(0.1),
                      AppColors.adminColor.withOpacity(0.05),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Welcome, ${user?.name ?? 'Admin'}!',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.adminColor,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Manage the entire school system and operations',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurface.withOpacity(0.7),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 24),
            
            // System Stats
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 2,
              children: [
                _buildStatCard(context, 'Total Students', '1,245', Icons.people, AppColors.info),
                _buildStatCard(context, 'Teachers', '85', Icons.school, AppColors.success),
                _buildStatCard(context, 'Classes', '45', Icons.class_, AppColors.warning),
                _buildStatCard(context, 'Staff', '120', Icons.badge, AppColors.secondary),
              ],
            ),
            
            const SizedBox(height: 24),
            
            // Recent Activities
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Recent Activities',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildActivityItem(context, 'New student admission', '2 hours ago', Icons.person_add),
                    _buildActivityItem(context, 'Fee payment received', '4 hours ago', Icons.payment),
                    _buildActivityItem(context, 'Teacher added new assignment', '1 day ago', Icons.assignment),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Main Admin Features
            Text(
              'Administration Tools',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            
            const SizedBox(height: 16),
            
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              children: [
                DashboardCard(
                  title: 'Manage Users',
                  subtitle: 'Students, teachers, staff',
                  icon: Icons.people_alt,
                  color: AppColors.primary,
                  onTap: () {
                    _showFeatureComingSoon(context, 'User Management');
                  },
                ),
                DashboardCard(
                  title: 'Classes',
                  subtitle: 'Manage classes & sections',
                  icon: Icons.class_,
                  color: AppColors.info,
                  onTap: () {
                    _showFeatureComingSoon(context, 'Class Management');
                  },
                ),
                DashboardCard(
                  title: 'Notices',
                  subtitle: 'Send announcements',
                  icon: Icons.campaign,
                  color: AppColors.warning,
                  onTap: () {
                    _showFeatureComingSoon(context, 'Notice Management');
                  },
                ),
                DashboardCard(
                  title: 'Reports',
                  subtitle: 'Analytics & insights',
                  icon: Icons.analytics,
                  color: AppColors.success,
                  onTap: () {
                    _showFeatureComingSoon(context, 'Reports & Analytics');
                  },
                ),
                DashboardCard(
                  title: 'Fee Management',
                  subtitle: 'Track payments & dues',
                  icon: Icons.account_balance_wallet,
                  color: AppColors.secondary,
                  onTap: () {
                    _showFeatureComingSoon(context, 'Fee Management');
                  },
                ),
                DashboardCard(
                  title: 'Timetable',
                  subtitle: 'Schedule management',
                  icon: Icons.schedule,
                  color: AppColors.adminColor,
                  onTap: () {
                    _showFeatureComingSoon(context, 'Timetable Management');
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAdminDrawer(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final theme = Theme.of(context);

    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(
              color: AppColors.adminColor,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                UserAvatar(
                  name: user?.name ?? 'Admin',
                  size: 60,
                  backgroundColor: Colors.white,
                ),
                const SizedBox(height: 12),
                Text(
                  user?.name ?? 'Admin',
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'System Administrator',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withOpacity(0.8),
                  ),
                ),
              ],
            ),
          ),
          _buildDrawerItem(context, 'Dashboard', Icons.dashboard, () {}),
          _buildDrawerItem(context, 'User Management', Icons.people, () {
            _showFeatureComingSoon(context, 'User Management');
          }),
          _buildDrawerItem(context, 'Academic Management', Icons.school, () {
            _showFeatureComingSoon(context, 'Academic Management');
          }),
          _buildDrawerItem(context, 'Financial Management', Icons.attach_money, () {
            _showFeatureComingSoon(context, 'Financial Management');
          }),
          _buildDrawerItem(context, 'Reports & Analytics', Icons.analytics, () {
            _showFeatureComingSoon(context, 'Reports & Analytics');
          }),
          const Divider(),
          _buildDrawerItem(context, 'System Settings', Icons.settings, () {
            _showFeatureComingSoon(context, 'System Settings');
          }),
          _buildDrawerItem(context, 'Backup & Restore', Icons.backup, () {
            _showFeatureComingSoon(context, 'Backup & Restore');
          }),
          const Divider(),
          _buildDrawerItem(context, 'Logout', Icons.logout, () async {
            await ref.read(authProvider.notifier).logout();
          }),
        ],
      ),
    );
  }

  Widget _buildDrawerItem(BuildContext context, String title, IconData icon, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      onTap: onTap,
    );
  }

  Widget _buildStatCard(
    BuildContext context,
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    final theme = Theme.of(context);
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                  Text(
                    title,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface.withOpacity(0.7),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActivityItem(BuildContext context, String activity, String time, IconData icon) {
    final theme = Theme.of(context);
    
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.adminColor),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  activity,
                  style: theme.textTheme.bodyMedium,
                ),
                Text(
                  time,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withOpacity(0.7),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showFeatureComingSoon(BuildContext context, String feature) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Coming Soon'),
        content: Text('$feature feature is under development.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}
