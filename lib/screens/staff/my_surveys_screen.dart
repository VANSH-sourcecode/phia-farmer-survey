import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:phia_farmer_survey/config/routes.dart';
import 'package:phia_farmer_survey/providers/auth_provider.dart';
import 'package:phia_farmer_survey/providers/survey_provider.dart';
import 'package:phia_farmer_survey/widgets/survey_card.dart';
import 'package:phia_farmer_survey/widgets/empty_state.dart';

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
        title: const Text('My Surveys'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: TextField(
              controller: _searchCtrl,
              decoration: InputDecoration(
                hintText: 'Search by name, mobile, or village...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                filled: true,
                fillColor: Theme.of(context).colorScheme.surface,
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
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
                  title: 'No Surveys Yet',
                  description:
                      'Start collecting data by creating your first survey.',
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
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.pushNamed(context, AppRoutes.newSurvey);
          if (mounted) _loadSurveys();
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
