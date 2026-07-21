import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:phia_farmer_survey/config/routes.dart';
import 'package:phia_farmer_survey/config/theme/app_colors.dart';
import 'package:phia_farmer_survey/config/theme/app_radius.dart';
import 'package:phia_farmer_survey/config/theme/app_spacing.dart';
import 'package:phia_farmer_survey/config/theme/app_typography.dart';
import 'package:phia_farmer_survey/core/widgets/app_button.dart';
import 'package:phia_farmer_survey/core/widgets/app_card.dart';
import 'package:phia_farmer_survey/core/widgets/app_fab.dart';
import 'package:phia_farmer_survey/core/widgets/app_snackbar.dart';
import 'package:phia_farmer_survey/core/widgets/section_header.dart';
import 'package:phia_farmer_survey/core/widgets/confirmation_dialog.dart';
import 'package:phia_farmer_survey/core/widgets/status_badge.dart';
import 'package:phia_farmer_survey/providers/auth_provider.dart';
import 'package:phia_farmer_survey/providers/survey_provider.dart';
import 'package:phia_farmer_survey/providers/sync_provider.dart';
import 'package:phia_farmer_survey/providers/connectivity_provider.dart';
import 'package:phia_farmer_survey/widgets/stat_card.dart';
import 'package:phia_farmer_survey/widgets/connectivity_banner.dart';
import 'package:phia_farmer_survey/utils/formatters.dart';

/// Staff member's main dashboard — premium Terra design.
///
/// Displays sync status, survey counts, and quick-action tiles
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
    final confirmed = await AppDialog.show(
      context: context,
      title: 'Sign Out',
      description: 'Are you sure you want to sign out?',
      confirmLabel: 'Sign Out',
      cancelLabel: 'Cancel',
      variant: DialogVariant.danger,
      icon: Icons.logout,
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
    final auth = context.watch<AuthProvider>();
    final surveyProvider = context.watch<SurveyProvider>();
    final theme = Theme.of(context);
    final stats = surveyProvider.staffDashboardStats;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const ConnectivityBanner(),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () async => _loadData(),
                child: ListView(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    // ── Welcome greeting ──────────────────────────────
                    _GreetingCard(
                      displayName: auth.displayName,
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    // ── Stats grid ────────────────────────────────────
                    GridView.count(
                      crossAxisCount: 2,
                      mainAxisSpacing: AppSpacing.sm,
                      crossAxisSpacing: AppSpacing.sm,
                      mainAxisExtent: 150,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      children: [
                        StatCard(
                          label: 'Total Surveys',
                          value: '${stats.total}',
                          icon: Icons.assignment_outlined,
                          color: AppColors.primaryGreen,
                          onTap: () => Navigator.pushNamed(
                              context, AppRoutes.mySurveys),
                        ),
                        StatCard(
                          label: 'Drafts',
                          value: '${stats.drafts}',
                          icon: Icons.edit_note,
                          color: AppColors.draftColor,
                          onTap: () => Navigator.pushNamed(
                              context, AppRoutes.draftSurveys),
                        ),
                        StatCard(
                          label: 'Pending Sync',
                          value: '${stats.pendingSync}',
                          icon: Icons.cloud_upload_outlined,
                          color: AppColors.pendingColor,
                          onTap: () => Navigator.pushNamed(
                              context, AppRoutes.pendingSync),
                        ),
                        StatCard(
                          label: 'Synced',
                          value: '${stats.synced}',
                          icon: Icons.cloud_done,
                          color: AppColors.syncedColor,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    // ── Sync status card ──────────────────────────────
                    const _SyncStatusCard(),
                    const SizedBox(height: AppSpacing.lg),

                    // ── Quick Actions header ──────────────────────────
                    const SectionHeader(title: 'Quick Actions'),
                    const SizedBox(height: AppSpacing.sm),

                    // ── Quick action tiles ────────────────────────────
                    _QuickActionTile(
                      icon: Icons.assignment_outlined,
                      title: 'My Surveys',
                      subtitle: 'View all your submitted surveys',
                      color: AppColors.primaryGreen,
                      onTap: () =>
                          Navigator.pushNamed(context, AppRoutes.mySurveys),
                    ),
                    _QuickActionTile(
                      icon: Icons.edit_note,
                      title: 'Draft Surveys',
                      subtitle: 'Continue working on saved drafts',
                      color: AppColors.draftColor,
                      onTap: () =>
                          Navigator.pushNamed(context, AppRoutes.draftSurveys),
                    ),
                    _QuickActionTile(
                      icon: Icons.cloud_upload_outlined,
                      title: 'Pending Sync',
                      subtitle: 'Surveys waiting to be uploaded',
                      color: AppColors.pendingColor,
                      onTap: () =>
                          Navigator.pushNamed(context, AppRoutes.pendingSync),
                    ),
                    _QuickActionTile(
                      icon: Icons.person_outline,
                      title: 'My Profile',
                      subtitle: 'View and manage your profile',
                      color: theme.colorScheme.primary,
                      onTap: () =>
                          Navigator.pushNamed(context, AppRoutes.staffProfile),
                    ),
                    _QuickActionTile(
                      icon: Icons.logout,
                      title: 'Sign Out',
                      subtitle: 'Sign out of your account',
                      color: theme.colorScheme.error,
                      onTap: _handleLogout,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: AppFab(
        variant: AppFabVariant.extended,
        icon: const Icon(Icons.add),
        label: 'New Survey',
        onPressed: () async {
          await Navigator.pushNamed(context, AppRoutes.newSurvey);
          if (mounted) _loadData();
        },
        tooltip: 'Create new survey',
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// Private sub-widgets
// ═══════════════════════════════════════════════════════════════════════════

/// Premium greeting card with avatar and welcome text.
class _GreetingCard extends StatelessWidget {
  const _GreetingCard({
    required this.displayName,
  });

  final String displayName;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final initial = (displayName.isNotEmpty ? displayName[0] : 'S')
        .toUpperCase();

    return AppCard(
      variant: AppCardVariant.outlined,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          // Avatar with subtle ring
          Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: theme.colorScheme.primaryContainer,
                width: 2,
              ),
            ),
            child: CircleAvatar(
              radius: 24,
              backgroundColor: theme.colorScheme.primaryContainer,
              child: Semantics(
                label: displayName,
                child: Text(
                  initial,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: AppTypography.bold,
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Welcome back,',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    letterSpacing: 0.1,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  displayName,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: AppTypography.bold,
                  ),
                ),
              ],
            ),
          ),
          const _SyncBadge(),
        ],
      ),
    );
  }
}

/// Compact sync status badge — self-watches [SyncProvider].
class _SyncBadge extends StatelessWidget {
  const _SyncBadge();

  @override
  Widget build(BuildContext context) {
    final syncProvider = context.watch<SyncProvider>();
    if (syncProvider.isSyncing) {
      return const StatusBadge(variant: BadgeVariant.info, label: 'Syncing');
    }
    if (syncProvider.hasPendingSurveys) {
      return StatusBadge(
        variant: BadgeVariant.warning,
        label: '${syncProvider.pendingCount} pending',
      );
    }
    if (syncProvider.lastSyncTime != null) {
      return const StatusBadge(variant: BadgeVariant.success, label: 'Synced');
    }
    return const SizedBox.shrink();
  }
}

/// Sync status card — self-watches [ConnectivityProvider] and [SyncProvider].
class _SyncStatusCard extends StatelessWidget {
  const _SyncStatusCard();

  @override
  Widget build(BuildContext context) {
    final syncProvider = context.watch<SyncProvider>();
    final connectivity = context.watch<ConnectivityProvider>();
    final theme = Theme.of(context);

    return AppCard(
      variant: AppCardVariant.outlined,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.xs),
            decoration: BoxDecoration(
              color: connectivity.isConnected
                  ? AppColors.syncedColor.withValues(alpha: 0.12)
                  : theme.colorScheme.error.withValues(alpha: 0.12),
              borderRadius: AppRadius.smRadius,
            ),
            child: Icon(
              connectivity.isConnected
                  ? Icons.wifi_rounded
                  : Icons.wifi_off_rounded,
              color: connectivity.isConnected
                  ? AppColors.syncedColor
                  : theme.colorScheme.error,
              size: 24,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  connectivity.isConnected ? 'Online' : 'Offline',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: AppTypography.semiBold,
                    letterSpacing: 0.1,
                  ),
                ),
                const SizedBox(height: 2),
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
          const _SyncButton(),
        ],
      ),
    );
  }
}

/// Sync now button — self-watches [SyncProvider], uses [AppButton].
class _SyncButton extends StatelessWidget {
  const _SyncButton();

  @override
  Widget build(BuildContext context) {
    final syncProvider = context.watch<SyncProvider>();
    final isLoading = syncProvider.isSyncing;

    return AppButton(
      label: 'Sync',
      variant: AppButtonVariant.secondary,
      size: AppButtonSize.small,
      leading: const Icon(Icons.sync_rounded, size: 16),
      loading: isLoading,
      onPressed: isLoading
          ? null
          : () {
              syncProvider.triggerManualSync();
              AppSnackbar.info(context, 'Syncing...');
            },
    );
  }
}

/// A quick-action tile with icon container, title, subtitle, and chevron.
class _QuickActionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Color color;

  const _QuickActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: AppCard(
        onTap: onTap,
        child: ListTile(
          leading: Container(
            padding: const EdgeInsets.all(AppSpacing.xs),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: AppRadius.smRadius,
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          title: Text(
            title,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: AppTypography.semiBold,
              letterSpacing: 0.1,
            ),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(
              subtitle,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          trailing: Icon(
            Icons.chevron_right_rounded,
            color: theme.colorScheme.onSurfaceVariant,
            size: 20,
          ),
          onTap: onTap,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.xs,
          ),
        ),
      ),
    );
  }
}
