import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:phia_farmer_survey/config/theme/app_colors.dart';
import 'package:phia_farmer_survey/config/constants.dart';
import 'package:phia_farmer_survey/providers/auth_provider.dart';
import 'package:phia_farmer_survey/providers/survey_provider.dart';
import 'package:phia_farmer_survey/models/survey_model.dart';
import 'package:phia_farmer_survey/services/audit_service.dart';
import 'package:phia_farmer_survey/models/audit_log_model.dart';
import 'package:phia_farmer_survey/utils/formatters.dart';
import 'package:phia_farmer_survey/widgets/empty_state.dart';
import 'package:phia_farmer_survey/widgets/loading_overlay.dart';
import 'package:phia_farmer_survey/widgets/confirmation_dialog.dart';

/// Admin recycle bin: view, restore, and permanently delete soft-deleted
/// surveys. Deleted records are retained for [AppConstants.recycleBinRetentionDays]
/// days before permanent deletion is recommended.
class RecycleBinScreen extends StatefulWidget {
  const RecycleBinScreen({super.key});

  @override
  State<RecycleBinScreen> createState() => _RecycleBinScreenState();
}

class _RecycleBinScreenState extends State<RecycleBinScreen> {
  bool _isBusy = false;

  @override
  void initState() {
    super.initState();
    context.read<SurveyProvider>().loadDeletedSurveys();
  }

  Future<void> _restore(SurveyModel survey) async {
    final auth = context.read<AuthProvider>();
    final provider = context.read<SurveyProvider>();

    final confirmed = await ConfirmationDialog.show(
      context,
      title: 'Restore Survey',
      message:
          'Restore this survey? It will reappear in the active survey lists.',
      confirmLabel: 'Restore',
      icon: Icons.restore_rounded,
      confirmColor: AppColors.primaryGreen,
    );
    if (confirmed != true || !mounted) return;

    setState(() => _isBusy = true);
    final success = await provider.restoreSurvey(
      survey.surveyId,
      auth.currentUserId ?? '',
    );
    if (!mounted) return;
    setState(() => _isBusy = false);

    if (success) {
      await AuditService.instance.logEvent(
        userId: auth.currentUserId ?? '',
        userName: auth.displayName,
        userRole: auth.currentUser?.role ?? 'admin',
        targetType: 'survey',
        action: AuditAction.surveyRestored,
        targetId: survey.surveyId,
        details: {
          'name': survey.farmerName,
          'surveyId': survey.surveyId,
        },
      );
      await provider.loadDeletedSurveys();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Survey restored'),
            backgroundColor: AppColors.primaryGreen,
          ),
        );
      }
    } else if (mounted) {
      _showError(provider.error);
    }
  }

  Future<void> _permanentlyDelete(SurveyModel survey) async {
    final auth = context.read<AuthProvider>();
    final provider = context.read<SurveyProvider>();

    final confirmed = await ConfirmationDialog.show(
      context,
      title: 'Permanently Delete',
      message:
          'This will permanently erase the survey and its photo from the server. '
          'This action cannot be undone.',
      confirmLabel: 'Delete Permanently',
      icon: Icons.delete_forever_rounded,
      confirmColor: Colors.red,
    );
    if (confirmed != true || !mounted) return;

    setState(() => _isBusy = true);
    final success = await provider.permanentlyDeleteSurvey(
      survey.surveyId,
      photoStoragePath: survey.photoStoragePath,
    );
    if (!mounted) return;
    setState(() => _isBusy = false);

    if (success) {
      await AuditService.instance.logEvent(
        userId: auth.currentUserId ?? '',
        userName: auth.displayName,
        userRole: auth.currentUser?.role ?? 'admin',
        targetType: 'survey',
        action: AuditAction.surveyPermanentlyDeleted,
        targetId: survey.surveyId,
        details: {
          'name': survey.farmerName,
          'surveyId': survey.surveyId,
        },
      );
      await provider.loadDeletedSurveys();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Survey permanently deleted'),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    } else if (mounted) {
      _showError(provider.error);
    }
  }

  void _showError(String? message) {
    if (message == null) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red.shade700,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final provider = context.watch<SurveyProvider>();

    return LoadingOverlay(
      isLoading: _isBusy,
      message: 'Processing...',
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Recycle Bin'),
          centerTitle: true,
        ),
        body: Column(
          children: [
            // Retention notice
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              color: Colors.amber.shade50,
              child: Row(
                children: [
                  Icon(Icons.info_outline_rounded,
                      size: 18, color: Colors.amber.shade800),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Deleted surveys are retained for '
                      '${AppConstants.recycleBinRetentionDays} days before permanent '
                      'deletion is recommended.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.amber.shade900,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: provider.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : provider.surveys.isEmpty
                      ? const EmptyState(
                          icon: Icons.delete_outline_rounded,
                          title: 'Recycle Bin is Empty',
                          description:
                              'Soft-deleted surveys will appear here for recovery.',
                        )
                      : RefreshIndicator(
                          onRefresh: provider.loadDeletedSurveys,
                          child: ListView.separated(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 12),
                            itemCount: provider.surveys.length,
                            separatorBuilder: (_, __) => const SizedBox(height: 8),
                            itemBuilder: (context, index) {
                              final survey = provider.surveys[index];
                              return _DeletedSurveyTile(
                                survey: survey,
                                onRestore: () => _restore(survey),
                                onDelete: () => _permanentlyDelete(survey),
                              );
                            },
                          ),
                        ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DeletedSurveyTile extends StatelessWidget {
  final SurveyModel survey;
  final VoidCallback onRestore;
  final VoidCallback onDelete;

  const _DeletedSurveyTile({
    required this.survey,
    required this.onRestore,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final deletedAt = survey.deletedAt != null
        ? AppFormatters.formatDateTime(survey.deletedAt!)
        : 'Unknown';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    survey.farmerName,
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                ),
                Chip(
                  label: const Text('DELETED',
                      style:
                          TextStyle(fontSize: 10, fontWeight: FontWeight.w700)),
                  backgroundColor: Colors.red.shade50,
                  side: BorderSide(color: Colors.red.shade200),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${survey.village}, ${survey.block} · ${survey.mobileNumber}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'Deleted: $deletedAt',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                OutlinedButton.icon(
                  onPressed: onRestore,
                  icon: const Icon(Icons.restore_rounded, size: 18),
                  label: const Text('Restore'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primaryGreen,
                    side: BorderSide(
                        color: AppColors.primaryGreen.withOpacity(0.4)),
                  ),
                ),
                const SizedBox(width: 12),
                OutlinedButton.icon(
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete_forever_rounded, size: 18),
                  label: const Text('Delete'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red.shade700,
                    side: BorderSide(color: Colors.red.shade200),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
