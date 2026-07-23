import 'package:flutter/material.dart';
import 'package:phia_farmer_survey/config/routes.dart';
import 'package:phia_farmer_survey/config/theme/v2_app_radius.dart';
import 'package:phia_farmer_survey/config/theme/v2_app_spacing.dart';
import 'package:phia_farmer_survey/core/widgets/animated_entry.dart';
import 'package:phia_farmer_survey/core/widgets/app_fab.dart';
import 'package:phia_farmer_survey/core/widgets/confirmation_dialog.dart';
import 'package:phia_farmer_survey/providers/auth_provider.dart';
import 'package:phia_farmer_survey/providers/connectivity_provider.dart';
import 'package:phia_farmer_survey/providers/survey_provider.dart';
import 'package:phia_farmer_survey/providers/sync_provider.dart';
import 'package:phia_farmer_survey/services/database/database_service.dart';
import 'package:phia_farmer_survey/widgets/connectivity_banner.dart';
import 'package:phia_farmer_survey/widgets/dashboard_header.dart';
import 'package:phia_farmer_survey/widgets/premium_background.dart';
import 'package:phia_farmer_survey/widgets/quick_action_tile.dart';
import 'package:phia_farmer_survey/widgets/recent_activity_section.dart';
import 'package:phia_farmer_survey/widgets/sync_status_card.dart';
import 'package:phia_farmer_survey/widgets/v2_stat_card.dart';
import 'package:provider/provider.dart';

class StaffDashboard extends StatefulWidget {
  const StaffDashboard({super.key});

  @override
  State<StaffDashboard> createState() => _StaffDashboardState();
}

class _StaffDashboardState extends State<StaffDashboard> {
  bool _loadingStats = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    final userId = context.read<AuthProvider>().currentUserId;
    if (userId == null) {
      if (mounted) setState(() => _loadingStats = false);
      return;
    }
    context.read<SurveyProvider>().loadDashboardStats(userId);
    context.read<SyncProvider>().initialize(userId);
    context.read<ConnectivityProvider>().initialize();
    // Gate the stats skeleton on the same query completing.
    DatabaseService.instance
        .getStaffDashboardStats(userId)
        .then((_) {
      if (mounted) setState(() => _loadingStats = false);
    });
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
    final surveyProvider = context.watch<SurveyProvider>();
    final theme = Theme.of(context);
    final stats = surveyProvider.staffDashboardStats;
    final maxWidth = MediaQuery.of(context).size.width;
    final isWide = maxWidth >= 600;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: PremiumBackground(
        child: SafeArea(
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
                        child: const DashboardHero(),
                      ),
                      const SizedBox(height: V2AppSpacing.lg),
                      AnimatedEntry(
                        index: 1,
                        child: _loadingStats
                            ? const FeaturedStatCard(
                                label: 'Total Surveys',
                                value: '0',
                                icon: Icons.assignment_outlined,
                                color: Colors.transparent,
                              )
                            : FeaturedStatCard(
                                label: 'Total Surveys',
                                value: '${stats.total}',
                                icon: Icons.assignment_outlined,
                                color: theme.colorScheme.primary,
                                caption: stats.todayCount > 0
                                    ? '${stats.todayCount} collected today'
                                    : 'Tap to view all your surveys',
                                onTap: () => Navigator.pushNamed(
                                    context, AppRoutes.mySurveys),
                              ),
                      ),
                      const SizedBox(height: V2AppSpacing.md),
                      AnimatedEntry(
                        index: 2,
                        child: GridView.count(
                          crossAxisCount: isWide ? 3 : 3,
                          mainAxisSpacing: V2AppSpacing.md,
                          crossAxisSpacing: V2AppSpacing.md,
                          childAspectRatio: isWide ? 1.5 : 1.25,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          children: _loadingStats
                              ? const [
                                  MiniStatTileSkeleton(),
                                  MiniStatTileSkeleton(),
                                  MiniStatTileSkeleton(),
                                ]
                              : [
                                  MiniStatTile(
                                    label: 'Drafts',
                                    value: '${stats.drafts}',
                                    icon: Icons.edit_note_outlined,
                                    color: theme.colorScheme.secondary,
                                    onTap: () => Navigator.pushNamed(
                                        context, AppRoutes.draftSurveys),
                                  ),
                                  MiniStatTile(
                                    label: 'Pending Sync',
                                    value: '${stats.pendingSync}',
                                    icon: Icons.cloud_upload_outlined,
                                    color: theme.colorScheme.tertiary,
                                    onTap: () => Navigator.pushNamed(
                                        context, AppRoutes.pendingSync),
                                  ),
                                  MiniStatTile(
                                    label: 'Synced',
                                    value: '${stats.synced}',
                                    icon: Icons.cloud_done_outlined,
                                    color: Colors.green.shade600,
                                    onTap: () => Navigator.pushNamed(
                                        context, AppRoutes.mySurveys),
                                  ),
                                ],
                        ),
                      ),
                      const SizedBox(height: V2AppSpacing.lg),
                      const AnimatedEntry(index: 3, child: V2SyncStatusCard()),
                      const SizedBox(height: V2AppSpacing.lg),
                      AnimatedEntry(
                        index: 4,
                        child: _SectionTitle(
                          title: 'Quick Actions',
                          icon: Icons.bolt_rounded,
                        ),
                      ),
                      const SizedBox(height: V2AppSpacing.sm),
                      AnimatedEntry(
                        index: 5,
                        child: GridView.count(
                          crossAxisCount: isWide ? 2 : 1,
                          mainAxisSpacing: V2AppSpacing.sm,
                          crossAxisSpacing: V2AppSpacing.sm,
                          childAspectRatio: isWide ? 3.4 : 5.0,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          children: [
                            PremiumActionTile(
                              icon: Icons.list_alt_rounded,
                              title: 'My Surveys',
                              subtitle: 'View all your submitted surveys',
                              color: theme.colorScheme.primary,
                              onTap: () => Navigator.pushNamed(
                                  context, AppRoutes.mySurveys),
                            ),
                            PremiumActionTile(
                              icon: Icons.drafts_outlined,
                              title: 'Draft Surveys',
                              subtitle: 'Continue working on saved drafts',
                              color: theme.colorScheme.secondary,
                              onTap: () => Navigator.pushNamed(
                                  context, AppRoutes.draftSurveys),
                            ),
                            PremiumActionTile(
                              icon: Icons.unarchive_outlined,
                              title: 'Pending Sync',
                              subtitle: 'Surveys waiting to be uploaded',
                              color: theme.colorScheme.tertiary,
                              onTap: () => Navigator.pushNamed(
                                  context, AppRoutes.pendingSync),
                            ),
                            PremiumActionTile(
                              icon: Icons.person_outline_rounded,
                              title: 'My Profile',
                              subtitle: 'View and manage your profile',
                              color: theme.colorScheme.onSurfaceVariant,
                              onTap: () => Navigator.pushNamed(
                                  context, AppRoutes.staffProfile),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: V2AppSpacing.lg),
                      const AnimatedEntry(index: 6, child: RecentActivitySection()),
                      const SizedBox(height: V2AppSpacing.lg),
                      AnimatedEntry(
                        index: 7,
                        child: _SignOutTile(onTap: _handleLogout),
                      ),
                      const SizedBox(height: V2AppSpacing.md),
                    ],
                  ),
                ),
              ),
            ],
          ),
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

class _SectionTitle extends StatelessWidget {
  final String title;
  final IconData icon;

  const _SectionTitle({required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: theme.colorScheme.primary.withValues(alpha: 0.14),
            borderRadius: V2AppRadius.allSm,
          ),
          child:
              Icon(icon, size: 16, color: theme.colorScheme.primary),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            letterSpacing: 0.1,
          ),
        ),
      ],
    );
  }
}

class _SignOutTile extends StatelessWidget {
  final VoidCallback onTap;

  const _SignOutTile({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: V2AppRadius.allXl,
      child: Container(
        padding: V2AppSpacing.allMd,
        decoration: BoxDecoration(
          border: Border.all(
            color: theme.colorScheme.error.withValues(alpha: 0.3),
          ),
          borderRadius: V2AppRadius.allXl,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.logout_rounded, size: 20, color: theme.colorScheme.error),
            const SizedBox(width: 8),
            Text(
              'Sign Out',
              style: theme.textTheme.titleSmall?.copyWith(
                color: theme.colorScheme.error,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
