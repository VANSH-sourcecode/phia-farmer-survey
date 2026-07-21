import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:phia_farmer_survey/config/routes.dart';
import 'package:phia_farmer_survey/config/theme/app_spacing.dart';
import 'package:phia_farmer_survey/core/widgets/app_fab.dart';
import 'package:phia_farmer_survey/core/widgets/app_text_field.dart';
import 'package:phia_farmer_survey/core/widgets/empty_state.dart';
import 'package:phia_farmer_survey/providers/auth_provider.dart';
import 'package:phia_farmer_survey/providers/survey_provider.dart';
import 'package:phia_farmer_survey/widgets/survey_card.dart';

/// Displays all surveys created by the current staff member.
class MySurveysScreen extends StatefulWidget {
  const MySurveysScreen({super.key});

  @override
  State<MySurveysScreen> createState() => _MySurveysScreenState();
}

class _MySurveysScreenState extends State<MySurveysScreen> {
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
    final userId = context.read<AuthProvider>().currentUserId;
    if (userId == null) return;
    context.read<SurveyProvider>().loadSurveys(
          userId,
          searchQuery: searchQuery,
        );
  }

  void _onSearchChanged(String query) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 300), () {
      if (!mounted) return;
      _loadSurveys(searchQuery: query);
    });
  }

  void _clearSearch() {
    _searchDebounce?.cancel();
    _searchCtrl.clear();
    FocusManager.instance.primaryFocus?.unfocus();
    _loadSurveys();
  }

  void _navigateNewSurvey() {
    Navigator.pushNamed(context, AppRoutes.newSurvey).then((_) {
      if (mounted) _loadSurveys();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Surveys'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(64),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md, 0, AppSpacing.md, AppSpacing.sm,
            ),
            child: AppTextField(
              type: AppTextFieldType.search,
              hint: 'Search by name, mobile, or village...',
              controller: _searchCtrl,
              onChanged: _onSearchChanged,
              onClear: _clearSearch,
            ),
          ),
        ),
      ),
      body: _buildBody(),
      floatingActionButton: AppFab(
        variant: AppFabVariant.normal,
        icon: const Icon(Icons.add),
        onPressed: _navigateNewSurvey,
        tooltip: 'Create new survey',
      ),
    );
  }

  Widget _buildBody() {
    final provider = context.watch<SurveyProvider>();

    if (provider.isLoading) {
      return Semantics(
        label: 'Loading surveys',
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
        onPrimary: () => _loadSurveys(),
      );
    }

    if (provider.surveys.isEmpty) {
      return EmptyState(
        icon: Icons.assignment_outlined,
        title: 'No Surveys Yet',
        description:
            'Start collecting data by creating your first survey.',
        primaryLabel: 'New Survey',
        onPrimary: _navigateNewSurvey,
      );
    }

    return RefreshIndicator(
      onRefresh: () async => _loadSurveys(),
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        itemCount: provider.surveys.length,
        itemBuilder: (context, index) {
          final survey = provider.surveys[index];
          return SurveyCard(
            key: ValueKey(survey.surveyId),
            survey: survey,
            onTap: () async {
              await Navigator.pushNamed(
                context,
                AppRoutes.surveyDetail,
                arguments: survey.surveyId,
              );
              if (mounted) _loadSurveys();
            },
          );
        },
      ),
    );
  }
}
