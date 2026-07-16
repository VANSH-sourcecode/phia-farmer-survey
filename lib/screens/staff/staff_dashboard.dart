import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:phia_farmer_survey/config/routes.dart';
import 'package:phia_farmer_survey/config/theme/app_colors.dart';
import 'package:phia_farmer_survey/providers/auth_provider.dart';
import 'package:phia_farmer_survey/providers/survey_provider.dart';
import 'package:phia_farmer_survey/providers/sync_provider.dart';
import 'package:phia_farmer_survey/providers/connectivity_provider.dart';
import 'package:phia_farmer_survey/widgets/stat_card.dart';
import 'package:phia_farmer_survey/widgets/connectivity_banner.dart';
import 'package:phia_farmer_survey/widgets/confirmation_dialog.dart';
import 'package:phia_farmer_survey/utils/formatters.dart';

/// Staff member's main dashboard.
///
/// Displays sync status, survey counts, and quick-action buttons
/// for field data collection.
class StaffDashboard extends StatefulWidget {
  const StaffDashboard({super.key});

  @override
  State<StaffDashboard> createState() => _StaffDashboardState();
}

class _StaffDashboardState extends State<StaffDashboard> {
  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    final userId = context.read<AuthProvider>().currentUserId;
    if (userId == null) return;
    context.read<SurveyProvider>().loadDashboardStats(userId);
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
      confirmColor: Colors.red.shade600,
    );
    if (!confirmed || !mounted) return;
    await context.read<AuthProvider>().signOut();
    if (mounted) {
      Navigator.of(context).pushNamedAndRemoveUntil(
        AppRoutes.login,
        (_) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final surveyProvider = context.watch<SurveyProvider>();
    final syncProvider = context.watch<SyncProvider>();
    final connectivityProvider = context.watch<ConnectivityProvider>();
    final theme = Theme.of(context);
    final stats = surveyProvider.dashboardStats;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            ConnectivityBanner(isConnected: connectivityProvider.isConnected),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () async => _loadData(),
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    // Welcome header
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 24,
                          backgroundColor: AppColors.primaryGreen.withOpacity(0.1),
                          child: Text(
                            (authProvider.displayName.isNotEmpty
                                    ? authProvider.displayName[0]
                                    : 'S')
                                .toUpperCase(),
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primaryGreen,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Welcome back,',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                              Text(
                                authProvider.displayName,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Sync indicator
                        _SyncStatusChip(syncProvider: syncProvider),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Stats grid
                    GridView.count(
                      crossAxisCount: 2,
                      mainAxisSpacing: 8,
                      crossAxisSpacing: 8,
                      childAspectRatio: 1.4,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      children: [
                        StatCard(
                          label: 'Total Surveys',
                          value: '${stats['total'] ?? 0}',
                          icon: Icons.assignment_outlined,
                          color: AppColors.primaryGreen,
                          onTap: () => Navigator.pushNamed(
                            context,
                            AppRoutes.mySurveys,
                          ),
                        ),
                        StatCard(
                          label: 'Drafts',
                          value: '${stats['drafts'] ?? 0}',
                          icon: Icons.edit_note,
                          color: AppColors.draftColor,
                          onTap: () => Navigator.pushNamed(
                            context,
                            AppRoutes.draftSurveys,
                          ),
                        ),
                        StatCard(
                          label: 'Pending Sync',
                          value: '${stats['pendingSync'] ?? 0}',
                          icon: Icons.cloud_upload_outlined,
                          color: AppColors.pendingColor,
                          onTap: () => Navigator.pushNamed(
                            context,
                            AppRoutes.pendingSync,
                          ),
                        ),
                        StatCard(
                          label: 'Synced',
                          value: '${stats['synced'] ?? 0}',
                          icon: Icons.cloud_done,
                          color: AppColors.syncedColor,
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Sync info row
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Icon(
                              connectivityProvider.isConnected
                                  ? Icons.wifi
                                  : Icons.wifi_off,
                              color: connectivityProvider.isConnected
                                  ? Colors.green
                                  : Colors.red,
                              size: 20,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    connectivityProvider.isConnected
                                        ? 'Online'
                                        : 'Offline',
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  if (syncProvider.lastSyncTime != null)
                                    Text(
                                      'Last sync: ${AppFormatters.timeAgo(syncProvider.lastSyncTime!)}',
                                      style: theme.textTheme.bodySmall?.copyWith(
                                        color: theme.colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            OutlinedButton.icon(
                              onPressed: syncProvider.isSyncing
                                  ? null
                                  : () => syncProvider.triggerManualSync(),
                              icon: syncProvider.isSyncing
                                  ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(Icons.sync, size: 18),
                              label: Text(
                                syncProvider.isSyncing ? 'Syncing...' : 'Sync Now',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Quick actions
                    Text(
                      'Quick Actions',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _ActionTile(
                      icon: Icons.assignment_outlined,
                      title: 'My Surveys',
                      subtitle: 'View all your submitted surveys',
                      onTap: () =>
                          Navigator.pushNamed(context, AppRoutes.mySurveys),
                    ),
                    _ActionTile(
                      icon: Icons.edit_note,
                      title: 'Draft Surveys',
                      subtitle: 'Continue working on saved drafts',
                      onTap: () =>
                          Navigator.pushNamed(context, AppRoutes.draftSurveys),
                    ),
                    _ActionTile(
                      icon: Icons.cloud_upload_outlined,
                      title: 'Pending Sync',
                      subtitle: 'Surveys waiting to be uploaded',
                      onTap: () =>
                          Navigator.pushNamed(context, AppRoutes.pendingSync),
                    ),
                    _ActionTile(
                      icon: Icons.person_outline,
                      title: 'My Profile',
                      subtitle: 'View and manage your profile',
                      onTap: () =>
                          Navigator.pushNamed(context, AppRoutes.staffProfile),
                    ),
                    _ActionTile(
                      icon: Icons.logout,
                      title: 'Sign Out',
                      subtitle: 'Sign out of your account',
                      color: Colors.red,
                      onTap: _handleLogout,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      // Large FAB for new survey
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

class _SyncStatusChip extends StatelessWidget {
  final SyncProvider syncProvider;
  const _SyncStatusChip({required this.syncProvider});

  @override
  Widget build(BuildContext context) {
    if (syncProvider.isSyncing) {
      return Chip(
        avatar: const SizedBox(
          width: 14,
          height: 14,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
        label: const Text('Syncing', style: TextStyle(fontSize: 11)),
        backgroundColor: Colors.blue.withOpacity(0.1),
        side: BorderSide(color: Colors.blue.withOpacity(0.3)),
        padding: EdgeInsets.zero,
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      );
    }
    if (syncProvider.hasPendingSurveys) {
      return Chip(
        avatar: Icon(Icons.cloud_upload_outlined,
            size: 14, color: Colors.orange.shade700),
        label: Text('${syncProvider.pendingCount} pending',
            style: const TextStyle(fontSize: 11)),
        backgroundColor: Colors.orange.withOpacity(0.1),
        side: BorderSide(color: Colors.orange.withOpacity(0.3)),
        padding: EdgeInsets.zero,
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      );
    }
    return const SizedBox.shrink();
  }
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Color? color;

  const _ActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tileColor = color ?? theme.colorScheme.primary;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: tileColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: tileColor, size: 24),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(
          subtitle,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        trailing: Icon(Icons.chevron_right,
            color: theme.colorScheme.onSurfaceVariant),
        onTap: onTap,
      ),
    );
  }
}
