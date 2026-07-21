import 'package:flutter/material.dart';
import 'package:phia_farmer_survey/config/theme/app_colors.dart';
import 'package:phia_farmer_survey/config/theme/app_spacing.dart';
import 'package:phia_farmer_survey/core/widgets/empty_state.dart';
import 'package:phia_farmer_survey/models/audit_log_model.dart';
import 'package:phia_farmer_survey/services/audit_service.dart';
import 'package:phia_farmer_survey/utils/formatters.dart';

class AuditLogScreen extends StatefulWidget {
  const AuditLogScreen({super.key});
  @override
  State<AuditLogScreen> createState() => _AuditLogScreenState();
}

class _AuditLogScreenState extends State<AuditLogScreen> {
  List<AuditLogModel> _logs = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() { super.initState(); _loadLogs(); }

  Future<void> _loadLogs() async {
    setState(() { _isLoading = true; _errorMessage = null; });
    try {
      final logs = await AuditService.instance.getAuditLogs();
      if (!mounted) return;
      setState(() { _logs = logs; _isLoading = false; });
    } catch (e) {
      if (!mounted) return;
      setState(() { _errorMessage = 'Failed to load audit logs: ${e.toString()}'; _isLoading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Audit Log'), actions: [
        IconButton(icon: const Icon(Icons.refresh_rounded), tooltip: 'Refresh', onPressed: _isLoading ? null : _loadLogs),
      ]),
      body: _buildBody(theme),
    );
  }

  Widget _buildBody(ThemeData theme) {
    if (_isLoading) return const Center(child: CircularProgressIndicator());
    if (_errorMessage != null) {
      return Center(child: Padding(padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.error_outline_rounded, size: 56, color: Colors.red.shade400),
            const SizedBox(height: 16),
            Text(_errorMessage!, textAlign: TextAlign.center, style: TextStyle(color: Colors.red.shade700)),
            const SizedBox(height: 16),
            FilledButton.icon(onPressed: _loadLogs, icon: const Icon(Icons.refresh_rounded), label: const Text('Retry')),
          ])));
    }
    if (_logs.isEmpty) {
      return const EmptyState(icon: Icons.history_rounded, title: 'No Audit Logs',
          description: 'Audit trail events will appear here as actions are performed.');
    }
    return RefreshIndicator(
      onRefresh: _loadLogs,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md, AppSpacing.xxxl),
        itemCount: _logs.length,
        itemBuilder: (_, i) => _LogTile(log: _logs[i], isLast: i == _logs.length - 1),
      ),
    );
  }
}

class _LogTile extends StatelessWidget {
  final AuditLogModel log; final bool isLast;
  const _LogTile({required this.log, required this.isLast});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final meta = _actionMeta(log.action);
    return IntrinsicHeight(
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Column(children: [
          Container(width: 36, height: 36,
            decoration: BoxDecoration(color: meta.color.withValues(alpha: 0.12), shape: BoxShape.circle),
            child: Icon(meta.icon, size: 18, color: meta.color)),
          if (!isLast) Expanded(child: Container(width: 2, margin: const EdgeInsets.symmetric(vertical: 4),
              color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5))),
        ]),
        const SizedBox(width: AppSpacing.sm),
        Expanded(child: Padding(padding: const EdgeInsets.only(bottom: 20), child: Column(
          crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(meta.label, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
          if (log.details != null && log.details!.isNotEmpty)
            Padding(padding: const EdgeInsets.only(top: 2),
              child: Text(log.details!.entries.map((e) => '${e.key}: ${e.value}').join(' · '),
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  maxLines: 3, overflow: TextOverflow.ellipsis)),
          const SizedBox(height: 6),
          Wrap(spacing: AppSpacing.sm, runSpacing: 4, children: [
            if (log.userName.isNotEmpty)
              _MetaChip(icon: Icons.person_outline_rounded, text: log.userName),
            _MetaChip(icon: Icons.access_time_rounded,
                text: AppFormatters.formatDateTime(log.timestamp)),
            if (log.targetId.isNotEmpty)
              _MetaChip(icon: Icons.tag_rounded, text: log.targetId.length > 12 ? '${log.targetId.substring(0, 12)}...' : log.targetId),
          ]),
        ]))),
      ]),
    );
  }
}

class _MetaChip extends StatelessWidget {
  final IconData icon; final String text;
  const _MetaChip({required this.icon, required this.text});
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, size: 13, color: theme.colorScheme.onSurfaceVariant),
      const SizedBox(width: 3),
      Text(text, style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
    ]);
  }
}

_ActionMeta _actionMeta(String action) {
  switch (action) {
    case AuditAction.surveyCreated: return const _ActionMeta(Icons.note_add_rounded, 'Survey Created', AppColors.primaryGreen);
    case AuditAction.surveyUpdated: return const _ActionMeta(Icons.edit_note_rounded, 'Survey Updated', Colors.blue);
    case AuditAction.surveyDeleted: return const _ActionMeta(Icons.delete_outline_rounded, 'Survey Deleted', Colors.red);
    case AuditAction.staffCreated: return const _ActionMeta(Icons.person_add_alt_1_rounded, 'Staff Created', Colors.teal);
    case AuditAction.staffUpdated: return const _ActionMeta(Icons.manage_accounts_rounded, 'Staff Updated', Colors.indigo);
    case AuditAction.staffActivated: return const _ActionMeta(Icons.check_circle_outline_rounded, 'Staff Activated', AppColors.primaryGreen);
    case AuditAction.staffDeactivated: return const _ActionMeta(Icons.cancel_outlined, 'Staff Deactivated', Colors.orange);
    case AuditAction.passwordReset: return const _ActionMeta(Icons.lock_reset_rounded, 'Password Reset', Colors.amber);
    case AuditAction.login: return const _ActionMeta(Icons.login_rounded, 'User Login', Colors.cyan);
    case AuditAction.logout: return const _ActionMeta(Icons.logout_rounded, 'User Logout', Colors.grey);
    default: return const _ActionMeta(Icons.info_outline_rounded, '', Colors.blueGrey);
  }
}

class _ActionMeta {
  final IconData icon; final String label; final Color color;
  const _ActionMeta(this.icon, this.label, this.color);
}
