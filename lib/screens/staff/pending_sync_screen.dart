import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:phia_farmer_survey/providers/auth_provider.dart';
import 'package:phia_farmer_survey/providers/survey_provider.dart';
import 'package:phia_farmer_survey/providers/sync_provider.dart';
import 'package:phia_farmer_survey/widgets/survey_card.dart';
import 'package:phia_farmer_survey/widgets/empty_state.dart';

/// Displays surveys that are pending synchronization.
class PendingSyncScreen extends StatefulWidget {
  const PendingSyncScreen({super.key});

  @override
  State<PendingSyncScreen> createState() => _PendingSyncScreenState();
}

class _PendingSyncScreenState extends State<PendingSyncScreen> {
  /// Tracks the last sync timestamp so we can refresh the pending list
  /// when a background sync completes without user interaction.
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

    // Refresh pending list when a background sync completes. The key
    // changes whenever SyncProvider finishes a sync cycle, which triggers
    // a controlled reload without polling or manual refresh.
    final syncKey = '${syncProvider.lastSyncTime}';
    if (syncKey != _lastSyncKey) {
      _lastSyncKey = syncKey;
      // Schedule outside the build cycle to avoid rebuilding during build.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _loadPending();
      });
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pending Sync'),
        actions: [
          TextButton.icon(
            onPressed: syncProvider.isSyncing
                ? null
                : () async {
                    await syncProvider.triggerManualSync();
                    if (mounted) _loadPending();
                  },
            icon: syncProvider.isSyncing
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.sync),
            label: Text(syncProvider.isSyncing ? 'Syncing...' : 'Sync Now'),
          ),
        ],
      ),
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : provider.pendingSyncSurveys.isEmpty
              ? const EmptyState(
                  icon: Icons.cloud_done,
                  title: 'All Synced!',
                  description: 'No surveys are waiting to be uploaded.',
                )
              : RefreshIndicator(
                  onRefresh: () async => _loadPending(),
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: provider.pendingSyncSurveys.length,
                    itemBuilder: (context, index) {
                      return SurveyCard(
                        survey: provider.pendingSyncSurveys[index],
                      );
                    },
                  ),
                ),
    );
  }
}
