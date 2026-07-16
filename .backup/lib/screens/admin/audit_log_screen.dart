import 'package:flutter/material.dart';

import 'package:phia_farmer_survey/config/theme/app_colors.dart';
import 'package:phia_farmer_survey/models/audit_log_model.dart';
import 'package:phia_farmer_survey/services/audit_service.dart';
import 'package:phia_farmer_survey/utils/formatters.dart';
import 'package:phia_farmer_survey/widgets/empty_state.dart';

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
  void initState() {
    super.initState();
    _loadLogs();
  }

  Future<void> _loadLogs() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final logs = await AuditService.instance.getAuditLogs();
      if (!mounted) return;
      setState(() {
        _logs = logs;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Failed to load audit logs: ${e.toString()}';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Audit Log'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Refresh',
            onPressed: _isLoading ? null : _loadLogs,
          ),
        ],
      ),
      body: _buildBody(theme),
    );
  }

  Widget _buildBody(ThemeData theme) {
    if (_isLoading) {
      return _buildLoadingShimmer(theme);
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.error_outline_rounded, size: 56, color: Colors.red.shade400),
              const SizedBox(height: 16),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge?.copyWith(color: Colors.red.shade700),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _loadLogs,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (_logs.isEmpty) {
      return Center(
        child: EmptyState(
          icon: Icons.history_rounded,
          title: 'No Audit Logs',
          description:
              'Audit trail events will appear here as actions are performed.',
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadLogs,
      color: AppColors.primaryGreen,
      child: Column(
        children: [
          // Log count badge
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.primaryGreen.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${_logs.length} log entr${_logs.length == 1 ? 'y' : 'ies'}',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: AppColors.primaryGreen,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              itemCount: _logs.length,
              itemBuilder: (context, index) {
                final log = _logs[index];
                final isLast = index == _logs.length - 1;
                return _AuditLogTile(
                  log: log,
                  isLast: isLast,
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingShimmer(ThemeData theme) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 8,
      itemBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Icon placeholder
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest.withOpacity(0.5),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: double.infinity,
                      height: 14,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerHighest.withOpacity(0.5),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      width: 180,
                      height: 12,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerHighest.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      width: 120,
                      height: 10,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerHighest.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(4),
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
  }
}

class _AuditLogTile extends StatelessWidget {
  final AuditLogModel log;
  final bool isLast;

  const _AuditLogTile({
    required this.log,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final actionMeta = _getActionMeta(log.action);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Timeline column
          Column(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: actionMeta.color.withOpacity(0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  actionMeta.icon,
                  size: 20,
                  color: actionMeta.color,
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    color: theme.colorScheme.outlineVariant.withOpacity(0.5),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 12),

          // Content
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Action label
                  Text(
                    actionMeta.label,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),

                  // Details
                  if (log.details != null && log.details!.isNotEmpty)
                    Text(
                      _formatDetails(log.details!),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  const SizedBox(height: 6),

                  // Meta row: user + timestamp
                  Wrap(
                    spacing: 12,
                    runSpacing: 4,
                    children: [
                      if (log.userName != null && log.userName!.isNotEmpty)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.person_outline_rounded,
                              size: 13,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              log.userName!,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.access_time_rounded,
                            size: 13,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            log.timestamp != null
                                ? AppFormatters.formatDateTime(log.timestamp!)
                                : 'Unknown time',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                      if (log.targetId != null && log.targetId!.isNotEmpty)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.tag_rounded,
                              size: 13,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              log.targetId!.length > 12
                                  ? '${log.targetId!.substring(0, 12)}...'
                                  : log.targetId!,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                                fontFamily: 'monospace',
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  _ActionMeta _getActionMeta(String action) {
    switch (action) {
      case AuditAction.surveyCreated:
        return _ActionMeta(
          icon: Icons.note_add_rounded,
          label: 'Survey Created',
          color: AppColors.primaryGreen,
        );
      case AuditAction.surveyUpdated:
        return _ActionMeta(
          icon: Icons.edit_note_rounded,
          label: 'Survey Updated',
          color: Colors.blue.shade600,
        );
      case AuditAction.surveyDeleted:
        return _ActionMeta(
          icon: Icons.delete_outline_rounded,
          label: 'Survey Deleted',
          color: Colors.red.shade600,
        );
      case AuditAction.staffCreated:
        return _ActionMeta(
          icon: Icons.person_add_alt_1_rounded,
          label: 'Staff Created',
          color: Colors.teal.shade600,
        );
      case AuditAction.staffUpdated:
        return _ActionMeta(
          icon: Icons.manage_accounts_rounded,
          label: 'Staff Updated',
          color: Colors.indigo.shade600,
        );
      case AuditAction.staffActivated:
        return _ActionMeta(
          icon: Icons.check_circle_outline_rounded,
          label: 'Staff Activated',
          color: AppColors.primaryGreen,
        );
      case AuditAction.staffDeactivated:
        return _ActionMeta(
          icon: Icons.cancel_outlined,
          label: 'Staff Deactivated',
          color: Colors.orange.shade700,
        );
      case AuditAction.passwordReset:
        return _ActionMeta(
          icon: Icons.lock_reset_rounded,
          label: 'Password Reset',
          color: Colors.amber.shade700,
        );
      case AuditAction.login:
        return _ActionMeta(
          icon: Icons.login_rounded,
          label: 'User Login',
          color: Colors.cyan.shade700,
        );
      case AuditAction.logout:
        return _ActionMeta(
          icon: Icons.logout_rounded,
          label: 'User Logout',
          color: Colors.grey.shade600,
        );
      default:
        return _ActionMeta(
          icon: Icons.info_outline_rounded,
          label: action.toString().split('.').last,
          color: Colors.blueGrey,
        );
    }
  }

  /// Formats the audit [details] map into a single-line human-readable string.
  String _formatDetails(Map<String, dynamic> details) {
    return details.entries
        .map((e) => '${e.key}: ${e.value}')
        .join(' · ');
  }
}

class _ActionMeta {
  final IconData icon;
  final String label;
  final Color color;

  const _ActionMeta({
    required this.icon,
    required this.label,
    required this.color,
  });
}
