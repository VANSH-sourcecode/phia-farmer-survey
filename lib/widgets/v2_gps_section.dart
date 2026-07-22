import 'package:flutter/material.dart';
import 'package:phia_farmer_survey/core/widgets/app_snackbar.dart';
import 'package:phia_farmer_survey/services/gps_service.dart';
import 'package:phia_farmer_survey/config/theme/v2_app_spacing.dart';

class V2GpsSection extends StatefulWidget {
  final Function(double?, double?, double?, bool) onChanged;
  final double? initialLatitude;
  final double? initialLongitude;

  const V2GpsSection({
    super.key,
    required this.onChanged,
    this.initialLatitude,
    this.initialLongitude,
  });

  @override
  State<V2GpsSection> createState() => _V2GpsSectionState();
}

class _V2GpsSectionState extends State<V2GpsSection> {
  final _gpsService = GpsService();
  double? _latitude;
  double? _longitude;
  double? _gpsAccuracy;
  bool _gpsAccurate = false;
  bool _isCapturing = false;

  @override
  void initState() {
    super.initState();
    _latitude = widget.initialLatitude;
    _longitude = widget.initialLongitude;
  }

  Future<void> _captureGps() async {
    setState(() => _isCapturing = true);
    try {
      final location = await _gpsService.captureLocation();
      setState(() {
        _latitude = location.latitude;
        _longitude = location.longitude;
        _gpsAccuracy = location.accuracyMeters;
        _gpsAccurate = location.isAccurate;
      });
      widget.onChanged(_latitude, _longitude, _gpsAccuracy, _gpsAccurate);
      if (mounted) {
        AppSnackbar.info(context, 'GPS location captured!');
      }
    } catch (e) {
      if (mounted) AppSnackbar.error(context, e.toString());
    }
    setState(() => _isCapturing = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasLocation = _latitude != null && _longitude != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (hasLocation)
          Card(
            elevation: 0,
            color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
            child: Padding(
              padding: V2AppSpacing.allMd,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Coordinates', style: theme.textTheme.labelLarge),
                  const SizedBox(height: V2AppSpacing.xs),
                  Text(
                    '${_latitude!.toStringAsFixed(6)}, ${_longitude!.toStringAsFixed(6)}',
                    style: theme.textTheme.bodyLarge,
                  ),
                  if (_gpsAccuracy != null) ...[
                    const SizedBox(height: V2AppSpacing.xs),
                    Text(
                      'Accuracy: ${_gpsAccuracy!.toStringAsFixed(1)}m',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ],
              ),
            ),
          ),
        const SizedBox(height: V2AppSpacing.md),
        FilledButton.tonalIcon(
          onPressed: _isCapturing ? null : _captureGps,
          icon: _isCapturing
              ? const SizedBox(
                  width: 16, height: 16, child: CircularProgressIndicator())
              : const Icon(Icons.gps_fixed),
          label: Text(hasLocation ? 'Recapture Location' : 'Capture Location'),
        ),
      ],
    );
  }
}
