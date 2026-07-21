import 'package:flutter/material.dart';
import 'package:phia_farmer_survey/config/theme/app_radius.dart';
import 'package:phia_farmer_survey/config/theme/app_spacing.dart';
import 'package:phia_farmer_survey/config/theme/app_typography.dart';
import 'package:phia_farmer_survey/core/widgets/app_card.dart';
import 'package:phia_farmer_survey/core/widgets/status_badge.dart';
import 'package:phia_farmer_survey/models/survey_model.dart';
import 'package:phia_farmer_survey/utils/formatters.dart';

/// Premium survey card with Terra design language.
///
/// Shows farmer name, location, mobile, land area, sync status, and timestamp.
/// Tappable for navigation to survey detail.
class SurveyCard extends StatelessWidget {
  final SurveyModel survey;
  final VoidCallback? onTap;

  const SurveyCard({
    super.key,
    required this.survey,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final hasError = survey.syncStatus == 'failed' &&
        survey.lastSyncError != null &&
        survey.lastSyncError!.isNotEmpty;

    return Semantics(
      label: 'Survey: ${survey.farmerName}, ${survey.village}',
      hint: 'Tap to view details',
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xxs,
        ),
        child: AppCard(
          onTap: onTap,
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SurveyCardHeader(survey: survey),
              if (hasError) ...[
                const SizedBox(height: AppSpacing.sm),
                _SyncErrorBanner(errorMessage: survey.lastSyncError!),
              ],
              const SizedBox(height: AppSpacing.sm),
              _SurveyDetailsRow(survey: survey),
            ],
          ),
        ),
      ),
    );
  }
}

class _SurveyCardHeader extends StatelessWidget {
  final SurveyModel survey;

  const _SurveyCardHeader({required this.survey});

  @override
  Widget build(BuildContext context) {
    final initial = survey.farmerName.isNotEmpty
        ? survey.farmerName[0].toUpperCase()
        : '?';
    final status = _syncBadgeVariant(survey.syncStatus);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _FarmerInitialAvatar(initial: initial),
        const SizedBox(width: AppSpacing.sm),
        _FarmerInfo(
          name: survey.farmerName,
          location: '${survey.village}, ${survey.block}',
        ),
        const SizedBox(width: AppSpacing.xs),
        StatusBadge(
          variant: status,
          label: _statusLabel(survey.syncStatus),
        ),
      ],
    );
  }
}

class _FarmerInitialAvatar extends StatelessWidget {
  final String initial;

  const _FarmerInitialAvatar({required this.initial});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer,
        borderRadius: AppRadius.smRadius,
      ),
      child: Center(
        child: Text(
          initial,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: AppTypography.bold,
            color: theme.colorScheme.onPrimaryContainer,
          ),
        ),
      ),
    );
  }
}

class _FarmerInfo extends StatelessWidget {
  final String name;
  final String location;

  const _FarmerInfo({required this.name, required this.location});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            name,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: AppTypography.semiBold,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            location,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _SyncErrorBanner extends StatelessWidget {
  final String errorMessage;

  const _SyncErrorBanner({required this.errorMessage});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      label: 'Sync error: $errorMessage',
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xxs,
        ),
        decoration: BoxDecoration(
          color: theme.colorScheme.errorContainer,
          borderRadius: AppRadius.smRadius,
        ),
        child: Row(
          children: [
            Icon(Icons.error_outline,
                size: 14, color: theme.colorScheme.onErrorContainer),
            const SizedBox(width: AppSpacing.xxs),
            Expanded(
              child: Text(
                errorMessage,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onErrorContainer,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SurveyDetailsRow extends StatelessWidget {
  final SurveyModel survey;

  const _SurveyDetailsRow({required this.survey});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        _DetailChip(
          icon: Icons.phone_outlined,
          label: survey.mobileNumber,
        ),
        const SizedBox(width: AppSpacing.sm),
        _DetailChip(
          icon: Icons.straighten_outlined,
          label: '${survey.landArea} ${survey.landUnit}',
        ),
        const Spacer(),
        Text(
          AppFormatters.timeAgo(survey.updatedAt),
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
          ),
        ),
      ],
    );
  }
}

class _DetailChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _DetailChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      label: label,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: 4),
          Text(label, style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}

BadgeVariant _syncBadgeVariant(String status) {
  switch (status) {
    case 'synced':
      return BadgeVariant.success;
    case 'failed':
      return BadgeVariant.error;
    case 'pending':
    case 'syncing':
      return BadgeVariant.warning;
    default:
      return BadgeVariant.neutral;
  }
}

String _statusLabel(String status) {
  switch (status) {
    case 'local':
      return 'Draft';
    case 'pending':
      return 'Pending';
    case 'syncing':
      return 'Syncing';
    case 'synced':
      return 'Synced';
    case 'failed':
      return 'Failed';
    default:
      return status;
  }
}
