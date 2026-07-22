import 'package:flutter/material.dart';
import 'package:phia_farmer_survey/config/theme/v2_app_animations.dart';
import 'package:phia_farmer_survey/config/theme/v2_app_colors.dart';
import 'package:phia_farmer_survey/config/theme/v2_app_elevation.dart';
import 'package:phia_farmer_survey/config/theme/v2_app_radius.dart';
import 'package:phia_farmer_survey/config/theme/v2_app_spacing.dart';

class LoginHeader extends StatefulWidget {
  const LoginHeader({super.key});

  @override
  State<LoginHeader> createState() => _LoginHeaderState();
}

class _LoginHeaderState extends State<LoginHeader>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: V2AppAnimations.slow,
    );
    _scaleAnimation =
        CurvedAnimation(parent: _controller, curve: Curves.elasticOut);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    return Column(
      children: [
        ScaleTransition(
          scale: _scaleAnimation,
          child: Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isDarkMode
                    ? [V2AppColors.darkPrimary, V2AppColors.darkPrimary.withValues(alpha: 0.7)]
                    : [V2AppColors.lightPrimary, V2AppColors.lightPrimaryContainer],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: V2AppRadius.allXxl,
              boxShadow: isDarkMode ? V2AppElevation.darkMedium : V2AppElevation.medium,
            ),
            child: const Center(
              child: Text(
                'P',
                style: TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  fontFamily: 'PlusJakartaSans'
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: V2AppSpacing.lg),
        Text(
          'Welcome Back',
          style: theme.textTheme.headlineMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: V2AppSpacing.sm),
        Text(
          'Sign in to your PHIA Foundation account',
          style: theme.textTheme.bodyLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
