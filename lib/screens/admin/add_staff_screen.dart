import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:phia_farmer_survey/config/theme/app_colors.dart';
import 'package:phia_farmer_survey/config/theme/app_spacing.dart';
import 'package:phia_farmer_survey/config/theme/app_typography.dart';
import 'package:phia_farmer_survey/core/widgets/app_button.dart';
import 'package:phia_farmer_survey/core/widgets/app_card.dart';
import 'package:phia_farmer_survey/core/widgets/app_snackbar.dart';
import 'package:phia_farmer_survey/core/widgets/app_text_field.dart';
import 'package:phia_farmer_survey/models/audit_log_model.dart';
import 'package:phia_farmer_survey/providers/auth_provider.dart';
import 'package:phia_farmer_survey/services/audit_service.dart';
import 'package:phia_farmer_survey/services/auth_service.dart';
import 'package:phia_farmer_survey/widgets/loading_overlay.dart';

class AddStaffScreen extends StatefulWidget {
  const AddStaffScreen({super.key});

  @override
  State<AddStaffScreen> createState() => _AddStaffScreenState();
}

class _AddStaffScreenState extends State<AddStaffScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmPwdCtrl = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _nameCtrl.dispose(); _emailCtrl.dispose(); _phoneCtrl.dispose();
    _passwordCtrl.dispose(); _confirmPwdCtrl.dispose();
    super.dispose();
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    try {
      final auth = context.read<AuthProvider>();
      await AuthService.instance.createStaffAccount(
        email: _emailCtrl.text.trim(), password: _passwordCtrl.text,
        displayName: _nameCtrl.text.trim(), phoneNumber: _phoneCtrl.text.trim(),
        creatorUid: auth.currentUserId ?? '', creatorName: auth.displayName,
      );
      await AuditService.instance.logEvent(
        userId: auth.currentUserId ?? '', userName: auth.displayName,
        userRole: auth.currentUser?.role ?? 'admin', targetType: 'user',
        action: AuditAction.staffCreated, targetId: _emailCtrl.text.trim(),
        details: {'name': _nameCtrl.text.trim(), 'email': _emailCtrl.text.trim()},
      );
      if (!mounted) return;
      AppSnackbar.success(context, 'Staff account created for ${_nameCtrl.text.trim()}');
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      AppSnackbar.error(context, 'Failed to create account: ${e.toString()}');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return LoadingOverlay(
      isLoading: _isLoading,
      message: 'Creating staff account...',
      child: Scaffold(
        appBar: AppBar(title: const Text('Add Staff Member')),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppCard(
                  variant: AppCardVariant.filled,
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(children: [
                    const Icon(Icons.person_add_alt_1_rounded, size: 48,
                        color: AppColors.primaryGreen),
                    const SizedBox(height: AppSpacing.sm),
                    Text('Create New Staff Account',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: AppTypography.semiBold,
                          color: AppColors.primaryGreen,
                        )),
                    const SizedBox(height: AppSpacing.xxs),
                    Text('Fill in the details below to add a new field staff member.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ), textAlign: TextAlign.center),
                  ]),
                ),
                const SizedBox(height: AppSpacing.lg),

                AppTextField(label: 'Full Name', controller: _nameCtrl,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    prefixIcon: const Icon(Icons.person_outline_rounded),
                    validator: (v) => v == null || v.trim().isEmpty ? 'Full name is required'
                        : v.trim().length < 2 ? 'Name must be at least 2 characters' : null),
                const SizedBox(height: AppSpacing.md),

                AppTextField(label: 'Email Address', controller: _emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    prefixIcon: const Icon(Icons.email_outlined),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return 'Email is required';
                      if (!RegExp(r'^[^@]+@[^@]+\.[^@]+$').hasMatch(v.trim())) return 'Enter a valid email address';
                      return null;
                    }),
                const SizedBox(height: AppSpacing.md),

                AppTextField(label: 'Phone Number', controller: _phoneCtrl,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                    prefixIcon: const Icon(Icons.phone_outlined),
                    validator: (v) => v == null || v.trim().isEmpty ? 'Phone number is required'
                        : v.trim().length < 10 ? 'Enter a valid phone number' : null),
                const SizedBox(height: AppSpacing.md),

                AppTextField(label: 'Password', controller: _passwordCtrl,
                    obscureText: true, textInputAction: TextInputAction.next,
                    prefixIcon: const Icon(Icons.lock_outline_rounded),
                    validator: (v) => v == null || v.isEmpty ? 'Password is required'
                        : v.length < 6 ? 'Password must be at least 6 characters' : null),
                const SizedBox(height: AppSpacing.md),

                AppTextField(label: 'Confirm Password', controller: _confirmPwdCtrl,
                    obscureText: true, textInputAction: TextInputAction.next,
                    prefixIcon: const Icon(Icons.lock_outline_rounded),
                    validator: (v) => v == null || v.isEmpty ? 'Please confirm the password'
                        : v != _passwordCtrl.text ? 'Passwords do not match' : null),
                const SizedBox(height: AppSpacing.lg),

                AppButton(label: 'Create Staff Account', onPressed: _isLoading ? null : _submitForm,
                    variant: AppButtonVariant.primary, expanded: true, loading: _isLoading,
                    leading: _isLoading ? null : const Icon(Icons.person_add_rounded, size: 18)),
                const SizedBox(height: AppSpacing.md),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
