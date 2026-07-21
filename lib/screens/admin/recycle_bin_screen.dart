import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:phia_farmer_survey/config/constants.dart';
import 'package:phia_farmer_survey/config/theme/app_spacing.dart';
import 'package:phia_farmer_survey/core/widgets/app_card.dart';
import 'package:phia_farmer_survey/core/widgets/app_snackbar.dart';
import 'package:phia_farmer_survey/core/widgets/confirmation_dialog.dart';
import 'package:phia_farmer_survey/core/widgets/empty_state.dart';
import 'package:phia_farmer_survey/models/audit_log_model.dart';
import 'package:phia_farmer_survey/models/survey_model.dart';
import 'package:phia_farmer_survey/providers/auth_provider.dart';
import 'package:phia_farmer_survey/providers/survey_provider.dart';
import 'package:phia_farmer_survey/services/audit_service.dart';
import 'package:phia_farmer_survey/utils/formatters.dart';
import 'package:phia_farmer_survey/widgets/loading_overlay.dart';

class RecycleBinScreen extends StatefulWidget {
  const RecycleBinScreen({super.key});
  @override
  State<RecycleBinScreen> createState() => _RecycleBinScreenState();
}

class _RecycleBinScreenState extends State<RecycleBinScreen> {
  bool _isBusy = false;

  @override
  void initState() { super.initState(); context.read<SurveyProvider>().loadDeletedSurveys(); }

  Future<void> _restore(SurveyModel survey) async {
    final auth = context.read<AuthProvider>(); final provider = context.read<SurveyProvider>();
    final confirmed = await AppDialog.show(context: context, title: 'Restore Survey',
        description: 'Restore this survey? It will reappear in the active survey lists.',
        confirmLabel: 'Restore', variant: DialogVariant.normal, icon: Icons.restore_rounded);
    if (confirmed != true || !mounted) return;

    setState(() => _isBusy = true);
    final success = await provider.restoreSurvey(survey.surveyId, auth.currentUserId ?? '');
    if (!mounted) return; setState(() => _isBusy = false);

    if (success) {
      await AuditService.instance.logEvent(userId: auth.currentUserId ?? '', userName: auth.displayName,
          userRole: auth.currentUser?.role ?? 'admin', targetType: 'survey', action: AuditAction.surveyRestored,
          targetId: survey.surveyId, details: {'name': survey.farmerName, 'surveyId': survey.surveyId});
      await provider.loadDeletedSurveys();
      if (mounted) AppSnackbar.success(context, 'Survey restored');
    } else if (mounted) {
      if (provider.error != null) AppSnackbar.error(context, provider.error!);
    }
  }

  Future<void> _permanentlyDelete(SurveyModel survey) async {
    final auth = context.read<AuthProvider>(); final provider = context.read<SurveyProvider>();
    final confirmed = await AppDialog.show(context: context, title: 'Permanently Delete',
        description: 'This will permanently erase the survey and its photo from the server. This action cannot be undone.',
        confirmLabel: 'Delete Permanently', variant: DialogVariant.danger, icon: Icons.delete_forever_rounded);
    if (confirmed != true || !mounted) return;

    setState(() => _isBusy = true);
    final success = await provider.permanentlyDeleteSurvey(survey.surveyId, photoStoragePath: survey.photoStoragePath);
    if (!mounted) return; setState(() => _isBusy = false);

    if (success) {
      await AuditService.instance.logEvent(userId: auth.currentUserId ?? '', userName: auth.displayName,
          userRole: auth.currentUser?.role ?? 'admin', targetType: 'survey', action: AuditAction.surveyPermanentlyDeleted,
          targetId: survey.surveyId, details: {'name': survey.farmerName, 'surveyId': survey.surveyId});
      await provider.loadDeletedSurveys();
      if (mounted) AppSnackbar.success(context, 'Survey permanently deleted');
    } else if (mounted) {
      if (provider.error != null) AppSnackbar.error(context, provider.error!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context); final provider = context.watch<SurveyProvider>();

    return LoadingOverlay(isLoading: _isBusy, message: 'Processing...', child: Scaffold(
      appBar: AppBar(title: const Text('Recycle Bin')),
      body: Column(children: [
        Container(
          width: double.infinity, padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
          color: theme.colorScheme.surfaceContainerHighest,
          child: Row(children: [
            Icon(Icons.info_outline_rounded, size: 18, color: theme.colorScheme.onSurfaceVariant),
            const SizedBox(width: AppSpacing.xs),
            Expanded(child: Text(
              'Deleted surveys are retained for ${AppConstants.recycleBinRetentionDays} days before permanent deletion is recommended.',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant))),
          ]),
        ),
        Expanded(child: provider.isLoading
            ? const Center(child: CircularProgressIndicator())
            : provider.surveys.isEmpty
                ? const EmptyState(icon: Icons.delete_outline_rounded, title: 'Recycle Bin is Empty',
                    description: 'Soft-deleted surveys will appear here for recovery.')
                : RefreshIndicator(onRefresh: provider.loadDeletedSurveys,
                    child: ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
                      itemCount: provider.surveys.length,
                      separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
                      itemBuilder: (_, i) => _DeletedTile(survey: provider.surveys[i],
                          onRestore: () => _restore(provider.surveys[i]), onDelete: () => _permanentlyDelete(provider.surveys[i])),
                    ))),
      ]),
    ));
  }
}

class _DeletedTile extends StatelessWidget {
  final SurveyModel survey; final VoidCallback onRestore; final VoidCallback onDelete;
  const _DeletedTile({required this.survey, required this.onRestore, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final deletedAt = survey.deletedAt != null ? AppFormatters.formatDateTime(survey.deletedAt!) : 'Unknown';
    return AppCard(padding: const EdgeInsets.all(AppSpacing.md), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Expanded(child: Text(survey.farmerName,
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600))),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(color: theme.colorScheme.errorContainer, borderRadius: BorderRadius.circular(8)),
          child: Text('DELETED', style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onErrorContainer, fontWeight: FontWeight.w700)),
        ),
      ]),
      const SizedBox(height: AppSpacing.xxs),
      Text('${survey.village}, ${survey.block} · ${survey.mobileNumber}',
          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
      Text('Deleted: $deletedAt',
          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
      const SizedBox(height: AppSpacing.sm),
      Row(children: [
        OutlinedButton.icon(onPressed: onRestore, icon: const Icon(Icons.restore_rounded, size: 18), label: const Text('Restore')),
        const SizedBox(width: AppSpacing.sm),
        OutlinedButton.icon(onPressed: onDelete, icon: const Icon(Icons.delete_forever_rounded, size: 18), label: const Text('Delete'),
            style: OutlinedButton.styleFrom(foregroundColor: theme.colorScheme.error)),
      ]),
    ]));
  }
}
