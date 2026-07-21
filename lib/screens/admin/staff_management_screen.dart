import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:phia_farmer_survey/config/routes.dart';
import 'package:phia_farmer_survey/config/theme/app_colors.dart';
import 'package:phia_farmer_survey/config/theme/app_radius.dart';
import 'package:phia_farmer_survey/config/theme/app_spacing.dart';
import 'package:phia_farmer_survey/config/theme/app_typography.dart';
import 'package:phia_farmer_survey/core/widgets/app_card.dart';
import 'package:phia_farmer_survey/core/widgets/app_fab.dart';
import 'package:phia_farmer_survey/core/widgets/app_snackbar.dart';
import 'package:phia_farmer_survey/core/widgets/app_text_field.dart';
import 'package:phia_farmer_survey/core/widgets/confirmation_dialog.dart';
import 'package:phia_farmer_survey/core/widgets/empty_state.dart';
import 'package:phia_farmer_survey/core/widgets/status_badge.dart';
import 'package:phia_farmer_survey/models/audit_log_model.dart';
import 'package:phia_farmer_survey/models/user_model.dart';
import 'package:phia_farmer_survey/providers/auth_provider.dart';
import 'package:phia_farmer_survey/services/audit_service.dart';
import 'package:phia_farmer_survey/services/auth_service.dart';

class StaffManagementScreen extends StatefulWidget {
  const StaffManagementScreen({super.key});

  @override
  State<StaffManagementScreen> createState() => _StaffManagementScreenState();
}

class _StaffManagementScreenState extends State<StaffManagementScreen> {
  List<UserModel> _staffList = [];
  bool _isLoading = true;
  String? _errorMessage;
  final _searchCtrl = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadStaff();
    _searchCtrl.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchCtrl.removeListener(_onSearchChanged);
    _searchCtrl.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    setState(() => _searchQuery = _searchCtrl.text.toLowerCase().trim());
  }

  List<UserModel> get _filteredList => _searchQuery.isEmpty
      ? _staffList
      : _staffList.where((s) =>
          s.displayName.toLowerCase().contains(_searchQuery) ||
          s.email.toLowerCase().contains(_searchQuery) ||
          (s.phoneNumber?.toLowerCase().contains(_searchQuery) ?? false)
        ).toList();

  Future<void> _loadStaff() async {
    setState(() { _isLoading = true; _errorMessage = null; });
    try {
      final staff = await AuthService.instance.getAllStaff();
      if (!mounted) return;
      setState(() { _staffList = staff; _isLoading = false; });
    } catch (e) {
      if (!mounted) return;
      setState(() { _errorMessage = 'Failed to load staff: ${e.toString()}'; _isLoading = false; });
    }
  }

  Future<void> _toggleActiveStatus(UserModel staff) async {
    final confirmed = await AppDialog.show(
      context: context,
      title: staff.isActive ? 'Deactivate Staff' : 'Activate Staff',
      description: staff.isActive
          ? '${staff.displayName} will no longer be able to log in.'
          : '${staff.displayName} will be able to log in again.',
      confirmLabel: staff.isActive ? 'Deactivate' : 'Activate',
      variant: staff.isActive ? DialogVariant.danger : DialogVariant.normal,
      icon: staff.isActive ? Icons.cancel_rounded : Icons.check_circle_rounded,
    );
    if (confirmed != true || !mounted) return;

    try {
      await AuthService.instance.updateStaffProfile(staff.uid, isActive: !staff.isActive);
      if (!mounted) return;
      final auth = context.read<AuthProvider>();
      await AuditService.instance.logEvent(
        userId: auth.currentUserId ?? '', userName: auth.displayName,
        userRole: auth.currentUser?.role ?? 'admin', targetType: 'user',
        action: staff.isActive ? AuditAction.staffDeactivated : AuditAction.staffActivated,
        targetId: staff.uid,
        details: {'name': staff.displayName, 'action': staff.isActive ? 'deactivated' : 'activated'},
      );
      await _loadStaff();
      if (!mounted) return;
      AppSnackbar.success(context, '${staff.displayName} has been ${staff.isActive ? "deactivated" : "activated"}.');
    } catch (e) {
      if (mounted) AppSnackbar.error(context, 'Failed to update status: ${e.toString()}');
    }
  }

  Future<void> _navigateAddStaff() async {
    final result = await Navigator.pushNamed(context, AppRoutes.addStaff);
    if (result == true) _loadStaff();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Staff Management'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Refresh',
            onPressed: _isLoading ? null : _loadStaff,
          ),
        ],
      ),
      floatingActionButton: AppFab(
        variant: AppFabVariant.extended,
        icon: const Icon(Icons.person_add_rounded),
        label: 'Add Staff',
        onPressed: _navigateAddStaff,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md, AppSpacing.xs),
            child: AppTextField(
              type: AppTextFieldType.search,
              hint: 'Search by name, email, or phone...',
              controller: _searchCtrl,
              onClear: () => _searchCtrl.clear(),
            ),
          ),
          if (!_isLoading && _errorMessage == null && _staffList.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Row(
                children: [
                  StatusBadge(
                    variant: BadgeVariant.neutral,
                    label: '${_filteredList.length} staff member${_filteredList.length == 1 ? '' : 's'}',
                  ),
                ],
              ),
            ),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return Semantics(
        label: 'Loading staff members',
        child: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: EmptyState(
          icon: Icons.error_outline_rounded,
          title: 'Failed to Load',
          description: _errorMessage,
          primaryLabel: 'Retry',
          onPrimary: _loadStaff,
        ),
      );
    }

    if (_filteredList.isEmpty) {
      return _searchQuery.isNotEmpty
          ? const EmptyState(icon: Icons.search_off_rounded, title: 'No Results',
              description: 'No staff members match your search.')
          : const EmptyState(icon: Icons.people_outline_rounded, title: 'No Staff Members',
              description: 'Add your first staff member to get started.');
    }

    return RefreshIndicator(
      onRefresh: _loadStaff,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.md, 100),
        itemCount: _filteredList.length,
        itemBuilder: (_, i) {
          final staff = _filteredList[i];
          return _StaffCard(
            key: ValueKey(staff.uid),
            staff: staff,
            onTap: () async {
              final result = await Navigator.pushNamed(context, AppRoutes.editStaff, arguments: staff.uid);
              if (result == true) _loadStaff();
            },
            onToggleActive: () => _toggleActiveStatus(staff),
          );
        },
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// Sub-widgets
// ═══════════════════════════════════════════════════════════════════════════

class _StaffCard extends StatelessWidget {
  final UserModel staff;
  final VoidCallback onTap;
  final VoidCallback onToggleActive;
  const _StaffCard({super.key, required this.staff, required this.onTap, required this.onToggleActive});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isActive = staff.isActive;
    final tileColor = theme.colorScheme.primary;

    return Semantics(
      label: '${staff.displayName}, ${staff.role}',
      hint: 'Tap to edit',
      child: Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.xs),
        child: AppCard(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                Container(
                  width: 48, height: 48,
                  decoration: BoxDecoration(
                    color: isActive ? tileColor.withValues(alpha: 0.12) : theme.colorScheme.surfaceContainerHighest,
                    borderRadius: AppRadius.smRadius,
                  ),
                  child: Center(child: Text(
                    staff.displayName.isNotEmpty ? staff.displayName[0].toUpperCase() : '?',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: AppTypography.bold,
                      color: isActive ? tileColor : theme.colorScheme.onSurfaceVariant,
                    ),
                  )),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Expanded(child: Text(staff.displayName,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: AppTypography.semiBold,
                            color: isActive ? null : theme.colorScheme.onSurfaceVariant,
                          ), overflow: TextOverflow.ellipsis)),
                      const SizedBox(width: AppSpacing.xs),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: _roleColor(staff.role, theme).withValues(alpha: 0.12),
                          borderRadius: AppRadius.smRadius,
                        ),
                        child: Text(staff.role.toUpperCase(),
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: _roleColor(staff.role, theme),
                              fontWeight: FontWeight.w700)),
                      ),
                    ]),
                    const SizedBox(height: 4),
                    _Meta(icon: Icons.email_outlined, text: staff.email),
                    if (staff.phoneNumber != null && staff.phoneNumber!.isNotEmpty)
                      _Meta(icon: Icons.phone_outlined, text: staff.phoneNumber!),
                  ],
                )),
                const SizedBox(width: AppSpacing.xs),
                Semantics(
                  label: isActive ? 'Active' : 'Inactive',
                  child: Column(children: [
                    Switch.adaptive(value: isActive, onChanged: (_) => onToggleActive()),
                    Text(isActive ? 'Active' : 'Inactive',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: isActive ? AppColors.syncedColor : theme.colorScheme.error,
                          fontWeight: FontWeight.w600)),
                  ]),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color _roleColor(String role, ThemeData theme) {
    switch (role.toLowerCase()) {
      case 'admin': return theme.colorScheme.tertiary;
      case 'staff': return theme.colorScheme.primary;
      default: return theme.colorScheme.onSurfaceVariant;
    }
  }
}

class _Meta extends StatelessWidget {
  final IconData icon;
  final String text;
  const _Meta({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      label: text,
      child: Row(children: [
        Icon(icon, size: 14, color: theme.colorScheme.onSurfaceVariant),
        const SizedBox(width: 4),
        Expanded(child: Text(text,
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            overflow: TextOverflow.ellipsis)),
      ]),
    );
  }
}
