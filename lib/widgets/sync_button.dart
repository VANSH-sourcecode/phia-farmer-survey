import 'package:flutter/material.dart';
import 'package:phia_farmer_survey/core/widgets/app_snackbar.dart';
import 'package:phia_farmer_survey/providers/sync_provider.dart';
import 'package:provider/provider.dart';

class SyncButton extends StatelessWidget {
  const SyncButton({super.key});

  @override
  Widget build(BuildContext context) {
    final syncProvider = context.watch<SyncProvider>();
    final isLoading = syncProvider.isSyncing;

    return FilledButton.icon(
      onPressed: isLoading
          ? null
          : () {
              syncProvider.triggerManualSync();
              AppSnackbar.info(context, 'Manual sync triggered...');
            },
      icon: isLoading
          ? const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Icon(Icons.sync_rounded, size: 16),
      label: Text(isLoading ? 'Syncing...' : 'Sync Now'),
    );
  }
}
