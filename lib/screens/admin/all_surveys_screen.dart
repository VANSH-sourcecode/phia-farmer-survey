import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:phia_farmer_survey/config/routes.dart';
import 'package:phia_farmer_survey/providers/survey_provider.dart';
import 'package:phia_farmer_survey/widgets/survey_card.dart';
import 'package:phia_farmer_survey/widgets/empty_state.dart';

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
    // Admins see only submitted/synced surveys. Local drafts are private to
    // the creating staff member and must not surface in All Surveys.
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
          preferredSize: const Size.fromHeight(56),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: TextField(
              controller: _searchCtrl,
              decoration: InputDecoration(
                hintText: 'Search surveys...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8)),
                filled: true,
                fillColor: Theme.of(context).colorScheme.surface,
                contentPadding: EdgeInsets.zero,
                suffixIcon: _searchCtrl.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: _clearSearch,
                      )
                    : null,
              ),
              onChanged: _onSearchChanged,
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
                    padding: const EdgeInsets.symmetric(vertical: 8),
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
