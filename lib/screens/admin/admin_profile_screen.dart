import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:phia_farmer_survey/config/theme/app_radius.dart';
import 'package:phia_farmer_survey/config/theme/app_spacing.dart';
import 'package:phia_farmer_survey/config/theme/app_typography.dart';
import 'package:phia_farmer_survey/core/widgets/app_card.dart';
import 'package:phia_farmer_survey/core/widgets/app_snackbar.dart';
import 'package:phia_farmer_survey/providers/auth_provider.dart';
import 'package:phia_farmer_survey/services/auth_service.dart';
import 'package:phia_farmer_survey/utils/formatters.dart';

class AdminProfileScreen extends StatelessWidget {
  const AdminProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.currentUser;
    final theme = Theme.of(context);

    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Profile')),
        body: const Center(child: Text('Not signed in')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Admin Profile')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          Center(child: Column(children: [
            Container(
              width: 80, height: 80,
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer,
                borderRadius: AppRadius.fullRadius,
              ),
              child: const Icon(Icons.admin_panel_settings, size: 40),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(user.displayName, style: theme.textTheme.titleLarge?.copyWith(fontWeight: AppTypography.bold)),
            const SizedBox(height: AppSpacing.xxs),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withValues(alpha: 0.1),
                borderRadius: AppRadius.fullRadius,
              ),
              child: Text('ADMIN', style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.primary, fontWeight: FontWeight.w700)),
            ),
          ])),
          const SizedBox(height: AppSpacing.lg),
          AppCard(variant: AppCardVariant.filled, child: Column(children: [
            _Tile(Icons.email_outlined, 'Email', user.email),
            const Divider(height: 1),
            _Tile(Icons.phone_outlined, 'Phone', user.phoneNumber ?? 'Not set'),
            const Divider(height: 1),
            _Tile(Icons.login_rounded, 'Last Login',
                user.lastLoginAt != null ? AppFormatters.formatDateTime(user.lastLoginAt!) : 'N/A'),
            const Divider(height: 1),
            _Tile(Icons.calendar_today_outlined, 'Account Created', AppFormatters.formatDate(user.createdAt)),
          ])),
          const SizedBox(height: AppSpacing.md),
          AppCard(
            child: ListTile(
              leading: const Icon(Icons.lock_outlined),
              title: const Text('Change Password'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _showPasswordDialog(context),
            ),
          ),
        ],
      ),
    );
  }

  void _showPasswordDialog(BuildContext context) {
    final currentCtrl = TextEditingController();
    final newCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => _AdminPasswordDialog(
        currentCtrl: currentCtrl,
        newCtrl: newCtrl,
        confirmCtrl: confirmCtrl,
      ),
    );
  }
}

/// Password change dialog with loading guard.
class _AdminPasswordDialog extends StatefulWidget {
  final TextEditingController currentCtrl;
  final TextEditingController newCtrl;
  final TextEditingController confirmCtrl;

  const _AdminPasswordDialog({
    required this.currentCtrl,
    required this.newCtrl,
    required this.confirmCtrl,
  });

  @override
  State<_AdminPasswordDialog> createState() => _AdminPasswordDialogState();
}

class _AdminPasswordDialogState extends State<_AdminPasswordDialog> {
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

    if (widget.newCtrl.text != widget.confirmCtrl.text) {
      AppSnackbar.warning(context, 'Passwords do not match');
      return;
    }

    setState(() => _isChanging = true);

    try {
      await AuthService.instance.changePassword(
        widget.currentCtrl.text,
        widget.newCtrl.text,
      );
      if (mounted) {
        AppSnackbar.success(context, 'Password changed');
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
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: widget.currentCtrl, obscureText: true,
            decoration: const InputDecoration(labelText: 'Current Password')),
        const SizedBox(height: AppSpacing.sm),
        TextField(controller: widget.newCtrl, obscureText: true,
            decoration: const InputDecoration(labelText: 'New Password')),
        const SizedBox(height: AppSpacing.sm),
        TextField(controller: widget.confirmCtrl, obscureText: true,
            decoration: const InputDecoration(labelText: 'Confirm New Password')),
      ]),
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

class _Tile extends StatelessWidget {
  final IconData icon; final String title; final String value;
  const _Tile(this.icon, this.title, this.value);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      leading: Icon(icon, color: theme.colorScheme.primary),
      title: Text(title, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
      subtitle: Text(value, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: AppTypography.medium)),
    );
  }
}
