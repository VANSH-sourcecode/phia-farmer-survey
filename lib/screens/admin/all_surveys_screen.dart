import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:phia_farmer_survey/config/routes.dart';
import 'package:phia_farmer_survey/config/theme/app_spacing.dart';
import 'package:phia_farmer_survey/core/widgets/app_text_field.dart';
import 'package:phia_farmer_survey/core/widgets/empty_state.dart';
import 'package:phia_farmer_survey/providers/survey_provider.dart';
import 'package:phia_farmer_survey/widgets/survey_card.dart';

/// Admin view of all surveys across all staff members.
class AllSurveysScreen extends StatefulWidget {
  const AllSurveysScreen({super.key});

  @override
  State<AllSurveysScreen> createState() => _AllSurveysScreenState();
}

class _AllSurveysScreenState extends State<AllSurveysScreen> {
  final _searchCtrl = TextEditingController();
  Timer? _searchDebounce;

  @override
  void initState() {
    super.initState();
    _loadSurveys();
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchCtrl.dispose();
    super.dispose();
  }

  void _loadSurveys({String? searchQuery}) {
    context
        .read<SurveyProvider>()
        .loadAllSurveys(searchQuery: searchQuery, status: 'submitted');
  }

  void _onSearchChanged(String query) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 300), () {
      _loadSurveys(searchQuery: query);
    });
  }

  void _clearSearch() {
    _searchDebounce?.cancel();
    _searchCtrl.clear();
    _loadSurveys();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SurveyProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('All Surveys'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(64),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md, 0, AppSpacing.md, AppSpacing.sm,
            ),
            child: AppTextField(
              type: AppTextFieldType.search,
              hint: 'Search surveys...',
              controller: _searchCtrl,
              onChanged: _onSearchChanged,
              onClear: _clearSearch,
            ),
          ),
        ),
      ),
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : provider.surveys.isEmpty
              ? const EmptyState(
                  icon: Icons.assignment_outlined,
                  title: 'No Surveys',
                  description: 'No surveys have been submitted yet.',
                )
              : RefreshIndicator(
                  onRefresh: () async => _loadSurveys(),
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                    itemCount: provider.surveys.length,
                    itemBuilder: (context, index) {
                      final survey = provider.surveys[index];
                      return SurveyCard(
                        survey: survey,
                        onTap: () => Navigator.pushNamed(
                          context,
                          AppRoutes.adminSurveyDetail,
                          arguments: survey.surveyId,
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}
