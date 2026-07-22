import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:phia_farmer_survey/config/routes.dart';
import 'package:phia_farmer_survey/config/theme/v2_app_spacing.dart';
import 'package:phia_farmer_survey/core/widgets/app_snackbar.dart';
import 'package:phia_farmer_survey/providers/auth_provider.dart';
import 'package:phia_farmer_survey/screens/login/widgets/login_button.dart';
import 'package:phia_farmer_survey/services/sync_service.dart';
import 'package:phia_farmer_survey/utils/validators.dart';

class LoginForm extends StatefulWidget {
  const LoginForm({super.key});

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = context.read<AuthProvider>();
    final success = await authProvider.signIn(
      _emailController.text.trim(),
      _passwordController.text,
    );

    if (!mounted) return;

    if (success) {
      SyncService.instance.initialize(authProvider.currentUserId!);
      final route = authProvider.isAdmin
          ? AppRoutes.adminDashboard
          : AppRoutes.staffDashboard;
      Navigator.of(context).pushReplacementNamed(route);
    } else {
      AppSnackbar.show(context, authProvider.error ?? 'Sign-in failed',
          isError: true);
      authProvider.clearError();
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final theme = Theme.of(context);

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: _emailController,
            decoration: const InputDecoration(
              labelText: 'Email Address',
              prefixIcon: Icon(Icons.alternate_email_rounded),
            ),
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            validator: Validators.validateEmail,
          ),
          const SizedBox(height: V2AppSpacing.md),
          TextFormField(
            controller: _passwordController,
            decoration: const InputDecoration(
              labelText: 'Password',
              prefixIcon: Icon(Icons.lock_outline_rounded),
            ),
            obscureText: true,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _handleLogin(),
            validator: (v) => Validators.validateRequired(v, 'Password'),
          ),
          const SizedBox(height: V2AppSpacing.lg),
          LoginButton(
            isLoading: auth.isLoading,
            onPressed: _handleLogin,
          ),
          const SizedBox(height: V2AppSpacing.lg),
          Text(
            'Contact your administrator if you have trouble signing in.',
            style: theme.textTheme.bodySmall
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
