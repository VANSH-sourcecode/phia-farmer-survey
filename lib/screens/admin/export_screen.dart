import 'package:flutter/material.dart';
import 'package:phia_farmer_survey/config/theme/app_radius.dart';
import 'package:phia_farmer_survey/config/theme/app_spacing.dart';
import 'package:phia_farmer_survey/config/theme/app_typography.dart';
import 'package:phia_farmer_survey/core/widgets/app_card.dart';
import 'package:phia_farmer_survey/core/widgets/app_snackbar.dart';
import 'package:phia_farmer_survey/models/survey_model.dart';
import 'package:phia_farmer_survey/services/database/database_service.dart';
import 'package:phia_farmer_survey/services/export_service.dart';
import 'package:phia_farmer_survey/widgets/loading_overlay.dart';

enum ExportType { excel, csv }

/// Admin screen for exporting survey data as Excel or CSV with filters.
class ExportScreen extends StatefulWidget {
  const ExportScreen({super.key});
  @override
  State<ExportScreen> createState() => _ExportScreenState();
}

class _ExportScreenState extends State<ExportScreen> {
  bool _isExporting = false;
  bool _isLoadingFilters = true;
  String _exportMessage = '';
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

  String _getStaffName(String? uid) {
    if (uid == null) return 'All staff';
    return _staffList.firstWhere(
      (s) => s['uid'] == uid,
      orElse: () => {'name': 'Selected'},
    )['name'] ?? 'Selected';
  }

  Future<void> _loadFilterOptions() async {
    setState(() => _isLoadingFilters = true);
    try {
      _villages = await DatabaseService.instance.getDistinctVillages();
      _staffList = await DatabaseService.instance.getDistinctStaff();
    } catch (e) {
      if (!mounted) return;
      AppSnackbar.error(context, 'Failed to load filters: ${e.toString()}');
    } finally {
      if (mounted) setState(() => _isLoadingFilters = false);
    }
  }

  Future<void> _exportData(ExportType type) async {
    setState(() {
      _isExporting = true;
      _exportMessage = type == ExportType.excel
          ? 'Preparing Excel file...'
          : 'Preparing CSV file...';
    });
    try {
      final surveys = await _filteredSurveys();
      if (surveys.isEmpty) {
        if (!mounted) return;
        setState(() => _isExporting = false);
        AppSnackbar.warning(
            context, 'No surveys match the selected filters');
        return;
      }
      setState(() => _exportMessage =
          'Generating ${type == ExportType.excel ? 'Excel' : 'CSV'} file...');
      final String filePath;
      final String fileName;
      if (type == ExportType.excel) {
        fileName = _buildFilename('xlsx');
        filePath =
            await ExportService().exportToExcel(surveys, filename: fileName);
      } else {
        fileName = _buildFilename('csv');
        filePath =
            await ExportService().exportToCsv(surveys, filename: fileName);
      }
      setState(() => _exportMessage = 'Opening share dialog...');
      await ExportService().shareFile(filePath, fileName);
      if (!mounted) return;
      AppSnackbar.success(
        context,
        '${type == ExportType.excel ? 'Excel' : 'CSV'} file exported '
        'successfully (${surveys.length} surveys)',
      );
    } catch (e) {
      if (!mounted) return;
      AppSnackbar.error(context, 'Export failed: ${e.toString()}');
    } finally {
      if (mounted) {
        setState(() {
          _isExporting = false;
          _exportMessage = '';
        });
      }
    }
  }

  Future<List<SurveyModel>> _filteredSurveys() async {
    final all = await DatabaseService.instance
        .getAllSurveys(village: _village);
    return all.where((s) {
      if (_staffUid != null && s.createdBy != _staffUid) return false;
      if (_dateRange != null) {
        if (s.createdAt.isBefore(_dateRange!.start) ||
            s.createdAt
                .isAfter(_dateRange!.end.add(const Duration(days: 1)))) {
          return false;
        }
      }
      return true;
    }).toList();
  }

  String _buildFilename(String ext) {
    final now = DateTime.now();
    final ts =
        '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}';
    final parts = <String>[];
    if (_village != null) parts.add(_village!);
    if (_staffUid != null) {
      final name = _getStaffName(_staffUid);
      parts.add(name);
    }
    if (_dateRange != null) parts.add(ts);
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

  String _fmt(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}'
      '/${d.month.toString().padLeft(2, '0')}'
      '/${d.year}';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return LoadingOverlay(
      isLoading: _isExporting,
      message: _exportMessage,
      child: Scaffold(
        appBar: AppBar(title: const Text('Export Data')),
        body: _isLoadingFilters
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const _HeaderCard(),
                    const SizedBox(height: AppSpacing.lg),
                    const _SectionTitle(text: 'Filters'),
                    const SizedBox(height: AppSpacing.sm),
                    _FilterTile(
                      icon: Icons.date_range_rounded,
                      title: 'Date Range',
                      value: _dateRange != null
                          ? '${_fmt(_dateRange!.start)} → ${_fmt(_dateRange!.end)}'
                          : 'Any date',
                      onTap: _pickDateRange,
                      onClear: _dateRange != null
                          ? () => setState(() => _dateRange = null)
                          : null,
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    _FilterTile(
                      icon: Icons.location_city_rounded,
                      title: 'Village',
                      value: _village ?? 'All villages',
                      onTap: () => _PickerSheet.show(
                        context: context,
                        title: 'Select Village',
                        items: _villages
                            .map((v) =>
                                _PickerItem(label: v, value: v))
                            .toList(),
                        selectedValue: _village,
                        onSelected: (v) =>
                            setState(() => _village = v),
                      ),
                      onClear: _village != null
                          ? () => setState(() => _village = null)
                          : null,
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    _FilterTile(
                      icon: Icons.people_rounded,
                      title: 'Staff Member',
                      value: _getStaffName(_staffUid),
                      onTap: () => _PickerSheet.show(
                        context: context,
                        title: 'Select Staff',
                        items: _staffList
                            .map((s) => _PickerItem(
                                label: s['name'] ?? '',
                                value: s['uid'] ?? ''))
                            .toList(),
                        selectedValue: _staffUid,
                        onSelected: (uid) =>
                            setState(() => _staffUid = uid),
                      ),
                      onClear: _staffUid != null
                          ? () => setState(() => _staffUid = null)
                          : null,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    const _SectionTitle(text: 'Choose Export Format'),
                    const SizedBox(height: AppSpacing.sm),
                    _ExportCard(
                      icon: Icons.table_chart_rounded,
                      title: 'Export to Excel (.xlsx)',
                      desc:
                          'Best for detailed analysis, pivot tables, and charts.',
                      color: theme.colorScheme.primary,
                      onTap: _isExporting
                          ? null
                          : () => _exportData(ExportType.excel),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    _ExportCard(
                      icon: Icons.description_rounded,
                      title: 'Export to CSV (.csv)',
                      desc:
                          'Lightweight and compatible with all spreadsheet tools.',
                      color: theme.colorScheme.tertiary,
                      onTap: _isExporting
                          ? null
                          : () => _exportData(ExportType.csv),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                  ],
                ),
              ),
      ),
    );
  }
}

/// Header card with icon and description.
class _HeaderCard extends StatelessWidget {
  const _HeaderCard();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      label: 'Export Survey Data',
      child: AppCard(
        variant: AppCardVariant.filled,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            children: [
              Icon(
                Icons.download_rounded,
                size: 48,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Export Survey Data',
                style: theme.textTheme.titleLarge
                    ?.copyWith(fontWeight: AppTypography.bold),
              ),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                'Filter by date, village, or staff, then download as '
                'Excel or CSV for analysis.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Small section heading used in the export form.
class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle({required this.text});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      label: text,
      child: Text(
        text,
        style: theme.textTheme.titleSmall?.copyWith(
          fontWeight: AppTypography.semiBold,
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

/// Filter tile with icon, label, value, and optional clear button.
class _FilterTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final VoidCallback onTap;
  final VoidCallback? onClear;

  const _FilterTile({
    required this.icon,
    required this.title,
    required this.value,
    required this.onTap,
    this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      label: title,
      hint: 'Current value: $value',
      child: AppCard(
        child: ListTile(
          leading: Icon(icon, color: theme.colorScheme.primary),
          title: Text(
            title,
            style: Theme.of(context)
                .textTheme
                .titleSmall
                ?.copyWith(fontWeight: AppTypography.semiBold),
          ),
          subtitle: Text(
            value,
            style: theme.textTheme.bodySmall
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          trailing: onClear != null
              ? IconButton(
                  icon: const Icon(Icons.clear_rounded),
                  onPressed: onClear,
                )
              : const Icon(Icons.chevron_right_rounded),
          onTap: onTap,
        ),
      ),
    );
  }
}

/// Export format option card with icon, title, and description.
class _ExportCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String desc;
  final Color color;
  final VoidCallback? onTap;

  const _ExportCard({
    required this.icon,
    required this.title,
    required this.desc,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final enabled = onTap != null;
    return Semantics(
      label: title,
      hint: desc,
      button: true,
      enabled: enabled,
      child: AppCard(
        onTap: onTap,
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: AppRadius.smRadius,
              ),
              child: Icon(icon, color: color, size: 32),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: AppTypography.semiBold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    desc,
                    style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: enabled
                  ? color.withValues(alpha: 0.6)
                  : theme.colorScheme.onSurfaceVariant
                      .withValues(alpha: 0.3),
            ),
          ],
        ),
      ),
    );
  }
}

/// Item model for picker options with a display label and distinct value.
class _PickerItem {
  final String label;
  final String value;
  const _PickerItem({required this.label, required this.value});
}

/// Reusable bottom sheet picker for selecting from a list of items.
class _PickerSheet {
  _PickerSheet._();

  /// Shows a modal bottom sheet with [items] and returns the selected value.
  static Future<void> show({
    required BuildContext context,
    required String title,
    required List<_PickerItem> items,
    String? selectedValue,
    required ValueChanged<String> onSelected,
  }) async {
    final choice = await showModalBottomSheet<String>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(AppRadius.xl),
          topRight: Radius.circular(AppRadius.xl),
        ),
      ),
      builder: (ctx) {
        final sheetTheme = Theme.of(ctx);
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Text(
                  title,
                  style: sheetTheme.textTheme.titleMedium
                      ?.copyWith(fontWeight: AppTypography.semiBold),
                ),
              ),
              const Divider(height: 1),
              SizedBox(
                height: 300,
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    ListTile(
                      leading: const Icon(Icons.clear_all_rounded),
                      title: const Text('All'),
                      onTap: () => Navigator.pop(ctx, '__all__'),
                    ),
                    ...items.where((i) => i.label.isNotEmpty).map(
                          (i) => ListTile(
                            title: Text(i.label),
                            selected: i.value == selectedValue,
                            onTap: () => Navigator.pop(ctx, i.value),
                          ),
                        ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
    if (choice != null && choice != '__all__') onSelected(choice);
  }
}
