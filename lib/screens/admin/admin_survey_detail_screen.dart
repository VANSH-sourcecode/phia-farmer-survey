import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:phia_farmer_survey/models/survey_model.dart';
import 'package:phia_farmer_survey/providers/survey_provider.dart';
import 'package:phia_farmer_survey/config/theme/app_colors.dart';
import 'package:phia_farmer_survey/utils/formatters.dart';
import 'package:phia_farmer_survey/widgets/sync_status_badge.dart';
import 'package:phia_farmer_survey/widgets/confirmation_dialog.dart';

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
    final confirmed = await ConfirmationDialog.show(
      context,
      title: 'Delete Survey',
      message:
          'This survey will be moved to the recycle bin. It can be restored within 90 days.',
      confirmLabel: 'Delete',
      icon: Icons.delete_outline,
      confirmColor: Colors.red,
    );

    if (!confirmed || !mounted) return;

    final success =
        await context.read<SurveyProvider>().softDeleteSurvey(widget.surveyId);
    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Survey moved to recycle bin'),
          backgroundColor: Colors.green.shade700,
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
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

    final survey = _survey!;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Survey Details'),
        actions: [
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
        padding: const EdgeInsets.all(16),
        children: [
          // Status bar
          Row(
            children: [
              SyncStatusBadge(syncStatusString: survey.syncStatus),
              const SizedBox(width: 8),
              Chip(
                label: Text(
                  survey.status.toUpperCase(),
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                ),
                backgroundColor: survey.isDraft
                    ? Colors.grey.withOpacity(0.1)
                    : AppColors.primaryGreen.withOpacity(0.1),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Photo
          if (survey.photoLocalPath != null || survey.photoUrl != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: survey.photoLocalPath != null &&
                      File(survey.photoLocalPath!).existsSync()
                  ? Image.file(
                      File(survey.photoLocalPath!),
                      height: 200,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    )
                  : survey.photoUrl != null
                      ? Image.network(
                          survey.photoUrl!,
                          height: 200,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            height: 200,
                            color: Colors.grey.shade200,
                            child: const Center(
                              child:
                                  Icon(Icons.image_not_supported, size: 48),
                            ),
                          ),
                        )
                      : const SizedBox.shrink(),
            ),
          const SizedBox(height: 20),

          _Section('Farmer Information'),
          _Row('Survey ID', survey.surveyId.substring(0, 8).toUpperCase()),
          _Row('Farmer Name', survey.farmerName),
          if (survey.fatherName != null && survey.fatherName!.isNotEmpty)
            _Row("Father's Name", survey.fatherName!),
          _Row('Gender', survey.gender),
          _Row('Mobile', survey.mobileNumber),
          if (survey.maskedAadhaar != null)
            _Row('Aadhaar', survey.maskedAadhaar!),

          const Divider(height: 32),
          _Section('Location'),
          _Row('Village', survey.village),
          _Row('Panchayat', survey.panchayat),
          _Row('Block', survey.block),
          _Row('District', survey.district),
          _Row('State', survey.state),
          if (survey.latitude != null && survey.longitude != null)
            _Row('GPS',
                '${survey.latitude!.toStringAsFixed(6)}, ${survey.longitude!.toStringAsFixed(6)}'),

          const Divider(height: 32),
          _Section('Land'),
          _Row('Area', '${survey.landArea} ${survey.landUnit}'),
          _Row('Primary Crop', survey.primaryCrop),

          if (survey.remarks != null && survey.remarks!.isNotEmpty) ...[
            const Divider(height: 32),
            _Section('Remarks'),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(survey.remarks!, style: theme.textTheme.bodyMedium),
            ),
          ],

          const Divider(height: 32),
          _Section('Metadata'),
          _Row('Created By', survey.createdByName),
          _Row('Email', survey.createdByEmail),
          _Row('Role', survey.createdByRole),
          _Row('Created', AppFormatters.formatDateTime(survey.createdAt)),
          _Row('Updated', AppFormatters.formatDateTime(survey.updatedAt)),
          if (survey.submittedAt != null)
            _Row('Submitted', AppFormatters.formatDateTime(survey.submittedAt!)),
          if (survey.lastSyncedAt != null)
            _Row('Synced', AppFormatters.formatDateTime(survey.lastSyncedAt!)),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  const _Section(this.title);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600, color: AppColors.primaryGreen)),
      );
}

class _Row extends StatelessWidget {
  final String label;
  final String value;
  const _Row(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
              width: 120,
              child: Text(label,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context)
                          .colorScheme
                          .onSurfaceVariant))),
          Expanded(
              child: Text(value,
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(fontWeight: FontWeight.w500))),
        ],
      ),
    );
  }
}
