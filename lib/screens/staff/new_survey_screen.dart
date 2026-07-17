import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:phia_farmer_survey/config/constants.dart';
import 'package:phia_farmer_survey/config/theme/app_colors.dart';
import 'package:phia_farmer_survey/models/survey_model.dart';
import 'package:phia_farmer_survey/providers/auth_provider.dart';
import 'package:phia_farmer_survey/providers/survey_provider.dart';
import 'package:phia_farmer_survey/services/gps_service.dart';
import 'package:phia_farmer_survey/services/photo_service.dart';
import 'package:phia_farmer_survey/utils/uuid_generator.dart';
import 'package:phia_farmer_survey/utils/validators.dart';
import 'package:phia_farmer_survey/widgets/loading_overlay.dart';

/// Multi-section survey form for collecting farmer data.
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
  final _gpsService = GpsService();
  final _photoService = PhotoService();

  // Form controllers
  final _farmerNameCtrl = TextEditingController();
  final _fatherNameCtrl = TextEditingController();
  final _mobileCtrl = TextEditingController();
  final _aadhaarCtrl = TextEditingController();
  final _villageCtrl = TextEditingController();
  final _panchayatCtrl = TextEditingController();
  final _landAreaCtrl = TextEditingController();
  final _primaryCropCtrl = TextEditingController();
  final _remarksCtrl = TextEditingController();

  // Form state
  String _gender = '';
  String _block = AppConstants.blockOptions.first;
  String _landUnit = AppConstants.landUnitOptions.first;
  double? _latitude;
  double? _longitude;
  double? _gpsAccuracy;
  bool _gpsAccurate = false;
  String? _photoPath;
  bool _isLoading = false;
  bool _isCaptureGps = false;
  String _surveyId = '';
  SurveyModel? _existingSurvey;

  @override
  void initState() {
    super.initState();
    _surveyId = widget.surveyId ?? UuidGenerator.generate();
    if (widget.isEditing) {
      _loadExistingSurvey();
    }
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
    }
    setState(() => _isLoading = false);
  }

  Future<void> _captureGps() async {
    setState(() => _isCaptureGps = true);
    try {
      final location = await _gpsService.captureLocation();
      setState(() {
        _latitude = location['latitude'] as double;
        _longitude = location['longitude'] as double;
        _gpsAccuracy = location['accuracy'] as double;
        _gpsAccurate = location['isAccurate'] as bool;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _gpsAccurate
                  ? 'GPS captured (${_gpsAccuracy!.toStringAsFixed(1)}m accuracy)'
                  : 'GPS captured with low accuracy (${_gpsAccuracy!.toStringAsFixed(1)}m)',
            ),
            backgroundColor:
                _gpsAccurate ? Colors.green.shade700 : Colors.orange.shade700,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString()),
            backgroundColor: Colors.red.shade700,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
    setState(() => _isCaptureGps = false);
  }

  Future<void> _capturePhoto() async {
    final source = await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Take Photo'),
              onTap: () => Navigator.pop(ctx, 'camera'),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Choose from Gallery'),
              onTap: () => Navigator.pop(ctx, 'gallery'),
            ),
          ],
        ),
      ),
    );
    if (source == null) return;

    try {
      String? path;
      if (source == 'camera') {
        path = await _photoService.captureFromCamera(_surveyId);
      } else {
        path = await _photoService.pickFromGallery(_surveyId);
      }
      if (path != null) {
        setState(() => _photoPath = path);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString()),
            backgroundColor: Colors.red.shade700,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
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
    // Validate only required fields for draft (just farmer name)
    if (_farmerNameCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please enter at least the farmer name to save a draft'),
          backgroundColor: Colors.orange.shade700,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);
    final survey = _buildSurvey('draft');
    final provider = context.read<SurveyProvider>();
    bool success;
    if (widget.isEditing) {
      success = await provider.updateSurvey(survey);
    } else {
      success = await provider.saveDraft(survey);
    }

    setState(() => _isLoading = false);
    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Draft saved successfully'),
          backgroundColor: Colors.green.shade700,
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.pop(context);
    }
  }

  Future<void> _submitSurvey() async {
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please fill in all required fields'),
          backgroundColor: Colors.red.shade700,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    if (_gender.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please select gender'),
          backgroundColor: Colors.red.shade700,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    // Check for duplicates. When editing an existing draft, exclude its own
    // surveyId so the draft does not match its own farmer-index entry.
    final duplicates = await context.read<SurveyProvider>().checkDuplicates(
      _mobileCtrl.text.trim(),
      aadhaarNumber: _aadhaarCtrl.text.trim(),
      farmerName: _farmerNameCtrl.text.trim(),
      village: _villageCtrl.text.trim(),
      excludeSurveyId: widget.isEditing ? _surveyId : null,
    );

    if (duplicates.isNotEmpty && mounted) {
      final proceed = await showDialog<bool>(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Possible Duplicate'),
          content: Text(
            'A farmer with similar details already exists (${duplicates.length} match${duplicates.length > 1 ? "es" : ""} found). Continue anyway?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Review'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Continue'),
            ),
          ],
        ),
      );
      if (proceed != true) return;
    }

    setState(() => _isLoading = true);
    final survey = _buildSurvey('submitted');
    final provider = context.read<SurveyProvider>();
    bool success;
    if (widget.isEditing) {
      success = await provider.updateSurvey(survey);
    } else {
      success = await provider.saveDraft(survey);
    }

    if (success) {
      await provider.submitSurvey(survey.surveyId);
    }

    setState(() => _isLoading = false);
    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Survey submitted successfully'),
          backgroundColor: Colors.green.shade700,
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return LoadingOverlay(
      isLoading: _isLoading,
      message: 'Processing...',
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.isEditing ? 'Edit Draft' : 'New Survey'),
          actions: [
            TextButton.icon(
              onPressed: _saveDraft,
              icon: const Icon(Icons.save_outlined),
              label: const Text('Save Draft'),
            ),
          ],
        ),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Section: Farmer Information
              _SectionHeader(title: 'Farmer Information', icon: Icons.person),
              const SizedBox(height: 12),
              TextFormField(
                controller: _farmerNameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Farmer Name *',
                  prefixIcon: Icon(Icons.person_outline),
                ),
                validator: (v) => Validators.validateName(v, 'Farmer Name'),
                textCapitalization: TextCapitalization.words,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _fatherNameCtrl,
                decoration: const InputDecoration(
                  labelText: "Father's Name",
                  prefixIcon: Icon(Icons.person_outline),
                ),
                textCapitalization: TextCapitalization.words,
              ),
              const SizedBox(height: 12),

              // Gender selection
              Text(
                'Gender *',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: AppConstants.genderOptions.map((g) {
                  return ChoiceChip(
                    label: Text(g),
                    selected: _gender == g,
                    onSelected: (selected) {
                      setState(() => _gender = selected ? g : '');
                    },
                    selectedColor: AppColors.primaryGreen.withOpacity(0.2),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _mobileCtrl,
                decoration: const InputDecoration(
                  labelText: 'Mobile Number *',
                  prefixIcon: Icon(Icons.phone_outlined),
                  counterText: '',
                ),
                keyboardType: TextInputType.phone,
                maxLength: 10,
                validator: Validators.validateMobileNumber,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _aadhaarCtrl,
                decoration: const InputDecoration(
                  labelText: 'Aadhaar Number',
                  prefixIcon: Icon(Icons.credit_card_outlined),
                  counterText: '',
                ),
                keyboardType: TextInputType.number,
                maxLength: 12,
                validator: Validators.validateAadhaar,
              ),
              const SizedBox(height: 24),

              // Section: Location
              _SectionHeader(title: 'Location Details', icon: Icons.location_on),
              const SizedBox(height: 12),
              TextFormField(
                controller: _villageCtrl,
                decoration: const InputDecoration(
                  labelText: 'Village *',
                  prefixIcon: Icon(Icons.home_outlined),
                ),
                validator: (v) => Validators.validateRequired(v, 'Village'),
                textCapitalization: TextCapitalization.words,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _panchayatCtrl,
                decoration: const InputDecoration(
                  labelText: 'Panchayat *',
                  prefixIcon: Icon(Icons.account_balance_outlined),
                ),
                validator: (v) => Validators.validateRequired(v, 'Panchayat'),
                textCapitalization: TextCapitalization.words,
              ),
              const SizedBox(height: 12),

              // Block dropdown
              DropdownButtonFormField<String>(
                value: _block,
                decoration: const InputDecoration(
                  labelText: 'Block *',
                  prefixIcon: Icon(Icons.map_outlined),
                ),
                items: AppConstants.blockOptions.map((b) {
                  return DropdownMenuItem(value: b, child: Text(b));
                }).toList(),
                onChanged: (v) => setState(() => _block = v!),
                validator: (v) => v == null ? 'Please select a block' : null,
              ),
              const SizedBox(height: 12),

              // District & State (read-only)
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      initialValue: AppConstants.defaultDistrict,
                      readOnly: true,
                      decoration: const InputDecoration(
                        labelText: 'District',
                        prefixIcon: Icon(Icons.location_city_outlined),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      initialValue: AppConstants.defaultState,
                      readOnly: true,
                      decoration: const InputDecoration(
                        labelText: 'State',
                        prefixIcon: Icon(Icons.flag_outlined),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Section: Land Information
              _SectionHeader(title: 'Land Information', icon: Icons.landscape),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 2,
                    child: TextFormField(
                      controller: _landAreaCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Land Area *',
                        prefixIcon: Icon(Icons.straighten_outlined),
                      ),
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      validator: Validators.validateLandArea,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _landUnit,
                      decoration: const InputDecoration(labelText: 'Unit *'),
                      items: AppConstants.landUnitOptions.map((u) {
                        return DropdownMenuItem(value: u, child: Text(u));
                      }).toList(),
                      onChanged: (v) => setState(() => _landUnit = v!),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _primaryCropCtrl,
                decoration: const InputDecoration(
                  labelText: 'Primary Crop *',
                  prefixIcon: Icon(Icons.grass),
                ),
                validator: (v) => Validators.validateRequired(v, 'Primary Crop'),
                textCapitalization: TextCapitalization.words,
              ),
              const SizedBox(height: 24),

              // Section: GPS
              _SectionHeader(title: 'GPS Location', icon: Icons.gps_fixed),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      if (_latitude != null && _longitude != null)
                        Column(
                          children: [
                            Row(
                              children: [
                                Icon(
                                  _gpsAccurate
                                      ? Icons.gps_fixed
                                      : Icons.gps_not_fixed,
                                  color: _gpsAccurate
                                      ? Colors.green
                                      : Colors.orange,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    '${_latitude!.toStringAsFixed(6)}, ${_longitude!.toStringAsFixed(6)}',
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            if (_gpsAccuracy != null)
                              Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Text(
                                  'Accuracy: ${_gpsAccuracy!.toStringAsFixed(1)}m',
                                  style: theme.textTheme.bodySmall,
                                ),
                              ),
                            const SizedBox(height: 12),
                          ],
                        ),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: _isCaptureGps ? null : _captureGps,
                          icon: _isCaptureGps
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child:
                                      CircularProgressIndicator(strokeWidth: 2),
                                )
                              : const Icon(Icons.my_location),
                          label: Text(
                            _latitude != null
                                ? 'Recapture GPS'
                                : 'Capture GPS Location',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Section: Photo
              _SectionHeader(title: 'Farmer Photo', icon: Icons.camera_alt),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      if (_photoPath != null && _photoPath!.isNotEmpty)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.file(
                            File(_photoPath!),
                            height: 200,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              height: 200,
                              color: Colors.grey.shade200,
                              child: const Center(
                                child: Icon(Icons.broken_image, size: 48),
                              ),
                            ),
                          ),
                        ),
                      if (_photoPath != null) const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _capturePhoto,
                              icon: const Icon(Icons.camera_alt),
                              label: Text(
                                _photoPath != null
                                    ? 'Retake Photo'
                                    : 'Add Photo',
                              ),
                            ),
                          ),
                          if (_photoPath != null) ...[
                            const SizedBox(width: 8),
                            IconButton(
                              onPressed: () =>
                                  setState(() => _photoPath = null),
                              icon: const Icon(Icons.delete_outline,
                                  color: Colors.red),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Section: Remarks
              _SectionHeader(title: 'Remarks', icon: Icons.notes),
              const SizedBox(height: 12),
              TextFormField(
                controller: _remarksCtrl,
                decoration: const InputDecoration(
                  labelText: 'Additional Remarks',
                  alignLabelWithHint: true,
                ),
                maxLines: 3,
                textCapitalization: TextCapitalization.sentences,
              ),
              const SizedBox(height: 32),

              // Submit button
              SizedBox(
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: _isLoading ? null : _submitSurvey,
                  icon: const Icon(Icons.send),
                  label: const Text(
                    'Submit Survey',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final IconData icon;

  const _SectionHeader({required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.primaryGreen),
        const SizedBox(width: 8),
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.primaryGreen,
              ),
        ),
      ],
    );
  }
}
