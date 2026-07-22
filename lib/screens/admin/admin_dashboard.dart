import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:phia_farmer_survey/config/routes.dart';
import 'package:phia_farmer_survey/config/theme/app_radius.dart';
import 'package:phia_farmer_survey/config/theme/app_spacing.dart';
import 'package:phia_farmer_survey/config/theme/app_typography.dart';
import 'package:phia_farmer_survey/core/widgets/animated_entry.dart';
import 'package:phia_farmer_survey/core/widgets/app_card.dart';
import 'package:phia_farmer_survey/core/widgets/app_fab.dart';
import 'package:phia_farmer_survey/core/widgets/confirmation_dialog.dart';
import 'package:phia_farmer_survey/core/widgets/section_header.dart';
import 'package:phia_farmer_survey/core/widgets/status_badge.dart';
import 'package:phia_farmer_survey/providers/auth_provider.dart';
import 'package:phia_farmer_survey/providers/connectivity_provider.dart';
import 'package:phia_farmer_survey/providers/survey_provider.dart';
import 'package:phia_farmer_survey/providers/sync_provider.dart';
import 'package:phia_farmer_survey/core/widgets/empty_state.dart';
import 'package:phia_farmer_survey/widgets/connectivity_banner.dart';
import 'package:phia_farmer_survey/widgets/stat_card.dart';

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
    final confirmed = await AppDialog.show(
      context: context,
      title: 'Sign Out',
      description: 'Are you sure you want to sign out?',
      confirmLabel: 'Sign Out',
      variant: DialogVariant.danger,
      icon: Icons.logout,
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
    final error = context.watch<SurveyProvider>().error;

    if (error != null) {
      return Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              const ConnectivityBanner(),
              Expanded(
                child: Center(
                  child: EmptyState(
                    icon: Icons.error_outline_rounded,
                    title: 'Failed to Load',
                    description: error,
                    primaryLabel: 'Retry',
                    onPrimary: () => _loadData(),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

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
                    const _SyncBanner(),
                    const SizedBox(height: AppSpacing.md),

                    AnimatedEntry(
                      index: 0,
                      child: _AdminGreetingCard(onLogout: _handleLogout),
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    const AnimatedEntry(
                      index: 1,
                      child: _StatsGrid(),
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    const AnimatedEntry(
                      index: 2,
                      child: SectionHeader(title: 'Management'),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    AnimatedEntry(
                      index: 3,
                      child: _AdminActionTile(
                        icon: Icons.assignment_outlined,
                        title: 'All Surveys',
                        subtitle: 'View and manage all survey data',
                        onTap: () => Navigator.pushNamed(
                            context, AppRoutes.allSurveys),
                      ),
                    ),
                    AnimatedEntry(
                      index: 4,
                      child: _AdminActionTile(
                        icon: Icons.map_outlined,
                        title: 'Map View',
                        subtitle: 'See survey locations on the map',
                        onTap: () => Navigator.pushNamed(
                            context, AppRoutes.mapViewScreen),
                      ),
                    ),
                    AnimatedEntry(
                      index: 5,
                      child: _AdminActionTile(
                        icon: Icons.people_outlined,
                        title: 'Staff Management',
                        subtitle: 'Add, edit, and manage staff accounts',
                        onTap: () => Navigator.pushNamed(
                            context, AppRoutes.staffManagement),
                      ),
                    ),
                    AnimatedEntry(
                      index: 6,
                      child: _AdminActionTile(
                        icon: Icons.file_download_outlined,
                        title: 'Export Data',
                        subtitle: 'Download survey data as Excel or CSV',
                        onTap: () => Navigator.pushNamed(
                            context, AppRoutes.exportData),
                      ),
                    ),
                    AnimatedEntry(
                      index: 7,
                      child: _AdminActionTile(
                        icon: Icons.delete_outline,
                        title: 'Recycle Bin',
                        subtitle: 'View and restore deleted surveys',
                        onTap: () => Navigator.pushNamed(
                            context, AppRoutes.recycleBin),
                      ),
                    ),
                    AnimatedEntry(
                      index: 8,
                      child: _AdminActionTile(
                        icon: Icons.history,
                        title: 'Audit Log',
                        subtitle: 'View system activity history',
                        onTap: () => Navigator.pushNamed(
                            context, AppRoutes.auditLog),
                      ),
                    ),
                    AnimatedEntry(
                      index: 9,
                      child: _AdminActionTile(
                        icon: Icons.person_outline,
                        title: 'My Profile',
                        subtitle: 'View and manage your account',
                        onTap: () => Navigator.pushNamed(
                            context, AppRoutes.adminProfile),
                      ),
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
      ),
    );
  }
}

/// Admin greeting header — self-watches [AuthProvider].
class _AdminGreetingCard extends StatelessWidget {
  final VoidCallback onLogout;
  const _AdminGreetingCard({required this.onLogout});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final theme = Theme.of(context);
    final displayName = auth.displayName;

    return Semantics(
      label: 'Admin: $displayName',
      child: AppCard(
        variant: AppCardVariant.outlined,
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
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
                child: Icon(
                  Icons.admin_panel_settings,
                  color: theme.colorScheme.onPrimaryContainer,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Admin Dashboard',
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
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            _LogoutButton(onPressed: onLogout),
          ],
        ),
      ),
    );
  }
}

/// Stats grid — self-watches [SurveyProvider] for admin dashboard stats.
class _StatsGrid extends StatelessWidget {
  const _StatsGrid();

  @override
  Widget build(BuildContext context) {
    final stats = context.watch<SurveyProvider>().adminDashboardStats;
    final theme = Theme.of(context);

    return Semantics(
      label: 'Dashboard statistics',
      child: GridView.count(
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
            icon: Icons.assignment,
            color: theme.colorScheme.primary,
            onTap: () => Navigator.pushNamed(context, AppRoutes.allSurveys),
          ),
          StatCard(
            label: 'Today',
            value: '${stats.todayCount}',
            icon: Icons.today,
            color: theme.colorScheme.tertiary,
          ),
          StatCard(
            label: 'This Week',
            value: '${stats.weekCount}',
            icon: Icons.date_range,
            color: theme.colorScheme.tertiary,
          ),
          StatCard(
            label: 'This Month',
            value: '${stats.monthCount}',
            icon: Icons.calendar_month,
            color: theme.colorScheme.secondary,
          ),
        ],
      ),
    );
  }
}

/// Sync status banner — self-watches [SurveyProvider].
class _SyncBanner extends StatelessWidget {
  const _SyncBanner();

  @override
  Widget build(BuildContext context) {
    final stats = context.watch<SurveyProvider>().adminDashboardStats;
    final hasFailed = stats.failedSync > 0;
    final hasPending = stats.pendingSync > 0;
    final failedCount = stats.failedSync;
    final pendingCount = stats.pendingSync;
    final theme = Theme.of(context);

    return AppCard(
      variant: AppCardVariant.outlined,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      child: Row(
        children: [
          StatusBadge(
            variant: hasFailed
                ? BadgeVariant.error
                : hasPending
                    ? BadgeVariant.warning
                    : BadgeVariant.success,
            label: hasFailed
                ? '$failedCount failed'
                : hasPending
                    ? '$pendingCount pending'
                    : 'All synced',
          ),
          const Spacer(),
          Icon(
            hasFailed
                ? Icons.cloud_off_rounded
                : hasPending
                    ? Icons.cloud_upload_rounded
                    : Icons.cloud_done_rounded,
            size: 20,
            color: hasFailed
                ? theme.colorScheme.error
                : hasPending
                    ? theme.colorScheme.tertiary
                    : theme.colorScheme.primary,
          ),
        ],
      ),
    );
  }
}

/// Small logout icon button with proper tap target.
class _LogoutButton extends StatelessWidget {
  final VoidCallback onPressed;
  const _LogoutButton({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.logout),
      onPressed: onPressed,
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

    return Semantics(
      label: title,
      hint: subtitle,
      child: AppCard(
        margin: const EdgeInsets.only(bottom: AppSpacing.sm),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm, vertical: AppSpacing.xs,
          ),
          leading: Container(
            padding: const EdgeInsets.all(AppSpacing.xs),
            decoration: BoxDecoration(
              color: tileColor.withValues(alpha: 0.12),
              borderRadius: AppRadius.smRadius,
            ),
            child: Icon(icon, color: tileColor, size: 24),
          ),
          title: Text(title,
              style: theme.textTheme.titleSmall
                  ?.copyWith(fontWeight: AppTypography.semiBold, letterSpacing: 0.1)),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(subtitle,
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          ),
          trailing: Icon(Icons.chevron_right_rounded,
              color: theme.colorScheme.onSurfaceVariant, size: 20),
          onTap: onTap,
        ),
      ),
    );
  }
}
