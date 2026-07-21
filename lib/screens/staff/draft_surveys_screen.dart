import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:phia_farmer_survey/config/routes.dart';
import 'package:phia_farmer_survey/config/theme/app_spacing.dart';
import 'package:phia_farmer_survey/core/widgets/empty_state.dart';
import 'package:phia_farmer_survey/providers/auth_provider.dart';
import 'package:phia_farmer_survey/providers/survey_provider.dart';
import 'package:phia_farmer_survey/widgets/survey_card.dart';

/// Displays surveys in draft status for the current staff member.
class DraftSurveysScreen extends StatefulWidget {
  const DraftSurveysScreen({super.key});

  @override
  State<DraftSurveysScreen> createState() => _DraftSurveysScreenState();
}

class _DraftSurveysScreenState extends State<DraftSurveysScreen> {
  @override
  void initState() {
    super.initState();
    _loadDrafts();
  }

  void _loadDrafts() {
    final userId = context.read<AuthProvider>().currentUserId;
    if (userId == null) return;
    context.read<SurveyProvider>().loadDraftSurveys(userId);
  }

  void _navigateNewSurvey() {
    Navigator.pushNamed(context, AppRoutes.newSurvey).then((_) {
      if (mounted) _loadDrafts();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Draft Surveys')),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    final provider = context.watch<SurveyProvider>();

    if (provider.isLoading) {
      return Semantics(
        label: 'Loading drafts',
        child: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (provider.error != null) {
      return EmptyState(
        icon: Icons.error_outline_rounded,
        title: 'Failed to Load',
        description: provider.error,
        primaryLabel: 'Retry',
        onPrimary: () => _loadDrafts(),
      );
    }

    if (provider.draftSurveys.isEmpty) {
      return EmptyState(
        icon: Icons.edit_note,
        title: 'No Drafts',
        description: 'Saved drafts will appear here.',
        primaryLabel: 'New Survey',
        onPrimary: _navigateNewSurvey,
      );
    }

    return RefreshIndicator(
      onRefresh: () async => _loadDrafts(),
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        itemCount: provider.draftSurveys.length,
        itemBuilder: (context, index) {
          final survey = provider.draftSurveys[index];
          return SurveyCard(
            key: ValueKey(survey.surveyId),
            survey: survey,
            onTap: () async {
              await Navigator.pushNamed(
                context,
                AppRoutes.editDraft,
                arguments: survey.surveyId,
              );
              if (mounted) _loadDrafts();
            },
          );
        },
      ),
    );
  }
}
