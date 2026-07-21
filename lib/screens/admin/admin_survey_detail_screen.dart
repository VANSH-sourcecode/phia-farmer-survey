import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:phia_farmer_survey/config/theme/app_spacing.dart';
import 'package:phia_farmer_survey/config/theme/app_typography.dart';
import 'package:phia_farmer_survey/core/widgets/app_card.dart';
import 'package:phia_farmer_survey/core/widgets/app_snackbar.dart';
import 'package:phia_farmer_survey/core/widgets/confirmation_dialog.dart';
import 'package:phia_farmer_survey/core/widgets/status_badge.dart';
import 'package:phia_farmer_survey/models/survey_model.dart';
import 'package:phia_farmer_survey/providers/survey_provider.dart';
import 'package:phia_farmer_survey/utils/formatters.dart';

/// Admin survey detail view with edit and delete capabilities.
class AdminSurveyDetailScreen extends StatefulWidget {
  final String surveyId;
  const AdminSurveyDetailScreen({super.key, required this.surveyId});

  @override
  State<AdminSurveyDetailScreen> createState() =>
      _AdminSurveyDetailScreenState();
}

class _AdminSurveyDetailScreenState extends State<AdminSurveyDetailScreen> {
  SurveyModel? _survey;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSurvey();
  }

  Future<void> _loadSurvey() async {
    final survey =
        await context.read<SurveyProvider>().getSurveyById(widget.surveyId);
    if (mounted) {
      setState(() {
        _survey = survey;
        _isLoading = false;
      });
    }
  }

  Future<void> _deleteSurvey() async {
    final confirmed = await AppDialog.show(
      context: context,
      title: 'Delete Survey',
      description:
          'This survey will be moved to the recycle bin. It can be restored within 90 days.',
      confirmLabel: 'Delete',
      variant: DialogVariant.danger,
      icon: Icons.delete_outline_rounded,
    );
    if (!confirmed || !mounted) return;

    final success =
        await context.read<SurveyProvider>().softDeleteSurvey(widget.surveyId);
    if (success && mounted) {
      AppSnackbar.success(context, 'Survey moved to recycle bin');
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Survey Details')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    if (_survey == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Survey Details')),
        body: const Center(child: Text('Survey not found')),
      );
    }

    final s = _survey!;
    final syncVariant = _badgeVariant(s.syncStatus);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Survey Details'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.xs),
            child: StatusBadge(
              variant: s.isDraft ? BadgeVariant.neutral : BadgeVariant.success,
              label: s.status.toUpperCase(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.sm),
            child: StatusBadge(
              variant: syncVariant,
              label: _statusLabel(s.syncStatus),
            ),
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'delete') _deleteSurvey();
            },
            itemBuilder: (_) => [
              const PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete, color: Colors.red),
                    SizedBox(width: 8),
                    Text('Delete'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md, AppSpacing.md, AppSpacing.md, AppSpacing.xxxl,
        ),
        children: [

          // Photo
          if (s.photoLocalPath != null || s.photoUrl != null) ...[
            AppCard(
              variant: AppCardVariant.outlined,
              clipBehavior: Clip.antiAlias,
              padding: EdgeInsets.zero,
              child: _buildPhoto(theme, s),
            ),
            const SizedBox(height: AppSpacing.lg),
          ],

          // Farmer Information
          _SectionCard(
            title: 'Farmer Information',
            children: [
              _Row(label: 'Survey ID',
                  value: s.surveyId.substring(0, 8).toUpperCase()),
              _Row(label: 'Farmer Name', value: s.farmerName),
              if (s.fatherName != null && s.fatherName!.isNotEmpty)
                _Row(label: "Father's Name", value: s.fatherName!),
              _Row(label: 'Gender', value: s.gender),
              _Row(label: 'Mobile', value: s.mobileNumber),
              if (s.maskedAadhaar != null)
                _Row(label: 'Aadhaar', value: s.maskedAadhaar!),
            ],
          ),
          const SizedBox(height: AppSpacing.md),

          // Location
          _SectionCard(
            title: 'Location',
            children: [
              _Row(label: 'Village', value: s.village),
              _Row(label: 'Panchayat', value: s.panchayat),
              _Row(label: 'Block', value: s.block),
              _Row(label: 'District', value: s.district),
              _Row(label: 'State', value: s.state),
              if (s.latitude != null && s.longitude != null)
                _Row(label: 'GPS',
                    value:
                        '${s.latitude!.toStringAsFixed(6)}, ${s.longitude!.toStringAsFixed(6)}'),
            ],
          ),
          const SizedBox(height: AppSpacing.md),

          // Land
          _SectionCard(
            title: 'Land Information',
            children: [
              _Row(label: 'Area', value: '${s.landArea} ${s.landUnit}'),
              _Row(label: 'Primary Crop', value: s.primaryCrop),
            ],
          ),
          const SizedBox(height: AppSpacing.md),

          // Remarks
          if (s.remarks != null && s.remarks!.isNotEmpty) ...[
            _SectionCard(
              title: 'Remarks',
              children: [
                Text(s.remarks!, style: theme.textTheme.bodyMedium),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
          ],

          // Metadata
          _SectionCard(
            title: 'Metadata',
            children: [
              _Row(label: 'Created By', value: s.createdByName),
              _Row(label: 'Email', value: s.createdByEmail),
              _Row(label: 'Role', value: s.createdByRole),
              _Row(label: 'Created',
                  value: AppFormatters.formatDateTime(s.createdAt)),
              _Row(label: 'Updated',
                  value: AppFormatters.formatDateTime(s.updatedAt)),
              if (s.submittedAt != null)
                _Row(label: 'Submitted',
                    value: AppFormatters.formatDateTime(s.submittedAt!)),
              if (s.lastSyncedAt != null)
                _Row(label: 'Synced',
                    value: AppFormatters.formatDateTime(s.lastSyncedAt!)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPhoto(ThemeData theme, SurveyModel s) {
    if (s.photoLocalPath != null && File(s.photoLocalPath!).existsSync()) {
      return Image.file(
        File(s.photoLocalPath!), height: 200,
        width: double.infinity, fit: BoxFit.cover,
      );
    }
    if (s.photoUrl != null) {
      return Image.network(
        s.photoUrl!, height: 200, width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Container(
          height: 200,
          color: theme.colorScheme.surfaceContainerHighest,
          child: const Center(
            child: Icon(Icons.image_not_supported_rounded, size: 48),
          ),
        ),
      );
    }
    return const SizedBox.shrink();
  }

  BadgeVariant _badgeVariant(String status) {
    switch (status) {
      case 'synced': return BadgeVariant.success;
      case 'failed': return BadgeVariant.error;
      case 'pending': case 'syncing': return BadgeVariant.warning;
      default: return BadgeVariant.neutral;
    }
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'local': return 'Draft';
      case 'pending': return 'Pending';
      case 'syncing': return 'Syncing';
      case 'synced': return 'Synced';
      case 'failed': return 'Failed';
      default: return status;
    }
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const _SectionCard({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      variant: AppCardVariant.filled,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: AppTypography.semiBold,
                  )),
          const SizedBox(height: AppSpacing.sm),
          ...children,
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final String label;
  final String value;
  const _Row({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(label,
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          ),
          Expanded(
            child: Text(value,
                style: theme.textTheme.bodyMedium
                    ?.copyWith(fontWeight: AppTypography.medium)),
          ),
        ],
      ),
    );
  }
}
