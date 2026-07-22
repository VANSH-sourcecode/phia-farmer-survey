import 'package:flutter/material.dart';
import 'package:phia_farmer_survey/config/theme/v2_app_animations.dart';
import 'package:phia_farmer_survey/config/theme/v2_app_colors.dart';
import 'package:phia_farmer_survey/config/theme/v2_app_spacing.dart';
import 'package:phia_farmer_survey/core/widgets/animated_entry.dart';
import 'package:phia_farmer_survey/screens/login/widgets/login_form.dart';
import 'package:phia_farmer_survey/screens/login/widgets/login_header.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: isDarkMode
              ? V2AppColors.darkBackgroundGradient
              : V2AppColors.lightBackgroundGradient,
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: V2AppSpacing.horizXl,
              child: AnimatedEntry(
                duration: V2AppAnimations.slow,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const LoginHeader(),
                    const SizedBox(height: V2AppSpacing.xl),
                    const LoginForm(),
                    const SizedBox(height: V2AppSpacing.xxl),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
