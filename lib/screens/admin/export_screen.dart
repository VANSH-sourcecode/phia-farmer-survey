import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:phia_farmer_survey/config/theme/app_colors.dart';
import 'package:phia_farmer_survey/models/survey_model.dart';
import 'package:phia_farmer_survey/providers/survey_provider.dart';
import 'package:phia_farmer_survey/services/export_service.dart';
import 'package:phia_farmer_survey/services/database/database_service.dart';
import 'package:phia_farmer_survey/widgets/loading_overlay.dart';

class ExportScreen extends StatefulWidget {
  const ExportScreen({super.key});

  @override
  State<ExportScreen> createState() => _ExportScreenState();
}

class _ExportScreenState extends State<ExportScreen> {
  bool _isExporting = false;
  String _exportMessage = '';

  // Filter state
  DateTimeRange? _dateRange;
  String? _village;
  String? _staffUid;
  List<String> _villages = [];
  List<Map<String, String>> _staffList = [];

  @override
  void initState() {
    super.initState();
    _loadFilterOptions();
  }

  Future<void> _loadFilterOptions() async {
    _villages = await DatabaseService.instance.getDistinctVillages();
    _staffList = await DatabaseService.instance.getDistinctStaff();
    if (mounted) setState(() {});
  }

  Future<void> _exportData(ExportType type) async {
    setState(() {
      _isExporting = true;
      _exportMessage = type == ExportType.excel
          ? 'Preparing Excel file...'
          : 'Preparing CSV file...';
    });

    try {
      final provider = Provider.of<SurveyProvider>(context, listen: false);
      final surveys = await _filteredSurveys(provider);

      if (surveys.isEmpty) {
        if (!mounted) return;
        setState(() => _isExporting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('No surveys match the selected filters'),
            backgroundColor: Colors.orange.shade700,
          ),
        );
        return;
      }

      setState(() {
        _exportMessage = 'Generating ${type == ExportType.excel ? "Excel" : "CSV"} file...';
      });

      String filePath;
      String fileName;
      if (type == ExportType.excel) {
        fileName = _buildFilename('xlsx');
        filePath = await ExportService().exportToExcel(
          surveys,
          filename: fileName,
        );
      } else {
        fileName = _buildFilename('csv');
        filePath = await ExportService().exportToCsv(
          surveys,
          filename: fileName,
        );
      }

      setState(() => _exportMessage = 'Opening share dialog...');
      await ExportService().shareFile(filePath, fileName);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${type == ExportType.excel ? "Excel" : "CSV"} file exported successfully (${surveys.length} surveys)',
          ),
          backgroundColor: AppColors.primaryGreen,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Export failed: ${e.toString()}'),
          backgroundColor: Colors.red.shade600,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isExporting = false;
          _exportMessage = '';
        });
      }
    }
  }

  /// Builds the survey list honoring the active filters. Date filtering is
  /// applied in-memory on [createdAt] since the local schema stores it as an
  /// ISO string; village is pushed down to the query and staff by uid.
  Future<List<SurveyModel>> _filteredSurveys(SurveyProvider provider) async {
    final all = await DatabaseService.instance.getAllSurveys(
      village: _village,
    );

    final filtered = all.where((s) {
      if (_staffUid != null && s.createdBy != _staffUid) return false;
      if (_dateRange != null) {
        if (s.createdAt.isBefore(_dateRange!.start) ||
            s.createdAt.isAfter(_dateRange!.end.add(const Duration(days: 1)))) {
          return false;
        }
      }
      return true;
    }).toList();

    return filtered;
  }

  String _buildFilename(String ext) {
    final now = DateTime.now();
    final ts =
        '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}';
    final parts = <String>[];
    if (_village != null) parts.add(_village!);
    if (_staffUid != null) {
      final name = _staffList
          .firstWhere((s) => s['uid'] == _staffUid,
              orElse: () => {'name': 'staff'})['name'];
      parts.add(name ?? 'staff');
    }
    if (_dateRange != null) parts.add('$ts');
    final suffix = parts.isNotEmpty ? '_${parts.join('_')}' : '';
    return 'phia_surveys$suffix.$ext';
  }

  Future<void> _pickDateRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: _dateRange,
    );
    if (picked != null && mounted) setState(() => _dateRange = picked);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return LoadingOverlay(
      isLoading: _isExporting,
      message: _exportMessage,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Export Data'),
          centerTitle: true,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.primaryGreen.withOpacity(0.1),
                      AppColors.primaryGreen.withOpacity(0.05),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppColors.primaryGreen.withOpacity(0.2),
                  ),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.download_rounded,
                      size: 48,
                      color: AppColors.primaryGreen,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Export Survey Data',
                      style: theme.textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Filter by date, village, or staff, then download as '
                      'Excel or CSV for analysis.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // ── Filters ────────────────────────────────────────────────
              Text(
                'Filters',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),

              // Date range
              _FilterCard(
                icon: Icons.date_range_rounded,
                title: 'Date Range',
                value: _dateRange != null
                    ? '${_formatDate(_dateRange!.start)} → ${_formatDate(_dateRange!.end)}'
                    : 'Any date',
                onTap: _pickDateRange,
                onClear: _dateRange != null
                    ? () => setState(() => _dateRange = null)
                    : null,
              ),
              const SizedBox(height: 8),

              // Village
              _FilterCard(
                icon: Icons.location_city_rounded,
                title: 'Village',
                value: _village ?? 'All villages',
                onTap: () => _showPicker(
                  title: 'Select Village',
                  options: _villages,
                  selected: _village,
                  onSelected: (v) => setState(() => _village = v),
                ),
                onClear: _village != null
                    ? () => setState(() => _village = null)
                    : null,
              ),
              const SizedBox(height: 8),

              // Staff
              _FilterCard(
                icon: Icons.people_rounded,
                title: 'Staff Member',
                value: _staffUid != null
                    ? (_staffList.firstWhere(
                        (s) => s['uid'] == _staffUid,
                        orElse: () => {'name': 'Selected'})['name'] ?? 'Selected')
                    : 'All staff',
                onTap: () => _showPicker(
                  title: 'Select Staff',
                  options: _staffList.map((s) => s['name'] ?? '').toList(),
                  selected: _staffUid != null
                      ? (_staffList.firstWhere(
                          (s) => s['uid'] == _staffUid,
                          orElse: () => {'name': ''})['name'])
                      : null,
                  onSelected: (name) {
                    final match = _staffList.firstWhere(
                      (s) => s['name'] == name,
                      orElse: () => {'uid': ''},
                    );
                    setState(() => _staffUid = match['uid']);
                  },
                ),
                onClear: _staffUid != null
                    ? () => setState(() => _staffUid = null)
                    : null,
              ),
              const SizedBox(height: 24),

              // ── Export options ─────────────────────────────────────────
              Text(
                'Choose Export Format',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              _ExportOptionCard(
                icon: Icons.table_chart_rounded,
                title: 'Export to Excel (.xlsx)',
                description:
                    'Best for detailed analysis, pivot tables, and charts.',
                iconColor: Colors.green.shade700,
                gradientColors: [
                  Colors.green.shade50,
                  Colors.green.shade100.withOpacity(0.5),
                ],
                onTap: _isExporting ? null : () => _exportData(ExportType.excel),
              ),
              const SizedBox(height: 12),
              _ExportOptionCard(
                icon: Icons.description_rounded,
                title: 'Export to CSV (.csv)',
                description:
                    'Lightweight and compatible with all spreadsheet tools.',
                iconColor: Colors.blue.shade700,
                gradientColors: [
                  Colors.blue.shade50,
                  Colors.blue.shade100.withOpacity(0.5),
                ],
                onTap: _isExporting ? null : () => _exportData(ExportType.csv),
              ),
              const SizedBox(height: 24),

              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.amber.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.amber.shade200),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.info_outline_rounded,
                        size: 20, color: Colors.amber.shade800),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Exports include all survey fields. Large datasets '
                        'may take a moment to process.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.amber.shade900,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  Future<void> _showPicker({
    required String title,
    required List<String> options,
    required String? selected,
    required void Function(String) onSelected,
  }) async {
    final choice = await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(title,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w600)),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView(
                shrinkWrap: true,
                children: [
                  ListTile(
                    title: const Text('All'),
                    leading: const Icon(Icons.clear_all_rounded),
                    onTap: () => Navigator.pop(ctx, '__all__'),
                  ),
                  ...options.where((o) => o.isNotEmpty).map(
                        (o) => ListTile(
                          title: Text(o),
                          selected: o == selected,
                          onTap: () => Navigator.pop(ctx, o),
                        ),
                      ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
    if (choice != null && choice != '__all__') onSelected(choice);
  }
}

enum ExportType { excel, csv }

class _FilterCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final VoidCallback onTap;
  final VoidCallback? onClear;

  const _FilterCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.onTap,
    this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: ListTile(
        leading: Icon(icon, color: AppColors.primaryGreen),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(
          value,
          style: theme.textTheme.bodySmall
              ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
        trailing: onClear != null
            ? IconButton(
                icon: const Icon(Icons.clear_rounded),
                onPressed: onClear,
                tooltip: 'Clear',
              )
            : const Icon(Icons.chevron_right_rounded),
        onTap: onTap,
      ),
    );
  }
}

class _ExportOptionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final Color iconColor;
  final List<Color> gradientColors;
  final VoidCallback? onTap;

  const _ExportOptionCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.iconColor,
    required this.gradientColors,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: iconColor.withOpacity(0.3)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: gradientColors,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: iconColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: iconColor, size: 32),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: iconColor.withOpacity(0.6),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
