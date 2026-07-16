import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:phia_farmer_survey/config/routes.dart';
import 'package:phia_farmer_survey/config/theme/app_colors.dart';
import 'package:phia_farmer_survey/models/user_model.dart';
import 'package:phia_farmer_survey/services/auth_service.dart';
import 'package:phia_farmer_survey/services/audit_service.dart';
import 'package:phia_farmer_survey/models/audit_log_model.dart';
import 'package:phia_farmer_survey/providers/auth_provider.dart';
import 'package:phia_farmer_survey/widgets/empty_state.dart';
import 'package:phia_farmer_survey/widgets/loading_overlay.dart';

class StaffManagementScreen extends StatefulWidget {
  const StaffManagementScreen({super.key});

  @override
  State<StaffManagementScreen> createState() => _StaffManagementScreenState();
}

class _StaffManagementScreenState extends State<StaffManagementScreen> {
  List<UserModel> _staffList = [];
  List<UserModel> _filteredList = [];
  bool _isLoading = true;
  bool _isToggling = false;
  String? _errorMessage;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadStaff();
    _searchController.addListener(_filterStaff);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadStaff() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final staff = await AuthService.instance.getAllStaff();
      if (!mounted) return;
      setState(() {
        _staffList = staff;
        _filterStaff();
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Failed to load staff: ${e.toString()}';
        _isLoading = false;
      });
    }
  }

  void _filterStaff() {
    final query = _searchController.text.toLowerCase().trim();
    setState(() {
      if (query.isEmpty) {
        _filteredList = List.from(_staffList);
      } else {
        _filteredList = _staffList.where((s) {
          return s.displayName.toLowerCase().contains(query) ||
              s.email.toLowerCase().contains(query) ||
              (s.phoneNumber?.toLowerCase().contains(query) ?? false);
        }).toList();
      }
    });
  }

  Future<void> _toggleActiveStatus(UserModel staff) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(staff.isActive ? 'Deactivate Staff' : 'Activate Staff'),
        content: Text(
          staff.isActive
              ? 'Are you sure you want to deactivate ${staff.displayName}? They will no longer be able to log in.'
              : 'Activate ${staff.displayName}? They will be able to log in again.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(
              backgroundColor:
                  staff.isActive ? Colors.red.shade600 : AppColors.primaryGreen,
            ),
            child: Text(staff.isActive ? 'Deactivate' : 'Activate'),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    setState(() => _isToggling = true);
    try {
      await AuthService.instance.updateStaffProfile(
        staff.uid,
        isActive: !staff.isActive,
      );
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      await AuditService.instance.logEvent(
        userId: authProvider.currentUserId ?? '',
        userName: authProvider.displayName,
        userRole: authProvider.currentUser?.role ?? 'admin',
        targetType: 'user',
        action: staff.isActive ? AuditAction.staffDeactivated : AuditAction.staffActivated,
        targetId: staff.uid,
        details: {
          'name': staff.displayName,
          'action': staff.isActive ? 'deactivated' : 'activated',
        },
      );
      await _loadStaff();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${staff.displayName} has been ${staff.isActive ? "deactivated" : "activated"}.',
          ),
          backgroundColor: AppColors.primaryGreen,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to update status: ${e.toString()}'),
          backgroundColor: Colors.red.shade600,
        ),
      );
    } finally {
      if (mounted) setState(() => _isToggling = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return LoadingOverlay(
      isLoading: _isToggling,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Staff Management'),
          centerTitle: true,
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh_rounded),
              tooltip: 'Refresh',
              onPressed: _isLoading ? null : _loadStaff,
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () async {
            final result = await Navigator.pushNamed(context, AppRoutes.addStaff);
            if (result == true) _loadStaff();
          },
          icon: const Icon(Icons.person_add_rounded),
          label: const Text('Add Staff'),
          backgroundColor: AppColors.primaryGreen,
          foregroundColor: Colors.white,
        ),
        body: Column(
          children: [
            // Search bar
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search by name, email, or phone...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear_rounded),
                          onPressed: () {
                            _searchController.clear();
                          },
                        )
                      : null,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                  fillColor: theme.colorScheme.surfaceContainerLow,
                ),
              ),
            ),

            // Staff count badge
            if (!_isLoading && _errorMessage == null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.primaryGreen.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${_filteredList.length} staff member${_filteredList.length == 1 ? '' : 's'}',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: AppColors.primaryGreen,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            // Content
            Expanded(
              child: _buildContent(theme),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(ThemeData theme) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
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
                onPressed: _loadStaff,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (_filteredList.isEmpty) {
      if (_searchController.text.isNotEmpty) {
        return Center(
          child: EmptyState(
            icon: Icons.search_off_rounded,
            title: 'No Results',
            description: 'No staff members match your search.',
          ),
        );
      }
      return Center(
        child: EmptyState(
          icon: Icons.people_outline_rounded,
          title: 'No Staff Members',
          description: 'Add your first staff member to get started.',
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadStaff,
      color: AppColors.primaryGreen,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
        itemCount: _filteredList.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final staff = _filteredList[index];
          return _StaffCard(
            staff: staff,
            onTap: () async {
              final result = await Navigator.pushNamed(
                context,
                AppRoutes.editStaff,
                arguments: staff.uid,
              );
              if (result == true) _loadStaff();
            },
            onToggleActive: () => _toggleActiveStatus(staff),
          );
        },
      ),
    );
  }
}

class _StaffCard extends StatelessWidget {
  final UserModel staff;
  final VoidCallback onTap;
  final VoidCallback onToggleActive;

  const _StaffCard({
    required this.staff,
    required this.onTap,
    required this.onToggleActive,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isActive = staff.isActive;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isActive
              ? theme.colorScheme.outlineVariant
              : Colors.red.shade200,
          width: 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Avatar
              CircleAvatar(
                radius: 24,
                backgroundColor: isActive
                    ? AppColors.primaryGreen.withOpacity(0.15)
                    : Colors.grey.shade200,
                child: Text(
                  staff.displayName.isNotEmpty
                      ? staff.displayName[0].toUpperCase()
                      : '?',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: isActive ? AppColors.primaryGreen : Colors.grey,
                  ),
                ),
              ),
              const SizedBox(width: 16),

              // Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            staff.displayName,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: isActive ? null : Colors.grey,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: _getRoleBadgeColor(staff.role).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            staff.role.toUpperCase(),
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: _getRoleBadgeColor(staff.role),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.email_outlined,
                          size: 14,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            staff.email,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    if (staff.phoneNumber != null && staff.phoneNumber!.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Icon(
                            Icons.phone_outlined,
                            size: 14,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            staff.phoneNumber!,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),

              // Active toggle
              Column(
                children: [
                  Switch.adaptive(
                    value: isActive,
                    onChanged: (_) => onToggleActive(),
                    activeColor: AppColors.primaryGreen,
                  ),
                  Text(
                    isActive ? 'Active' : 'Inactive',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: isActive ? AppColors.primaryGreen : Colors.red.shade400,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getRoleBadgeColor(String role) {
    switch (role.toLowerCase()) {
      case 'admin':
        return Colors.deepPurple;
      case 'staff':
        return AppColors.primaryGreen;
      default:
        return Colors.blueGrey;
    }
  }
}
