import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:phia_farmer_survey/config/routes.dart';
import 'package:phia_farmer_survey/config/theme/app_colors.dart';
import 'package:phia_farmer_survey/core/widgets/app_card.dart';
import 'package:phia_farmer_survey/core/widgets/section_header.dart';
import 'package:phia_farmer_survey/providers/auth_provider.dart';
import 'package:phia_farmer_survey/providers/survey_provider.dart';
import 'package:phia_farmer_survey/providers/sync_provider.dart';
import 'package:phia_farmer_survey/providers/connectivity_provider.dart';
import 'package:phia_farmer_survey/widgets/stat_card.dart';
import 'package:phia_farmer_survey/widgets/connectivity_banner.dart';
import 'package:phia_farmer_survey/widgets/confirmation_dialog.dart';

/// Admin dashboard with organisation-wide statistics and management actions.
class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    final userId = context.read<AuthProvider>().currentUserId;
    if (userId == null) return;
    context.read<SurveyProvider>().loadAdminDashboardStats();
    context.read<SyncProvider>().initialize(userId);
    context.read<ConnectivityProvider>().initialize();
  }

  Future<void> _handleLogout() async {
    final confirmed = await ConfirmationDialog.show(
      context,
      title: 'Sign Out',
      message: 'Are you sure you want to sign out?',
      confirmLabel: 'Sign Out',
      icon: Icons.logout,
      confirmColor: Theme.of(context).colorScheme.error,
    );
    if (!confirmed || !mounted) return;
    await context.read<AuthProvider>().signOut();
    if (mounted) {
      Navigator.of(context)
          .pushNamedAndRemoveUntil(AppRoutes.login, (_) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final survey = context.watch<SurveyProvider>();
    final connectivity = context.watch<ConnectivityProvider>();
    final theme = Theme.of(context);
    final stats = survey.adminDashboardStats;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            ConnectivityBanner(isConnected: connectivity.isConnected),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () async => _loadData(),
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    _SyncStatusBlock(
                      failedCount: stats.failedSync,
                      pendingCount: stats.pendingSync,
                    ),
                    const SizedBox(height: 16),
                    // Header
                    Semantics(
                      label: auth.displayName,
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 24,
                            backgroundColor:
                                theme.colorScheme.primaryContainer,
                            child: Icon(Icons.admin_panel_settings,
                                color: theme.colorScheme.onPrimaryContainer),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Admin Dashboard',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                        color: theme
                                            .colorScheme.onSurfaceVariant)),
                                Text(auth.displayName,
                                    style: theme.textTheme.titleMedium
                                        ?.copyWith(fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.logout),
                            onPressed: _handleLogout,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Stats grid
                    GridView.count(
                      crossAxisCount: 2,
                      mainAxisSpacing: 8,
                      crossAxisSpacing: 8,
                      mainAxisExtent: 150,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      children: [
                        StatCard(
                          label: 'Total Surveys',
                          value: '${stats.total}',
                          icon: Icons.assignment,
                          color: AppColors.primaryGreen,
                          onTap: () => Navigator.pushNamed(
                              context, AppRoutes.allSurveys),
                        ),
                        StatCard(
                          label: 'Today',
                          value: '${stats.todayCount}',
                          icon: Icons.today,
                          color: Colors.blue.shade600,
                        ),
                        StatCard(
                          label: 'This Week',
                          value: '${stats.weekCount}',
                          icon: Icons.date_range,
                          color: Colors.orange.shade700,
                        ),
                        StatCard(
                          label: 'This Month',
                          value: '${stats.monthCount}',
                          icon: Icons.calendar_month,
                          color: Colors.purple.shade600,
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Management actions
                    const SectionHeader(title: 'Management'),
                    const SizedBox(height: 12),

                    _AdminActionTile(
                      icon: Icons.assignment_outlined,
                      title: 'All Surveys',
                      subtitle: 'View and manage all survey data',
                      onTap: () =>
                          Navigator.pushNamed(context, AppRoutes.allSurveys),
                    ),
                    _AdminActionTile(
                      icon: Icons.map_outlined,
                      title: 'Map View',
                      subtitle: 'See survey locations on the map',
                      onTap: () =>
                          Navigator.pushNamed(context, AppRoutes.mapViewScreen),
                    ),
                    _AdminActionTile(
                      icon: Icons.people_outlined,
                      title: 'Staff Management',
                      subtitle: 'Add, edit, and manage staff accounts',
                      onTap: () => Navigator.pushNamed(
                          context, AppRoutes.staffManagement),
                    ),
                    _AdminActionTile(
                      icon: Icons.file_download_outlined,
                      title: 'Export Data',
                      subtitle: 'Download survey data as Excel or CSV',
                      onTap: () =>
                          Navigator.pushNamed(context, AppRoutes.exportData),
                    ),
                    _AdminActionTile(
                      icon: Icons.delete_outline,
                      title: 'Recycle Bin',
                      subtitle: 'View and restore deleted surveys',
                      onTap: () =>
                          Navigator.pushNamed(context, AppRoutes.recycleBin),
                    ),
                    _AdminActionTile(
                      icon: Icons.history,
                      title: 'Audit Log',
                      subtitle: 'View system activity history',
                      onTap: () =>
                          Navigator.pushNamed(context, AppRoutes.auditLog),
                    ),
                    _AdminActionTile(
                      icon: Icons.person_outline,
                      title: 'My Profile',
                      subtitle: 'View and manage your account',
                      onTap: () => Navigator.pushNamed(
                          context, AppRoutes.adminProfile),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await Navigator.pushNamed(context, AppRoutes.newSurvey);
          if (mounted) _loadData();
        },
        icon: const Icon(Icons.add),
        label: const Text('New Survey'),
      ),
    );
  }
}

class _AdminActionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _AdminActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tileColor = theme.colorScheme.primary;

    return AppCard(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: tileColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: tileColor, size: 24),
        ),
        title: Text(
          title,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        trailing: Icon(
          Icons.chevron_right,
          color: theme.colorScheme.onSurfaceVariant,
        ),
        onTap: onTap,
      ),
    );
  }
}

/// Sync status banner beneath the connectivity banner. Surfaces failed
/// uploads as an exception state rather than as a KPI in the stat grid.
class _SyncStatusBlock extends StatelessWidget {
  final int failedCount;
  final int pendingCount;

  const _SyncStatusBlock({
    required this.failedCount,
    required this.pendingCount,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final String message;
    final Color color;
    final IconData icon;
    if (failedCount > 0) {
      message = '$failedCount surveys failed to sync.';
      color = theme.colorScheme.error;
      icon = Icons.cloud_off;
    } else if (pendingCount > 0) {
      message = '$pendingCount surveys waiting to sync.';
      color = AppColors.pendingColor;
      icon = Icons.cloud_upload;
    } else {
      message = 'All surveys are synced.';
      color = AppColors.syncedColor;
      icon = Icons.cloud_done;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: theme.textTheme.bodyMedium
                  ?.copyWith(fontWeight: FontWeight.w600, color: color),
            ),
          ),
        ],
      ),
    );
  }
}
