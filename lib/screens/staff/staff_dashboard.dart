import 'package:flutter/material.dart';
import 'package:phia_farmer_survey/core/widgets/animated_entry.dart';
import 'package:phia_farmer_survey/widgets/dashboard_header.dart';
import 'package:phia_farmer_survey/widgets/quick_action_tile.dart';
import 'package:phia_farmer_survey/widgets/sync_status_card.dart';
import 'package:phia_farmer_survey/widgets/v2_stat_card.dart';
import 'package:provider/provider.dart';
import 'package:phia_farmer_survey/config/routes.dart';
import 'package:phia_farmer_survey/config/theme/v2_app_spacing.dart';
import 'package:phia_farmer_survey/core/widgets/app_fab.dart';
import 'package:phia_farmer_survey/core/widgets/confirmation_dialog.dart';
import 'package:phia_farmer_survey/providers/auth_provider.dart';
import 'package:phia_farmer_survey/providers/survey_provider.dart';
import 'package:phia_farmer_survey/providers/sync_provider.dart';
import 'package:phia_farmer_survey/providers/connectivity_provider.dart';
import 'package:phia_farmer_survey/widgets/connectivity_banner.dart';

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
      variant: DialogVariant.danger,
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
                  padding: const EdgeInsets.all(V2AppSpacing.md),
                  children: [
                    AnimatedEntry(
                        child: DashboardHeader(displayName: auth.displayName)),
                    const SizedBox(height: V2AppSpacing.lg),
                    AnimatedEntry(
                      index: 1,
                      child: GridView.count(
                        crossAxisCount: 2,
                        mainAxisSpacing: V2AppSpacing.md,
                        crossAxisSpacing: V2AppSpacing.md,
                        childAspectRatio: 1.2,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        children: [
                          V2StatCard(
                            label: 'Total Surveys',
                            value: '${stats.total}',
                            icon: Icons.assignment_outlined,
                            color: theme.colorScheme.primary,
                            onTap: () =>
                                Navigator.pushNamed(context, AppRoutes.mySurveys),
                          ),
                          V2StatCard(
                            label: 'Drafts',
                            value: '${stats.drafts}',
                            icon: Icons.edit_note_outlined,
                            color: theme.colorScheme.secondary,
                            onTap: () => Navigator.pushNamed(
                                context, AppRoutes.draftSurveys),
                          ),
                          V2StatCard(
                            label: 'Pending Sync',
                            value: '${stats.pendingSync}',
                            icon: Icons.cloud_upload_outlined,
                            color: theme.colorScheme.tertiary,
                            onTap: () => Navigator.pushNamed(
                                context, AppRoutes.pendingSync),
                          ),
                          V2StatCard(
                            label: 'Synced',
                            value: '${stats.synced}',
                            icon: Icons.cloud_done_outlined,
                            color: Colors.green.shade600,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: V2AppSpacing.lg),
                    const AnimatedEntry(index: 2, child: V2SyncStatusCard()),
                    const SizedBox(height: V2AppSpacing.lg),
                    AnimatedEntry(
                      index: 3,
                      child: Text('Quick Actions',
                          style: theme.textTheme.titleMedium),
                    ),
                    const SizedBox(height: V2AppSpacing.sm),
                    AnimatedEntry(
                      index: 4,
                      child: V2QuickActionTile(
                        icon: Icons.list_alt_rounded,
                        title: 'My Surveys',
                        subtitle: 'View all your submitted surveys',
                        color: theme.colorScheme.primary,
                        onTap: () =>
                            Navigator.pushNamed(context, AppRoutes.mySurveys),
                      ),
                    ),
                    AnimatedEntry(
                      index: 5,
                      child: V2QuickActionTile(
                        icon: Icons.drafts_outlined,
                        title: 'Draft Surveys',
                        subtitle: 'Continue working on saved drafts',
                        color: theme.colorScheme.secondary,
                        onTap: () =>
                            Navigator.pushNamed(context, AppRoutes.draftSurveys),
                      ),
                    ),
                    AnimatedEntry(
                      index: 6,
                      child: V2QuickActionTile(
                          icon: Icons.unarchive_outlined,
                          title: 'Pending Sync',
                          subtitle: 'Surveys waiting to be uploaded',
                          color: theme.colorScheme.tertiary,
                          onTap: () => Navigator.pushNamed(
                              context, AppRoutes.pendingSync)),
                    ),
                    AnimatedEntry(
                      index: 7,
                      child: V2QuickActionTile(
                        icon: Icons.person_outline_rounded,
                        title: 'My Profile',
                        subtitle: 'View and manage your profile',
                        color: theme.colorScheme.onSurfaceVariant,
                        onTap: () =>
                            Navigator.pushNamed(context, AppRoutes.staffProfile),
                      ),
                    ),
                    AnimatedEntry(
                      index: 8,
                      child: V2QuickActionTile(
                        icon: Icons.logout_rounded,
                        title: 'Sign Out',
                        subtitle: 'Sign out of your account',
                        color: theme.colorScheme.error,
                        onTap: _handleLogout,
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
        tooltip: 'Create new survey',
      ),
    );
  }
}
