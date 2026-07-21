import 'package:flutter/material.dart';
import 'package:phia_farmer_survey/config/theme/app_theme.dart';
import 'package:phia_farmer_survey/core/widgets/app_button.dart';
import 'package:phia_farmer_survey/core/widgets/app_card.dart';
import 'package:phia_farmer_survey/core/widgets/app_text_field.dart';
import 'package:phia_farmer_survey/core/widgets/section_header.dart';
import 'package:phia_farmer_survey/providers/auth_provider.dart';
import 'package:phia_farmer_survey/providers/connectivity_provider.dart';
import 'package:phia_farmer_survey/providers/survey_provider.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(const PhiaApp());
}

class PhiaApp extends StatelessWidget {
  const PhiaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => SurveyProvider()),
        ChangeNotifierProvider(create: (_) => ConnectivityProvider()),
      ],
      child: MaterialApp(
        title: 'PHIA Farmer Survey',
        theme: AppTheme.lightTheme,
        home: const ComponentShowcase(),
      ),
    );
  }
}

class ComponentShowcase extends StatelessWidget {
  const ComponentShowcase({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Component Showcase')),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          const SectionHeader(title: 'Buttons'),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              AppButton(
                label: 'Primary',
                onPressed: () {},
              ),
              AppButton(
                label: 'Secondary',
                onPressed: () {},
                variant: AppButtonVariant.secondary,
              ),
              AppButton(
                label: 'Outlined',
                onPressed: () {},
                variant: AppButtonVariant.outlined,
              ),
            ],
          ),
          const SizedBox(height: 24),
          const SectionHeader(title: 'Cards'),
          const SizedBox(height: 8),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Card Title',
                    style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 8),
                const Text(
                    'This is the content of the card. It can hold any widget.'),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const SectionHeader(title: 'Text Fields'),
          const SizedBox(height: 8),
          const AppTextField(
            label: 'Username',
            hint: 'Enter your username',
          ),
          const SizedBox(height: 16),
          const AppTextField(
            label: 'Password',
            hint: 'Enter your password',
            obscureText: true,
          ),
        ],
      ),
    );
  }
}
