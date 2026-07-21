import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:phia_farmer_survey/config/theme/app_spacing.dart';
import 'package:phia_farmer_survey/core/widgets/app_button.dart';
import 'package:phia_farmer_survey/core/widgets/empty_state.dart';
import 'package:phia_farmer_survey/providers/auth_provider.dart';
import 'package:phia_farmer_survey/providers/survey_provider.dart';
import 'package:phia_farmer_survey/providers/sync_provider.dart';
import 'package:phia_farmer_survey/widgets/survey_card.dart';

/// Displays surveys that are pending synchronization.
class PendingSyncScreen extends StatefulWidget {
  const PendingSyncScreen({super.key});

  @override
  State<PendingSyncScreen> createState() => _PendingSyncScreenState();
}

class _PendingSyncScreenState extends State<PendingSyncScreen> {
  String? _lastSyncKey;

  @override
  void initState() {
    super.initState();
    _loadPending();
  }

  void _loadPending() {
    final userId = context.read<AuthProvider>().currentUserId;
    if (userId == null) return;
    context.read<SurveyProvider>().loadPendingSyncSurveys(userId);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SurveyProvider>();
    final syncProvider = context.watch<SyncProvider>();

    final syncKey = '${syncProvider.lastSyncTime}';
    if (syncKey != _lastSyncKey) {
      _lastSyncKey = syncKey;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _loadPending();
      });
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pending Sync'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.sm),
            child: AppButton(
              label: syncProvider.isSyncing ? 'Syncing...' : 'Sync Now',
              onPressed:
                  syncProvider.isSyncing ? null : () => syncProvider.triggerManualSync(),
              variant: AppButtonVariant.text,
              loading: syncProvider.isSyncing,
              leading: syncProvider.isSyncing
                  ? null
                  : const Icon(Icons.sync_rounded, size: 18),
            ),
          ),
        ],
      ),
      body: _buildBody(provider, syncProvider),
    );
  }

  Widget _buildBody(SurveyProvider provider, SyncProvider syncProvider) {
    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (provider.pendingSyncSurveys.isEmpty) {
      return const EmptyState(
        icon: Icons.cloud_done,
        title: 'All Synced!',
        description: 'No surveys are waiting to be uploaded.',
      );
    }
    return RefreshIndicator(
      onRefresh: () async => _loadPending(),
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        itemCount: provider.pendingSyncSurveys.length,
        itemBuilder: (context, index) {
          return SurveyCard(
            survey: provider.pendingSyncSurveys[index],
          );
        },
      ),
    );
  }
}
