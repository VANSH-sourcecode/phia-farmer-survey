import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:phia_farmer_survey/config/theme/app_colors.dart';
import 'package:phia_farmer_survey/models/user_model.dart';
import 'package:phia_farmer_survey/providers/auth_provider.dart';
import 'package:phia_farmer_survey/services/auth_service.dart';
import 'package:phia_farmer_survey/services/audit_service.dart';
import 'package:phia_farmer_survey/models/audit_log_model.dart';
import 'package:phia_farmer_survey/widgets/loading_overlay.dart';
import 'package:phia_farmer_survey/widgets/confirmation_dialog.dart';

class EditStaffScreen extends StatefulWidget {
  final String staffUid;

  const EditStaffScreen({super.key, required this.staffUid});

  @override
  State<EditStaffScreen> createState() => _EditStaffScreenState();
}

class _EditStaffScreenState extends State<EditStaffScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();

  UserModel? _staff;
  bool _isLoadingProfile = true;
  bool _isSaving = false;
  bool _isResettingPassword = false;
  bool _isActive = true;
  String? _loadError;
  bool _hasChanges = false;

  @override
  void initState() {
    super.initState();
    _loadStaffProfile();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _loadStaffProfile() async {
    setState(() {
      _isLoadingProfile = true;
      _loadError = null;
    });

    try {
      final staff = await AuthService.instance.getStaffById(widget.staffUid);
      if (!mounted) return;
      setState(() {
        _staff = staff;
        _nameController.text = staff!.displayName;
        _phoneController.text = staff.phoneNumber ?? '';
        _isActive = staff.isActive;
        _isLoadingProfile = false;
      });

      // Listen for changes
      _nameController.addListener(_onFieldChanged);
      _phoneController.addListener(_onFieldChanged);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loadError = 'Failed to load staff profile: ${e.toString()}';
        _isLoadingProfile = false;
      });
    }
  }

  void _onFieldChanged() {
    if (_staff == null) return;
    final changed = _nameController.text.trim() != _staff!.displayName ||
        _phoneController.text.trim() != (_staff!.phoneNumber ?? '') ||
        _isActive != _staff!.isActive;
    if (changed != _hasChanges) {
      setState(() => _hasChanges = changed);
    }
  }

  Future<void> _saveChanges() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      await AuthService.instance.updateStaffProfile(
        widget.staffUid,
        displayName: _nameController.text.trim(),
        phoneNumber: _phoneController.text.trim(),
        isActive: _isActive,
      );

      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      await AuditService.instance.logEvent(
        userId: authProvider.currentUserId ?? '',
        userName: authProvider.displayName,
        userRole: authProvider.currentUser?.role ?? 'admin',
        targetType: 'user',
        action: AuditAction.staffUpdated,
        targetId: widget.staffUid,
        details: {
          'name': _nameController.text.trim(),
          'staffUid': widget.staffUid,
        },
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Staff profile updated successfully'),
          backgroundColor: AppColors.primaryGreen,
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to save changes: ${e.toString()}'),
          backgroundColor: Colors.red.shade600,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _resetPassword() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final confirmed = await ConfirmationDialog.show(
      context,
      title: 'Reset Password',
      message:
          'Send a password reset email to ${_staff?.email ?? 'this staff member'}? They will need to set a new password.',
      confirmLabel: 'Reset Password',
      confirmColor: Colors.orange.shade700,
      icon: Icons.lock_reset_rounded,
    );

    if (confirmed != true || !mounted) return;

    setState(() => _isResettingPassword = true);

    try {
      await AuthService.instance.resetStaffPassword(_staff?.email ?? '');

      await AuditService.instance.logEvent(
        userId: authProvider.currentUserId ?? '',
        userName: authProvider.displayName,
        userRole: authProvider.currentUser?.role ?? 'admin',
        targetType: 'user',
        action: AuditAction.passwordReset,
        targetId: widget.staffUid,
        details: {
          'email': _staff?.email ?? '',
          'staffUid': widget.staffUid,
        },
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Password reset email sent to ${_staff?.email ?? 'staff'}'),
          backgroundColor: AppColors.primaryGreen,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to reset password: ${e.toString()}'),
          backgroundColor: Colors.red.shade600,
        ),
      );
    } finally {
      if (mounted) setState(() => _isResettingPassword = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return LoadingOverlay(
      isLoading: _isSaving,
      message: 'Saving changes...',
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Edit Staff'),
          centerTitle: true,
          actions: [
            if (_hasChanges)
              TextButton.icon(
                onPressed: _isSaving ? null : _saveChanges,
                icon: const Icon(Icons.save_rounded),
                label: const Text('Save'),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.primaryGreen,
                ),
              ),
          ],
        ),
        body: _buildBody(theme),
      ),
    );
  }

  Widget _buildBody(ThemeData theme) {
    if (_isLoadingProfile) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_loadError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.error_outline_rounded, size: 56, color: Colors.red.shade400),
              const SizedBox(height: 16),
              Text(
                _loadError!,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge?.copyWith(color: Colors.red.shade700),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _loadStaffProfile,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Profile header
            Center(
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: AppColors.primaryGreen.withOpacity(0.15),
                    child: Text(
                      _staff?.displayName.isNotEmpty == true
                          ? _staff!.displayName[0].toUpperCase()
                          : '?',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryGreen,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _staff?.email ?? '',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: _getRoleColor(_staff?.role ?? '').withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      (_staff?.role ?? 'staff').toUpperCase(),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: _getRoleColor(_staff?.role ?? ''),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Editable fields section
            Text(
              'Profile Information',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),

            // Full Name
            TextFormField(
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: 'Full Name',
                prefixIcon: const Icon(Icons.person_outline_rounded),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Name is required';
                }
                if (value.trim().length < 2) {
                  return 'Name must be at least 2 characters';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Phone
            TextFormField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.done,
              decoration: InputDecoration(
                labelText: 'Phone Number',
                prefixIcon: const Icon(Icons.phone_outlined),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              validator: (value) {
                if (value != null && value.trim().isNotEmpty && value.trim().length < 10) {
                  return 'Enter a valid phone number';
                }
                return null;
              },
            ),
            const SizedBox(height: 24),

            // Active Status
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: theme.colorScheme.outlineVariant),
              ),
              child: SwitchListTile.adaptive(
                title: const Text('Account Active'),
                subtitle: Text(
                  _isActive
                      ? 'Staff member can log in and submit surveys'
                      : 'Staff member is deactivated and cannot log in',
                ),
                value: _isActive,
                onChanged: (value) {
                  setState(() {
                    _isActive = value;
                    _onFieldChanged();
                  });
                },
                activeColor: AppColors.primaryGreen,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                secondary: Icon(
                  _isActive ? Icons.check_circle_rounded : Icons.cancel_rounded,
                  color: _isActive ? AppColors.primaryGreen : Colors.red.shade400,
                ),
              ),
            ),
            const SizedBox(height: 32),

            // Save button
            FilledButton.icon(
              onPressed: (_hasChanges && !_isSaving) ? _saveChanges : null,
              icon: const Icon(Icons.save_rounded),
              label: const Text(
                'Save Changes',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primaryGreen,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Divider
            Row(
              children: [
                const Expanded(child: Divider()),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    'Account Actions',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                const Expanded(child: Divider()),
              ],
            ),
            const SizedBox(height: 16),

            // Reset Password
            OutlinedButton.icon(
              onPressed: _isResettingPassword ? null : _resetPassword,
              icon: _isResettingPassword
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.lock_reset_rounded),
              label: Text(
                _isResettingPassword ? 'Sending Reset Email...' : 'Reset Password',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.orange.shade700,
                side: BorderSide(color: Colors.orange.shade300),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Color _getRoleColor(String role) {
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
