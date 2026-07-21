import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:phia_farmer_survey/config/theme/app_colors.dart';
import 'package:phia_farmer_survey/config/theme/app_radius.dart';
import 'package:phia_farmer_survey/config/theme/app_spacing.dart';
import 'package:phia_farmer_survey/config/theme/app_typography.dart';
import 'package:phia_farmer_survey/core/widgets/app_button.dart';
import 'package:phia_farmer_survey/core/widgets/app_card.dart';
import 'package:phia_farmer_survey/core/widgets/app_snackbar.dart';
import 'package:phia_farmer_survey/core/widgets/app_text_field.dart';
import 'package:phia_farmer_survey/core/widgets/confirmation_dialog.dart';
import 'package:phia_farmer_survey/models/audit_log_model.dart';
import 'package:phia_farmer_survey/models/user_model.dart';
import 'package:phia_farmer_survey/providers/auth_provider.dart';
import 'package:phia_farmer_survey/services/audit_service.dart';
import 'package:phia_farmer_survey/services/auth_service.dart';
import 'package:phia_farmer_survey/widgets/loading_overlay.dart';

class EditStaffScreen extends StatefulWidget {
  final String staffUid;
  const EditStaffScreen({super.key, required this.staffUid});

  @override
  State<EditStaffScreen> createState() => _EditStaffScreenState();
}

class _EditStaffScreenState extends State<EditStaffScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  UserModel? _staff;
  bool _isLoadingProfile = true;
  bool _isSaving = false;
  bool _isResettingPwd = false;
  bool _isActive = true;
  String? _loadError;
  bool _hasChanges = false;

  @override
  void initState() { super.initState(); _loadStaffProfile(); }

  @override
  void dispose() {
    _nameCtrl.dispose(); _phoneCtrl.dispose(); super.dispose();
  }

  Future<void> _loadStaffProfile() async {
    setState(() { _isLoadingProfile = true; _loadError = null; });
    try {
      final staff = await AuthService.instance.getStaffById(widget.staffUid);
      if (!mounted) return;
      setState(() {
        _staff = staff; _nameCtrl.text = staff!.displayName;
        _phoneCtrl.text = staff.phoneNumber ?? ''; _isActive = staff.isActive;
        _isLoadingProfile = false;
      });
      _nameCtrl.addListener(_onChanged); _phoneCtrl.addListener(_onChanged);
    } catch (e) {
      if (!mounted) return;
      setState(() { _loadError = 'Failed to load staff profile: ${e.toString()}'; _isLoadingProfile = false; });
    }
  }

  void _onChanged() {
    if (_staff == null) return;
    final changed = _nameCtrl.text.trim() != _staff!.displayName ||
        _phoneCtrl.text.trim() != (_staff!.phoneNumber ?? '') || _isActive != _staff!.isActive;
    if (changed != _hasChanges) setState(() => _hasChanges = changed);
  }

  Future<void> _saveChanges() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    try {
      await AuthService.instance.updateStaffProfile(widget.staffUid,
          displayName: _nameCtrl.text.trim(), phoneNumber: _phoneCtrl.text.trim(), isActive: _isActive);
      if (!mounted) return;
      final auth = context.read<AuthProvider>();
      await AuditService.instance.logEvent(
        userId: auth.currentUserId ?? '', userName: auth.displayName,
        userRole: auth.currentUser?.role ?? 'admin', targetType: 'user',
        action: AuditAction.staffUpdated, targetId: widget.staffUid,
        details: {'name': _nameCtrl.text.trim(), 'staffUid': widget.staffUid},
      );
      if (!mounted) return;
      AppSnackbar.success(context, 'Staff profile updated successfully');
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      AppSnackbar.error(context, 'Failed to save changes: ${e.toString()}');
    } finally { if (mounted) setState(() => _isSaving = false); }
  }

  Future<void> _resetPassword() async {
    final confirmed = await AppDialog.show(
      context: context, title: 'Reset Password',
      description: 'Send a password reset email to ${_staff?.email ?? 'this staff member'}?',
      confirmLabel: 'Reset Password', variant: DialogVariant.warning,
      icon: Icons.lock_reset_rounded,
    );
    if (confirmed != true || !mounted) return;
    setState(() => _isResettingPwd = true);
    try {
      await AuthService.instance.resetStaffPassword(_staff?.email ?? '');
      if (!mounted) return;
      final auth = context.read<AuthProvider>();
      await AuditService.instance.logEvent(
        userId: auth.currentUserId ?? '', userName: auth.displayName,
        userRole: auth.currentUser?.role ?? 'admin', targetType: 'user',
        action: AuditAction.passwordReset, targetId: widget.staffUid,
        details: {'email': _staff?.email ?? '', 'staffUid': widget.staffUid},
      );
      if (!mounted) return;
      AppSnackbar.success(context, 'Password reset email sent to ${_staff?.email ?? 'staff'}');
    } catch (e) {
      if (!mounted) return;
      AppSnackbar.error(context, 'Failed to reset password: ${e.toString()}');
    } finally { if (mounted) setState(() => _isResettingPwd = false); }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return LoadingOverlay(
      isLoading: _isSaving, message: 'Saving changes...',
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Edit Staff'),
          actions: [_hasChanges
              ? TextButton(onPressed: _isSaving ? null : _saveChanges,
                  child: const Text('Save'))
              : const SizedBox()],
        ),
        body: _isLoadingProfile
            ? const Center(child: CircularProgressIndicator())
            : _loadError != null
                ? Center(child: Padding(padding: const EdgeInsets.all(24),
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Icon(Icons.error_outline_rounded, size: 56, color: Colors.red.shade400),
                      const SizedBox(height: 16),
                      Text(_loadError!, textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.red.shade700)),
                      const SizedBox(height: 16),
                      FilledButton.icon(onPressed: _loadStaffProfile,
                          icon: const Icon(Icons.refresh_rounded), label: const Text('Retry')),
                    ])))
                : SingleChildScrollView(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Form(key: _formKey, child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Center(child: Column(children: [
                          Container(
                            width: 80, height: 80,
                            decoration: BoxDecoration(
                              color: AppColors.primaryGreen.withValues(alpha: 0.12),
                              borderRadius: AppRadius.fullRadius,
                            ),
                            child: Center(child: Text(
                              _staff?.displayName.isNotEmpty == true ? _staff!.displayName[0].toUpperCase() : '?',
                              style: theme.textTheme.headlineMedium?.copyWith(
                                fontWeight: AppTypography.bold, color: AppColors.primaryGreen,
                              ),
                            )),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(_staff?.email ?? '',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant)),
                          const SizedBox(height: AppSpacing.xxs),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(
                              color: _roleColor(_staff?.role ?? '').withValues(alpha: 0.12),
                              borderRadius: AppRadius.fullRadius,
                            ),
                            child: Text((_staff?.role ?? 'staff').toUpperCase(),
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: _roleColor(_staff?.role ?? ''),
                                  fontWeight: FontWeight.w700)),
                          ),
                        ])),
                        const SizedBox(height: AppSpacing.xl),

                        AppCard(variant: AppCardVariant.filled, padding: const EdgeInsets.all(AppSpacing.md),
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text('Profile Information',
                                style: theme.textTheme.titleSmall?.copyWith(fontWeight: AppTypography.semiBold)),
                            const SizedBox(height: AppSpacing.md),
                            AppTextField(label: 'Full Name', controller: _nameCtrl,
                                textCapitalization: TextCapitalization.words,
                                prefixIcon: const Icon(Icons.person_outline_rounded),
                                validator: (v) => v == null || v.trim().isEmpty ? 'Name is required'
                                    : v.trim().length < 2 ? 'Name must be at least 2 characters' : null),
                            const SizedBox(height: AppSpacing.md),
                            AppTextField(label: 'Phone Number', controller: _phoneCtrl,
                                keyboardType: TextInputType.phone,
                                prefixIcon: const Icon(Icons.phone_outlined),
                                validator: (v) => v != null && v.trim().isNotEmpty && v.trim().length < 10
                                    ? 'Enter a valid phone number' : null),
                          ]),
                        ),
                        const SizedBox(height: AppSpacing.md),

                        AppCard(variant: AppCardVariant.filled,
                          child: SwitchListTile.adaptive(
                            title: const Text('Account Active'),
                            subtitle: Text(_isActive
                                ? 'Staff member can log in and submit surveys'
                                : 'Staff member is deactivated and cannot log in'),
                            value: _isActive,
                            onChanged: (v) { setState(() { _isActive = v; _onChanged(); }); },
                            activeThumbColor: AppColors.primaryGreen,
                            secondary: Icon(_isActive ? Icons.check_circle_rounded : Icons.cancel_rounded,
                                color: _isActive ? AppColors.primaryGreen : theme.colorScheme.error),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xl),

                        AppButton(label: 'Save Changes', onPressed: _hasChanges && !_isSaving ? _saveChanges : null,
                            variant: AppButtonVariant.primary, expanded: true,
                            leading: const Icon(Icons.save_rounded, size: 18)),
                        const SizedBox(height: AppSpacing.lg),

                        Row(children: [
                          const Expanded(child: Divider()),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                            child: Text('Account Actions', style: theme.textTheme.labelMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant)),
                          ),
                          const Expanded(child: Divider()),
                        ]),
                        const SizedBox(height: AppSpacing.md),

                        AppButton(label: _isResettingPwd ? 'Sending Reset Email...' : 'Reset Password',
                            onPressed: _isResettingPwd ? null : _resetPassword,
                            variant: AppButtonVariant.outlined, expanded: true,
                            loading: _isResettingPwd,
                            leading: const Icon(Icons.lock_reset_rounded, size: 18)),
                        const SizedBox(height: AppSpacing.lg),
                      ],
                    ))),
      ),
    );
  }

  Color _roleColor(String role) {
    switch (role.toLowerCase()) {
      case 'admin': return Colors.deepPurple;
      case 'staff': return AppColors.primaryGreen;
      default: return Colors.blueGrey;
    }
  }
}
