import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:phia_farmer_survey/config/routes.dart';
import 'package:phia_farmer_survey/providers/auth_provider.dart';
import 'package:phia_farmer_survey/providers/survey_provider.dart';
import 'package:phia_farmer_survey/widgets/survey_card.dart';
import 'package:phia_farmer_survey/widgets/empty_state.dart';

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

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SurveyProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Draft Surveys')),
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : provider.draftSurveys.isEmpty
              ? const EmptyState(
                  icon: Icons.edit_note,
                  title: 'No Drafts',
                  description: 'Saved drafts will appear here.',
                )
              : RefreshIndicator(
                  onRefresh: () async => _loadDrafts(),
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: provider.draftSurveys.length,
                    itemBuilder: (context, index) {
                      final survey = provider.draftSurveys[index];
                      return SurveyCard(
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
                ),
    );
  }
}
