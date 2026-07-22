import 'package:flutter/material.dart';
import 'package:phia_farmer_survey/config/constants.dart';
import 'package:phia_farmer_survey/config/theme/v2_app_spacing.dart';

class V2GenderSelector extends FormField<String> {
  V2GenderSelector({
    super.key,
    required FormFieldSetter<String> onSaved,
    required FormFieldValidator<String> validator,
    String initialValue = '',
  }) : super(
          onSaved: onSaved,
          validator: validator,
          initialValue: initialValue,
          builder: (FormFieldState<String> state) {
            final theme = Theme.of(state.context);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Gender *', style: theme.textTheme.labelLarge),
                const SizedBox(height: V2AppSpacing.sm),
                Wrap(
                  spacing: V2AppSpacing.sm,
                  children: AppConstants.genderOptions.map((gender) {
                    final isSelected = state.value == gender;
                    return ChoiceChip(
                      label: Text(gender),
                      selected: isSelected,
                      onSelected: (bool selected) {
                        if (selected) {
                          state.didChange(gender);
                        }
                      },
                      selectedColor: theme.colorScheme.primaryContainer,
                      labelStyle: TextStyle(
                        color: isSelected
                            ? theme.colorScheme.onPrimaryContainer
                            : theme.colorScheme.onSurface,
                      ),
                    );
                  }).toList(),
                ),
                if (state.hasError)
                  Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(
                      state.errorText!,
                      style: TextStyle(color: theme.colorScheme.error),
                    ),
                  ),
              ],
            );
          },
        );
}
