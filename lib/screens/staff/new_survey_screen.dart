import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:phia_farmer_survey/config/constants.dart';
import 'package:phia_farmer_survey/config/theme/app_colors.dart';
import 'package:phia_farmer_survey/config/theme/app_radius.dart';
import 'package:phia_farmer_survey/config/theme/app_spacing.dart';
import 'package:phia_farmer_survey/config/theme/app_typography.dart';
import 'package:phia_farmer_survey/core/widgets/app_button.dart';
import 'package:phia_farmer_survey/core/widgets/app_card.dart';
import 'package:phia_farmer_survey/core/widgets/app_snackbar.dart';
import 'package:phia_farmer_survey/core/widgets/app_text_field.dart';
import 'package:phia_farmer_survey/core/widgets/confirmation_dialog.dart';
import 'package:phia_farmer_survey/core/widgets/status_badge.dart';
import 'package:phia_farmer_survey/models/survey_model.dart';
import 'package:phia_farmer_survey/providers/auth_provider.dart';
import 'package:phia_farmer_survey/providers/survey_provider.dart';
import 'package:phia_farmer_survey/services/gps_service.dart';
import 'package:phia_farmer_survey/services/photo_service.dart';
import 'package:phia_farmer_survey/utils/uuid_generator.dart';
import 'package:phia_farmer_survey/utils/validators.dart';
import 'package:phia_farmer_survey/widgets/loading_overlay.dart';

/// Premium survey form with Terra design language.
///
/// Supports both creating new surveys and editing existing drafts.
/// Captures farmer info, land data, GPS coordinates, and photos.
class NewSurveyScreen extends StatefulWidget {
  final String? surveyId;

  const NewSurveyScreen({super.key, this.surveyId});

  bool get isEditing => surveyId != null;

  @override
  State<NewSurveyScreen> createState() => _NewSurveyScreenState();
}

class _NewSurveyScreenState extends State<NewSurveyScreen> {
  final _formKey = GlobalKey<FormState>();

  final _farmerNameCtrl = TextEditingController();
  final _fatherNameCtrl = TextEditingController();
  final _mobileCtrl = TextEditingController();
  final _aadhaarCtrl = TextEditingController();
  final _villageCtrl = TextEditingController();
  final _panchayatCtrl = TextEditingController();
  final _landAreaCtrl = TextEditingController();
  final _primaryCropCtrl = TextEditingController();
  final _remarksCtrl = TextEditingController();

  final _farmerNameFocus = FocusNode();
  final _fatherNameFocus = FocusNode();
  final _mobileFocus = FocusNode();
  final _aadhaarFocus = FocusNode();
  final _villageFocus = FocusNode();
  final _panchayatFocus = FocusNode();
  final _landAreaFocus = FocusNode();
  final _primaryCropFocus = FocusNode();
  final _remarksFocus = FocusNode();

  // ── Mutable submission fields (set by isolated widget callbacks) ───
  // These are plain fields, NOT state — they never trigger parent rebuilds.
  // They are read only inside _buildSurvey / _saveDraft / _submitSurvey.
  String _gender = '';
  String _block = AppConstants.blockOptions.first;
  String _landUnit = AppConstants.landUnitOptions.first;
  double? _latitude;
  double? _longitude;
  double? _gpsAccuracy;
  bool _gpsAccurate = false;
  String? _photoPath;

  /// Incremented on edit-load to force isolated widgets to re-initialize.
  int _loadKey = 0;

  // ── Reactive state (triggers parent rebuild) ───────────────────────
  bool _isLoading = false;
  String _surveyId = '';
  SurveyModel? _existingSurvey;

  @override
  void initState() {
    super.initState();
    _surveyId = widget.surveyId ?? UuidGenerator.generate();
    if (widget.isEditing) _loadExistingSurvey();
  }

  @override
  void dispose() {
    _farmerNameCtrl.dispose();
    _fatherNameCtrl.dispose();
    _mobileCtrl.dispose();
    _aadhaarCtrl.dispose();
    _villageCtrl.dispose();
    _panchayatCtrl.dispose();
    _landAreaCtrl.dispose();
    _primaryCropCtrl.dispose();
    _remarksCtrl.dispose();
    _farmerNameFocus.dispose();
    _fatherNameFocus.dispose();
    _mobileFocus.dispose();
    _aadhaarFocus.dispose();
    _villageFocus.dispose();
    _panchayatFocus.dispose();
    _landAreaFocus.dispose();
    _primaryCropFocus.dispose();
    _remarksFocus.dispose();
    super.dispose();
  }

  Future<void> _loadExistingSurvey() async {
    setState(() => _isLoading = true);
    final survey =
        await context.read<SurveyProvider>().getSurveyById(widget.surveyId!);
    if (survey != null && mounted) {
      _existingSurvey = survey;
      _farmerNameCtrl.text = survey.farmerName;
      _fatherNameCtrl.text = survey.fatherName ?? '';
      _mobileCtrl.text = survey.mobileNumber;
      _aadhaarCtrl.text = survey.aadhaarNumber ?? '';
      _villageCtrl.text = survey.village;
      _panchayatCtrl.text = survey.panchayat;
      _landAreaCtrl.text = survey.landArea.toString();
      _primaryCropCtrl.text = survey.primaryCrop;
      _remarksCtrl.text = survey.remarks ?? '';
      _gender = survey.gender;
      _block = survey.block;
      _landUnit = survey.landUnit;
      _latitude = survey.latitude;
      _longitude = survey.longitude;
      _photoPath = survey.photoLocalPath;
      _loadKey++;
    }
    if (mounted) setState(() => _isLoading = false);
  }

  SurveyModel _buildSurvey(String status) {
    final auth = context.read<AuthProvider>();
    final now = DateTime.now();
    return SurveyModel(
      surveyId: _surveyId,
      farmerName: _farmerNameCtrl.text.trim(),
      fatherName: _fatherNameCtrl.text.trim().isEmpty
          ? null
          : _fatherNameCtrl.text.trim(),
      gender: _gender,
      mobileNumber: _mobileCtrl.text.trim(),
      aadhaarNumber:
          _aadhaarCtrl.text.trim().isEmpty ? null : _aadhaarCtrl.text.trim(),
      village: _villageCtrl.text.trim(),
      panchayat: _panchayatCtrl.text.trim(),
      block: _block,
      landArea: double.tryParse(_landAreaCtrl.text.trim()) ?? 0.0,
      landUnit: _landUnit,
      primaryCrop: _primaryCropCtrl.text.trim(),
      latitude: _latitude,
      longitude: _longitude,
      photoLocalPath: _photoPath,
      remarks:
          _remarksCtrl.text.trim().isEmpty ? null : _remarksCtrl.text.trim(),
      status: status,
      syncStatus: status == 'submitted' ? 'pending' : 'local',
      createdBy: auth.currentUserId ?? '',
      createdByName: auth.displayName,
      createdByEmail: auth.currentUser?.email ?? '',
      createdByRole: auth.currentUser?.role ?? 'staff',
      createdAt: _existingSurvey?.createdAt ?? now,
      updatedAt: now,
      submittedAt: status == 'submitted' ? now : null,
    );
  }

  Future<void> _saveDraft() async {
    FocusManager.instance.primaryFocus?.unfocus();
    if (_farmerNameCtrl.text.trim().isEmpty) {
      AppSnackbar.warning(
          context, 'Please enter at least the farmer name to save a draft');
      return;
    }
    final landAreaText = _landAreaCtrl.text.trim();
    if (landAreaText.isNotEmpty && double.tryParse(landAreaText) == null) {
      AppSnackbar.warning(context, 'Please enter a valid number for land area');
      return;
    }
    setState(() => _isLoading = true);
    final survey = _buildSurvey('draft');
    final provider = context.read<SurveyProvider>();
    final success = widget.isEditing
        ? await provider.updateSurvey(survey)
        : await provider.saveDraft(survey);
    setState(() => _isLoading = false);
    if (success && mounted) {
      AppSnackbar.success(context, 'Draft saved successfully');
      Navigator.pop(context);
    }
  }

  Future<void> _submitSurvey() async {
    if (!_formKey.currentState!.validate()) {
      AppSnackbar.warning(context, 'Please fill in all required fields');
      return;
    }
    final duplicates = await context.read<SurveyProvider>().checkDuplicates(
          _mobileCtrl.text.trim(),
          aadhaarNumber: _aadhaarCtrl.text.trim(),
          farmerName: _farmerNameCtrl.text.trim(),
          village: _villageCtrl.text.trim(),
          excludeSurveyId: widget.isEditing ? _surveyId : null,
        );
    if (duplicates.isNotEmpty && mounted) {
      final proceed = await AppDialog.show(
        context: context,
        title: 'Possible Duplicate',
        description:
            'A farmer with similar details already exists (${duplicates.length} match${duplicates.length > 1 ? "es" : ""} found). Continue anyway?',
        confirmLabel: 'Continue',
        cancelLabel: 'Review',
        variant: DialogVariant.warning,
        icon: Icons.warning_rounded,
      );
      if (proceed != true) return;
    }
    setState(() => _isLoading = true);
    if (!mounted) return;
    final survey = _buildSurvey('submitted');
    final provider = context.read<SurveyProvider>();
    final success = widget.isEditing
        ? await provider.updateSurvey(survey)
        : await provider.saveDraft(survey);
    if (success) await provider.submitSurvey(survey.surveyId);
    setState(() => _isLoading = false);
    if (success && mounted) {
      AppSnackbar.success(context, 'Survey submitted successfully');
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return LoadingOverlay(
      isLoading: _isLoading,
      message: 'Processing...',
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.isEditing ? 'Edit Draft' : 'New Survey'),
          actions: [
            TextButton(
              onPressed: _saveDraft,
              child: const Text('Save Draft'),
            ),
          ],
        ),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md, AppSpacing.lg, AppSpacing.md, AppSpacing.xxxl,
            ),
            children: [
              // SECTION: Farmer Information
              const _SectionDivider(title: 'Farmer Information'),
              const SizedBox(height: AppSpacing.lg),

              AppTextField(
                label: 'Farmer Name *',
                controller: _farmerNameCtrl,
                focusNode: _farmerNameFocus,
                textInputAction: TextInputAction.next,
                validator: (v) => Validators.validateName(v, 'Farmer Name'),
                textCapitalization: TextCapitalization.words,
                prefixIcon: const Icon(Icons.person_outline),
                onSubmitted: (_) => _fatherNameFocus.requestFocus(),
              ),
              const SizedBox(height: AppSpacing.md),

              AppTextField(
                label: "Father's Name",
                controller: _fatherNameCtrl,
                focusNode: _fatherNameFocus,
                textInputAction: TextInputAction.next,
                textCapitalization: TextCapitalization.words,
                prefixIcon: const Icon(Icons.person_outline),
                onSubmitted: (_) => _mobileFocus.requestFocus(),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Gender — isolated widget, self-manages state
              _GenderSelector(
                key: ValueKey('gender_$_loadKey'),
                initialValue: _gender,
                onChanged: (v) => _gender = v,
              ),
              const SizedBox(height: AppSpacing.lg),

              AppTextField(
                label: 'Mobile Number *',
                controller: _mobileCtrl,
                focusNode: _mobileFocus,
                textInputAction: TextInputAction.next,
                keyboardType: TextInputType.phone,
                maxLength: 10,
                prefixIcon: const Icon(Icons.phone_outlined),
                validator: Validators.validateMobileNumber,
                onSubmitted: (_) => _aadhaarFocus.requestFocus(),
              ),
              const SizedBox(height: AppSpacing.md),

              AppTextField(
                label: 'Aadhaar Number',
                controller: _aadhaarCtrl,
                focusNode: _aadhaarFocus,
                textInputAction: TextInputAction.next,
                keyboardType: TextInputType.number,
                maxLength: 12,
                prefixIcon: const Icon(Icons.credit_card_outlined),
                validator: Validators.validateAadhaar,
                onSubmitted: (_) => _villageFocus.requestFocus(),
              ),
              const SizedBox(height: AppSpacing.lg),

              // SECTION: Location
              const _SectionDivider(title: 'Location Details'),
              const SizedBox(height: AppSpacing.lg),

              AppTextField(
                label: 'Village *',
                controller: _villageCtrl,
                focusNode: _villageFocus,
                textInputAction: TextInputAction.next,
                textCapitalization: TextCapitalization.words,
                prefixIcon: const Icon(Icons.home_outlined),
                validator: (v) => Validators.validateRequired(v, 'Village'),
                onSubmitted: (_) => _panchayatFocus.requestFocus(),
              ),
              const SizedBox(height: AppSpacing.md),

              AppTextField(
                label: 'Panchayat *',
                controller: _panchayatCtrl,
                focusNode: _panchayatFocus,
                textInputAction: TextInputAction.next,
                textCapitalization: TextCapitalization.words,
                prefixIcon: const Icon(Icons.account_balance_outlined),
                validator: (v) => Validators.validateRequired(v, 'Panchayat'),
                onSubmitted: (_) => _landAreaFocus.requestFocus(),
              ),
              const SizedBox(height: AppSpacing.md),

              // Block — isolated widget, self-manages state
              _BlockSelector(
                key: ValueKey('block_$_loadKey'),
                initialValue: _block,
                onChanged: (v) => _block = v,
                validator: (v) =>
                    v == null ? 'Please select a block' : null,
              ),
              const SizedBox(height: AppSpacing.md),

              const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _ReadOnlyField(
                      label: 'District',
                      value: AppConstants.defaultDistrict,
                      icon: Icons.location_city_outlined,
                    ),
                  ),
                  SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: _ReadOnlyField(
                      label: 'State',
                      value: AppConstants.defaultState,
                      icon: Icons.flag_outlined,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xxl),

              // SECTION: Land Information
              const _SectionDivider(title: 'Land Information'),
              const SizedBox(height: AppSpacing.lg),

              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 2,
                    child: AppTextField(
                      label: 'Land Area *',
                      controller: _landAreaCtrl,
                      focusNode: _landAreaFocus,
                      textInputAction: TextInputAction.next,
                      keyboardType: const TextInputType.numberWithOptions(
                          decimal: true),
                      prefixIcon: const Icon(Icons.straighten_outlined),
                      validator: Validators.validateLandArea,
                      onSubmitted: (_) => _primaryCropFocus.requestFocus(),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    // Land Unit — isolated widget, self-manages state
                    child: _LandUnitSelector(
                      key: ValueKey('landUnit_$_loadKey'),
                      initialValue: _landUnit,
                      onChanged: (v) => _landUnit = v,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),

              AppTextField(
                label: 'Primary Crop *',
                controller: _primaryCropCtrl,
                focusNode: _primaryCropFocus,
                textInputAction: TextInputAction.next,
                textCapitalization: TextCapitalization.words,
                prefixIcon: const Icon(Icons.grass),
                validator: (v) =>
                    Validators.validateRequired(v, 'Primary Crop'),
                onSubmitted: (_) => _remarksFocus.requestFocus(),
              ),
              const SizedBox(height: AppSpacing.lg),

              // SECTION: GPS — isolated widget, self-manages state
              const _SectionDivider(title: 'GPS Location'),
              const SizedBox(height: AppSpacing.lg),

              _GpsSection(
                key: ValueKey('gps_$_loadKey'),
                initialLatitude: _latitude,
                initialLongitude: _longitude,
                initialAccuracy: _gpsAccuracy,
                initialAccurate: _gpsAccurate,
                onChanged: (lat, lng, accuracy, accurate) {
                  _latitude = lat;
                  _longitude = lng;
                  _gpsAccuracy = accuracy;
                  _gpsAccurate = accurate;
                },
              ),
              const SizedBox(height: AppSpacing.lg),

              // SECTION: Photo — isolated widget, self-manages state
              const _SectionDivider(title: 'Farmer Photo'),
              const SizedBox(height: AppSpacing.lg),

              _PhotoSection(
                key: ValueKey('photo_$_loadKey'),
                initialPath: _photoPath,
                surveyId: _surveyId,
                onChanged: (p) => _photoPath = p,
              ),
              const SizedBox(height: AppSpacing.xxl),

              // SECTION: Remarks
              const _SectionDivider(title: 'Remarks'),
              const SizedBox(height: AppSpacing.lg),

              AppTextField(
                label: 'Additional Remarks',
                controller: _remarksCtrl,
                focusNode: _remarksFocus,
                textInputAction: TextInputAction.done,
                maxLines: 3,
                textCapitalization: TextCapitalization.sentences,
              ),
              const SizedBox(height: AppSpacing.lg),

              // BUTTONS
              AppButton(
                label: 'Submit Survey',
                onPressed: _isLoading ? null : _submitSurvey,
                variant: AppButtonVariant.primary,
                expanded: true,
                loading: _isLoading,
                leading: _isLoading
                    ? null
                    : const Icon(Icons.send_rounded, size: 18),
              ),
              const SizedBox(height: AppSpacing.xxl),
            ],
          ),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// Isolated sub-widgets — each manages its own state so the parent never
// rebuilds for local interactions (gender tap, dropdown change, GPS, photo).
// ═══════════════════════════════════════════════════════════════════════════

/// Gender selector — self-manages [FormField] and selection state.
class _GenderSelector extends StatefulWidget {
  final String initialValue;
  final ValueChanged<String> onChanged;

  const _GenderSelector({
    super.key,
    required this.initialValue,
    required this.onChanged,
  });

  @override
  State<_GenderSelector> createState() => _GenderSelectorState();
}

class _GenderSelectorState extends State<_GenderSelector> {
  late String _selected;

  @override
  void initState() {
    super.initState();
    _selected = widget.initialValue;
  }

  @override
  void didUpdateWidget(_GenderSelector old) {
    super.didUpdateWidget(old);
    if (widget.initialValue != old.initialValue) {
      _selected = widget.initialValue;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      variant: AppCardVariant.filled,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md, AppSpacing.sm, AppSpacing.md, AppSpacing.md,
      ),
      child: FormField<String>(
        initialValue: _selected,
        builder: (state) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Gender *',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: state.hasError
                      ? theme.colorScheme.error
                      : theme.colorScheme.onSurfaceVariant,
                )),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xxs,
              children: AppConstants.genderOptions.map((g) {
                return ChoiceChip(
                  label: Text(g),
                  selected: _selected == g,
                  onSelected: (sel) {
                    setState(() => _selected = sel ? g : '');
                    widget.onChanged(_selected);
                    state.didChange(_selected);
                  },
                  selectedColor: theme.colorScheme.primaryContainer,
                );
              }).toList(),
            ),
            if (state.hasError)
              Padding(
                padding: const EdgeInsets.only(top: 4, left: 12),
                child: Text(state.errorText ?? '',
                    style: theme.textTheme.bodySmall
                        ?.copyWith(color: theme.colorScheme.error)),
              ),
          ],
        ),
        validator: (v) =>
            v == null || v.isEmpty ? 'Please select a gender' : null,
      ),
    );
  }
}

/// Block dropdown — self-manages selection state.
class _BlockSelector extends StatefulWidget {
  final String initialValue;
  final ValueChanged<String> onChanged;
  final FormFieldValidator<String>? validator;

  const _BlockSelector({
    super.key,
    required this.initialValue,
    required this.onChanged,
    this.validator,
  });

  @override
  State<_BlockSelector> createState() => _BlockSelectorState();
}

class _BlockSelectorState extends State<_BlockSelector> {
  late String _value;

  @override
  void initState() {
    super.initState();
    _value = widget.initialValue;
  }

  @override
  void didUpdateWidget(_BlockSelector old) {
    super.didUpdateWidget(old);
    if (widget.initialValue != old.initialValue) {
      _value = widget.initialValue;
    }
  }

  @override
  Widget build(BuildContext context) {
    return _DropdownField(
      label: 'Block *',
      value: _value,
      prefixIcon: Icons.map_outlined,
      items: AppConstants.blockOptions,
      onChanged: (v) {
        setState(() => _value = v);
        widget.onChanged(v);
      },
      validator: widget.validator,
    );
  }
}

/// Land Unit dropdown — self-manages selection state.
class _LandUnitSelector extends StatefulWidget {
  final String initialValue;
  final ValueChanged<String> onChanged;

  const _LandUnitSelector({
    super.key,
    required this.initialValue,
    required this.onChanged,
  });

  @override
  State<_LandUnitSelector> createState() => _LandUnitSelectorState();
}

class _LandUnitSelectorState extends State<_LandUnitSelector> {
  late String _value;

  @override
  void initState() {
    super.initState();
    _value = widget.initialValue;
  }

  @override
  void didUpdateWidget(_LandUnitSelector old) {
    super.didUpdateWidget(old);
    if (widget.initialValue != old.initialValue) {
      _value = widget.initialValue;
    }
  }

  @override
  Widget build(BuildContext context) {
    return _DropdownField(
      label: 'Unit *',
      value: _value,
      prefixIcon: Icons.straighten_outlined,
      items: AppConstants.landUnitOptions,
      onChanged: (v) {
        setState(() => _value = v);
        widget.onChanged(v);
      },
    );
  }
}

/// GPS capture card — self-manages GPS state and service.
class _GpsSection extends StatefulWidget {
  final double? initialLatitude;
  final double? initialLongitude;
  final double? initialAccuracy;
  final bool initialAccurate;
  final _GpsCallback onChanged;

  const _GpsSection({
    super.key,
    required this.initialLatitude,
    required this.initialLongitude,
    required this.initialAccuracy,
    required this.initialAccurate,
    required this.onChanged,
  });

  @override
  State<_GpsSection> createState() => _GpsSectionState();
}

typedef _GpsCallback = void Function(
    double? lat, double? lng, double? accuracy, bool accurate);

class _GpsSectionState extends State<_GpsSection> {
  final _gpsService = GpsService();
  double? _latitude;
  double? _longitude;
  double? _gpsAccuracy;
  bool _gpsAccurate = false;
  bool _isCaptureGps = false;

  @override
  void initState() {
    super.initState();
    _latitude = widget.initialLatitude;
    _longitude = widget.initialLongitude;
    _gpsAccuracy = widget.initialAccuracy;
    _gpsAccurate = widget.initialAccurate;
  }

  @override
  void didUpdateWidget(_GpsSection old) {
    super.didUpdateWidget(old);
    if (widget.initialLatitude != old.initialLatitude) {
      _latitude = widget.initialLatitude;
      _longitude = widget.initialLongitude;
      _gpsAccuracy = widget.initialAccuracy;
      _gpsAccurate = widget.initialAccurate;
    }
  }

  Future<void> _captureGps() async {
    setState(() => _isCaptureGps = true);
    try {
      final location = await _gpsService.captureLocation();
      setState(() {
        _latitude = location.latitude;
        _longitude = location.longitude;
        _gpsAccuracy = location.accuracyMeters;
        _gpsAccurate = location.isAccurate;
      });
      widget.onChanged(
          _latitude, _longitude, _gpsAccuracy, _gpsAccurate);
      if (mounted) {
        AppSnackbar.success(
          context,
          _gpsAccurate
              ? 'GPS captured (${_gpsAccuracy!.toStringAsFixed(1)}m accuracy)'
              : 'GPS captured with low accuracy (${_gpsAccuracy!.toStringAsFixed(1)}m)',
        );
      }
    } catch (e) {
      if (mounted) AppSnackbar.error(context, e.toString());
    }
    setState(() => _isCaptureGps = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasCoordinates = _latitude != null && _longitude != null;

    return AppCard(
      variant: AppCardVariant.outlined,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        children: [
          if (hasCoordinates) ...[
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(AppSpacing.xs),
                  decoration: BoxDecoration(
                    color: (_gpsAccurate
                            ? AppColors.syncedColor
                            : AppColors.warning)
                        .withValues(alpha: 0.12),
                    borderRadius: AppRadius.smRadius,
                  ),
                  child: Icon(
                    _gpsAccurate
                        ? Icons.gps_fixed
                        : Icons.gps_not_fixed,
                    color: _gpsAccurate
                        ? AppColors.syncedColor
                        : AppColors.warning,
                    size: 24,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${_latitude!.toStringAsFixed(6)}, ${_longitude!.toStringAsFixed(6)}',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: AppTypography.medium,
                          letterSpacing: 0.15,
                        ),
                      ),
                      const SizedBox(height: 2),
                      if (_gpsAccuracy != null)
                        Text(
                          'Accuracy: ${_gpsAccuracy!.toStringAsFixed(1)}m',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                StatusBadge(
                  variant: _gpsAccurate
                      ? BadgeVariant.success
                      : BadgeVariant.warning,
                  label: _gpsAccurate ? 'Accurate' : 'Low',
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            const Divider(height: 1),
            const SizedBox(height: AppSpacing.md),
          ],
          AppButton(
            label: hasCoordinates
                ? 'Recapture GPS'
                : 'Capture GPS Location',
            onPressed: _isCaptureGps ? null : _captureGps,
            variant: AppButtonVariant.outlined,
            loading: _isCaptureGps,
            expanded: true,
            leading: _isCaptureGps
                ? null
                : const Icon(Icons.my_location_rounded, size: 18),
          ),
        ],
      ),
    );
  }
}

/// Photo capture card — self-manages photo path and service.
class _PhotoSection extends StatefulWidget {
  final String? initialPath;
  final String surveyId;
  final ValueChanged<String?> onChanged;

  const _PhotoSection({
    super.key,
    required this.initialPath,
    required this.surveyId,
    required this.onChanged,
  });

  @override
  State<_PhotoSection> createState() => _PhotoSectionState();
}

class _PhotoSectionState extends State<_PhotoSection> {
  final _photoService = PhotoService();
  String? _photoPath;

  @override
  void initState() {
    super.initState();
    _photoPath = widget.initialPath;
  }

  @override
  void didUpdateWidget(_PhotoSection old) {
    super.didUpdateWidget(old);
    if (widget.initialPath != old.initialPath) {
      _photoPath = widget.initialPath;
    }
  }

  Future<void> _capturePhoto() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final source = await showModalBottomSheet<String>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(AppRadius.xl),
          topRight: Radius.circular(AppRadius.xl),
        ),
      ),
      builder: (ctx) {
        final theme = Theme.of(ctx);
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Text(
                  'Add Photo',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: AppTypography.semiBold,
                  ),
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer,
                    borderRadius: AppRadius.smRadius,
                  ),
                  child: Icon(Icons.camera_alt,
                      color: theme.colorScheme.onPrimaryContainer),
                ),
                title: const Text('Take Photo'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => Navigator.pop(ctx, 'camera'),
              ),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.secondaryContainer,
                    borderRadius: AppRadius.smRadius,
                  ),
                  child: Icon(Icons.photo_library,
                      color: theme.colorScheme.onSecondaryContainer),
                ),
                title: const Text('Choose from Gallery'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => Navigator.pop(ctx, 'gallery'),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
          ),
        );
      },
    );
    if (source == null) return;

    try {
      String? path;
      if (source == 'camera') {
        path = await _photoService.captureFromCamera(widget.surveyId);
      } else {
        path = await _photoService.pickFromGallery(widget.surveyId);
      }
      if (path != null) {
        setState(() => _photoPath = path);
        widget.onChanged(_photoPath);
      }
    } catch (e) {
      if (mounted) AppSnackbar.error(context, e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasPhoto = _photoPath != null && _photoPath!.isNotEmpty;

    return AppCard(
      variant: AppCardVariant.filled,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        children: [
          if (hasPhoto) ...[
            ClipRRect(
              borderRadius: AppRadius.mdRadius,
              child: Stack(
                children: [
                  Image.file(
                    File(_photoPath!),
                    height: 200,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      height: 200,
                      color: theme.colorScheme.surfaceContainerHighest,
                      child: const Center(
                        child: Icon(
                          Icons.broken_image_rounded,
                          size: 48,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      decoration: BoxDecoration(
                        color: theme.colorScheme.error.withValues(alpha: 0.9),
                        borderRadius: AppRadius.fullRadius,
                      ),
                      child: IconButton(
                        icon: Icon(Icons.close_rounded,
                            color: theme.colorScheme.onError, size: 20),
                        onPressed: () {
                          setState(() => _photoPath = null);
                          widget.onChanged(null);
                        },
                        tooltip: 'Remove photo',
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          if (!hasPhoto) ...[
            AppCard(
              onTap: _capturePhoto,
              variant: AppCardVariant.outlined,
              child: SizedBox(
                height: 160,
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.add_photo_alternate_outlined,
                        size: 48,
                        color: theme.colorScheme.onSurfaceVariant
                            .withValues(alpha: 0.5),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        'Tap to add a photo',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant
                              .withValues(alpha: 0.7),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
          if (hasPhoto) ...[
            SizedBox(
              width: double.infinity,
              child: AppButton(
                label: 'Retake Photo',
                onPressed: _capturePhoto,
                variant: AppButtonVariant.outlined,
                leading: const Icon(Icons.camera_alt, size: 18),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// Shared helper widgets (stateless)
// ═══════════════════════════════════════════════════════════════════════════

/// Reusable dropdown field wrapped in an [AppCard].
class _DropdownField extends StatelessWidget {
  final String label;
  final String value;
  final IconData prefixIcon;
  final List<String> items;
  final ValueChanged<String> onChanged;
  final FormFieldValidator<String>? validator;

  const _DropdownField({
    required this.label,
    required this.value,
    required this.prefixIcon,
    required this.items,
    required this.onChanged,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      variant: AppCardVariant.filled,
      padding: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: DropdownButtonFormField<String>(
        initialValue: value,
        isDense: true,
        isExpanded: true,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(prefixIcon, size: 18),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          errorBorder: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm, vertical: 12,
          ),
          isDense: true,
        ),
        items: items
            .map((v) => DropdownMenuItem(value: v, child: Text(v)))
            .toList(),
        onChanged: (v) {
          if (v != null) onChanged(v);
        },
        validator: validator,
      ),
    );
  }
}

/// Read-only styled text field for display purposes.
class _ReadOnlyField extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _ReadOnlyField({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.sm, AppSpacing.sm, AppSpacing.sm, AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: AppRadius.smRadius,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 14,
                  color: theme.colorScheme.onSurfaceVariant),
              const SizedBox(width: AppSpacing.xxs),
              Text(
                label,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: AppTypography.medium,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            value,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: AppTypography.medium,
            ),
          ),
        ],
      ),
    );
  }
}

/// Section divider — styled heading with separator line.
class _SectionDivider extends StatelessWidget {
  const _SectionDivider({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(Icons.circle_rounded,
            size: 8,
            color: theme.colorScheme.primary.withValues(alpha: 0.5)),
        const SizedBox(width: AppSpacing.xs),
        Text(
          title.toUpperCase(),
          style: theme.textTheme.labelSmall?.copyWith(
            fontWeight: AppTypography.bold,
            color: theme.colorScheme.primary.withValues(alpha: 0.7),
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Divider(color: theme.colorScheme.outlineVariant),
        ),
      ],
    );
  }
}
