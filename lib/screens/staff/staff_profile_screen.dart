import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:phia_farmer_survey/providers/auth_provider.dart';
import 'package:phia_farmer_survey/config/theme/app_spacing.dart';
import 'package:phia_farmer_survey/config/theme/app_typography.dart';
import 'package:phia_farmer_survey/core/widgets/app_card.dart';
import 'package:phia_farmer_survey/core/widgets/app_snackbar.dart';
import 'package:phia_farmer_survey/services/auth_service.dart';
import 'package:phia_farmer_survey/utils/formatters.dart';

/// Staff profile screen with account info and password change.
class StaffProfileScreen extends StatelessWidget {
  const StaffProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.currentUser;
    final theme = Theme.of(context);

    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Profile')),
        body: Semantics(
          label: 'Not signed in',
          child: const Center(child: Text('Not signed in')),
        ),
      );
    }

    final initial = user.displayName.isNotEmpty
        ? user.displayName[0].toUpperCase()
        : 'S';

    return Scaffold(
      appBar: AppBar(title: const Text('My Profile')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          // ── Profile header ─────────────────────────────────────────────
          Center(
            child: Semantics(
              label: 'Profile picture for ${user.displayName}',
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundColor:
                        theme.colorScheme.primary.withValues(alpha: 0.1),
                    child: Text(
                      initial,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: AppTypography.bold,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    user.displayName,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: AppTypography.bold,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  Chip(
                    label: Text(
                      user.role.toUpperCase(),
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: AppTypography.semiBold,
                      ),
                    ),
                    backgroundColor:
                        theme.colorScheme.primary.withValues(alpha: 0.1),
                    side: BorderSide(
                      color: theme.colorScheme.primary.withValues(alpha: 0.3),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          // ── Details ────────────────────────────────────────────────────
          AppCard(
            variant: AppCardVariant.filled,
            child: Column(
              children: [
                _ProfileTile(
                  icon: Icons.email_outlined,
                  title: 'Email',
                  value: user.email,
                ),
                const Divider(height: 1),
                _ProfileTile(
                  icon: Icons.phone_outlined,
                  title: 'Phone',
                  value: user.phoneNumber ?? 'Not set',
                ),
                const Divider(height: 1),
                _ProfileTile(
                  icon: Icons.login_rounded,
                  title: 'Last Login',
                  value: user.lastLoginAt != null
                      ? AppFormatters.formatDateTime(user.lastLoginAt!)
                      : 'N/A',
                ),
                const Divider(height: 1),
                _ProfileTile(
                  icon: Icons.calendar_today_outlined,
                  title: 'Account Created',
                  value: AppFormatters.formatDate(user.createdAt),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          // ── Actions ────────────────────────────────────────────────────
          AppCard(
            child: ListTile(
              leading: const Icon(Icons.lock_outlined),
              title: const Text('Change Password'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _showChangePasswordDialog(context),
            ),
          ),
        ],
      ),
    );
  }

  void _showChangePasswordDialog(BuildContext context) {
    final currentCtrl = TextEditingController();
    final newCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => _PasswordDialog(
        currentCtrl: currentCtrl,
        newCtrl: newCtrl,
        confirmCtrl: confirmCtrl,
      ),
    );
  }
}

/// Password change dialog with loading guard against double-submit.
class _PasswordDialog extends StatefulWidget {
  final TextEditingController currentCtrl;
  final TextEditingController newCtrl;
  final TextEditingController confirmCtrl;

  const _PasswordDialog({
    required this.currentCtrl,
    required this.newCtrl,
    required this.confirmCtrl,
  });

  @override
  State<_PasswordDialog> createState() => _PasswordDialogState();
}

class _PasswordDialogState extends State<_PasswordDialog> {
  bool _isChanging = false;

  @override
  void dispose() {
    widget.currentCtrl.dispose();
    widget.newCtrl.dispose();
    widget.confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleChange() async {
    if (_isChanging) return;

    final newText = widget.newCtrl.text;
    final confirmText = widget.confirmCtrl.text;

    if (newText != confirmText) {
      AppSnackbar.warning(context, 'Passwords do not match');
      return;
    }
    if (newText.length < 6) {
      AppSnackbar.warning(
          context, 'Password must be at least 6 characters');
      return;
    }

    setState(() => _isChanging = true);

    try {
      await AuthService.instance.changePassword(
        widget.currentCtrl.text,
        newText,
      );
      if (mounted) {
        AppSnackbar.success(context, 'Password changed successfully');
        Navigator.pop(context);
      }
    } catch (e) {
      setState(() => _isChanging = false);
      if (mounted) {
        AppSnackbar.error(context, e.toString());
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Change Password'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: widget.currentCtrl,
            obscureText: true,
            decoration: const InputDecoration(labelText: 'Current Password'),
          ),
          const SizedBox(height: AppSpacing.sm),
          TextField(
            controller: widget.newCtrl,
            obscureText: true,
            decoration: const InputDecoration(labelText: 'New Password'),
          ),
          const SizedBox(height: AppSpacing.sm),
          TextField(
            controller: widget.confirmCtrl,
            obscureText: true,
            decoration: const InputDecoration(labelText: 'Confirm New Password'),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: _isChanging ? null : () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _handleChange,
          child: _isChanging
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Change'),
        ),
      ],
    );
  }
}

/// A profile information row with icon, title, and value.
class _ProfileTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _ProfileTile({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      leading: Icon(icon, color: theme.colorScheme.primary),
      title: Text(title,
          style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant)),
      subtitle: Text(value,
          style: theme.textTheme.bodyMedium
              ?.copyWith(fontWeight: AppTypography.medium)),
    );
  }
}
