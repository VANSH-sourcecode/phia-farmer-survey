import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:phia_farmer_survey/models/survey_model.dart';
import 'package:phia_farmer_survey/providers/survey_provider.dart';
import 'package:phia_farmer_survey/config/theme/app_colors.dart';
import 'package:phia_farmer_survey/utils/formatters.dart';
import 'package:phia_farmer_survey/widgets/sync_status_badge.dart';

/// Read-only survey detail view for staff members.
class SurveyDetailScreen extends StatefulWidget {
  final String surveyId;
  const SurveyDetailScreen({super.key, required this.surveyId});

  @override
  State<SurveyDetailScreen> createState() => _SurveyDetailScreenState();
}

class _SurveyDetailScreenState extends State<SurveyDetailScreen> {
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
          SyncStatusBadge(syncStatusString: survey.syncStatus),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Farmer photo
          if (survey.photoLocalPath != null || survey.photoUrl != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: survey.photoLocalPath != null &&
                      File(survey.photoLocalPath!).existsSync()
                  ? Image.file(
                      File(survey.photoLocalPath!),
                      height: 220,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    )
                  : survey.photoUrl != null
                      ? Image.network(
                          survey.photoUrl!,
                          height: 220,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            height: 220,
                            color: Colors.grey.shade200,
                            child: const Center(
                              child: Icon(Icons.image_not_supported, size: 48),
                            ),
                          ),
                        )
                      : const SizedBox.shrink(),
            ),
          const SizedBox(height: 20),

          // Farmer Info
          _SectionTitle('Farmer Information'),
          _DetailRow('Survey ID', survey.surveyId.substring(0, 8).toUpperCase()),
          _DetailRow('Farmer Name', survey.farmerName),
          if (survey.fatherName != null && survey.fatherName!.isNotEmpty)
            _DetailRow("Father's Name", survey.fatherName!),
          _DetailRow('Gender', survey.gender),
          _DetailRow('Mobile', survey.mobileNumber),
          if (survey.maskedAadhaar != null)
            _DetailRow('Aadhaar', survey.maskedAadhaar!),
          const Divider(height: 32),

          // Location
          _SectionTitle('Location'),
          _DetailRow('Village', survey.village),
          _DetailRow('Panchayat', survey.panchayat),
          _DetailRow('Block', survey.block),
          _DetailRow('District', survey.district),
          _DetailRow('State', survey.state),
          if (survey.latitude != null && survey.longitude != null)
            _DetailRow(
              'GPS',
              '${survey.latitude!.toStringAsFixed(6)}, ${survey.longitude!.toStringAsFixed(6)}',
            ),
          const Divider(height: 32),

          // Land
          _SectionTitle('Land Information'),
          _DetailRow('Land Area', '${survey.landArea} ${survey.landUnit}'),
          _DetailRow('Primary Crop', survey.primaryCrop),
          if (survey.remarks != null && survey.remarks!.isNotEmpty) ...[
            const Divider(height: 32),
            _SectionTitle('Remarks'),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(survey.remarks!, style: theme.textTheme.bodyMedium),
            ),
          ],
          const Divider(height: 32),

          // Meta
          _SectionTitle('Metadata'),
          _DetailRow('Created By', survey.createdByName),
          _DetailRow('Created At', AppFormatters.formatDateTime(survey.createdAt)),
          _DetailRow('Updated At', AppFormatters.formatDateTime(survey.updatedAt)),
          if (survey.submittedAt != null)
            _DetailRow('Submitted At',
                AppFormatters.formatDateTime(survey.submittedAt!)),
          if (survey.lastSyncedAt != null)
            _DetailRow('Last Synced',
                AppFormatters.formatDateTime(survey.lastSyncedAt!)),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.primaryGreen,
            ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  const _DetailRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
