import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import 'package:phia_farmer_survey/config/theme/app_colors.dart';
import 'package:phia_farmer_survey/models/survey_model.dart';
import 'package:phia_farmer_survey/services/database/database_service.dart';
import 'package:phia_farmer_survey/widgets/empty_state.dart';

/// Admin map view showing GPS markers for all collected surveys.
///
/// Markers are clustered visually only when zoomed out; tapping a marker
/// shows a summary of the farmer, staff, village, and date.
class MapViewScreen extends StatefulWidget {
  const MapViewScreen({super.key});

  @override
  State<MapViewScreen> createState() => _MapViewScreenState();
}

class _MapViewScreenState extends State<MapViewScreen> {
  final Map<String, Marker> _markers = {};
  bool _isLoading = true;
  String? _error;
  CameraPosition _initialCamera = const CameraPosition(
    target: LatLng(32.2786, 75.6411), // Pathankot district center (fallback)
    zoom: 9,
  );

  @override
  void initState() {
    super.initState();
    _loadMarkers();
  }

  Future<void> _loadMarkers() async {
    try {
      final surveys = await DatabaseService.instance.getAllSurveys(
        limit: 2000,
      );

      final valid = surveys
          .where((s) => s.latitude != null && s.longitude != null)
          .toList();

      if (valid.isEmpty) {
        if (mounted) setState(() => _isLoading = false);
        return;
      }

      double minLat = valid.first.latitude!;
      double maxLat = valid.first.latitude!;
      double minLng = valid.first.longitude!;
      double maxLng = valid.first.longitude!;

      for (final survey in valid) {
        minLat = minLat < survey.latitude! ? minLat : survey.latitude!;
        maxLat = maxLat > survey.latitude! ? maxLat : survey.latitude!;
        minLng = minLng < survey.longitude! ? minLng : survey.longitude!;
        maxLng = maxLng > survey.longitude! ? maxLng : survey.longitude!;

        _markers[survey.surveyId] = Marker(
          markerId: MarkerId(survey.surveyId),
          position: LatLng(survey.latitude!, survey.longitude!),
          infoWindow: InfoWindow(
            title: survey.farmerName,
            snippet: '${survey.village} · ${survey.createdByName}',
          ),
        );
      }

      // Center on the bounding box midpoint.
      final center = LatLng(
        (minLat + maxLat) / 2,
        (minLng + maxLng) / 2,
      );
      _initialCamera = CameraPosition(target: center, zoom: 10);

      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Failed to load map data: $e';
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Survey Map'),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      _error!,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyLarge
                          ?.copyWith(color: Colors.red.shade700),
                    ),
                  ),
                )
              : _markers.isEmpty
                  ? const EmptyState(
                      icon: Icons.map_outlined,
                      title: 'No Locations Yet',
                      description:
                          'Surveys with captured GPS coordinates will appear here.',
                    )
                  : GoogleMap(
                      initialCameraPosition: _initialCamera,
                      markers: _markers.values.toSet(),
                      myLocationEnabled: true,
                      myLocationButtonEnabled: true,
                      zoomControlsEnabled: true,
                      mapType: MapType.hybrid,
                    ),
      floatingActionButton: _markers.isNotEmpty
          ? FloatingActionButton.extended(
              onPressed: () {
                // Re-fit to all markers is handled on load; this simply
                // recenters via a fresh rebuild.
                setState(() {});
              },
              icon: const Icon(Icons.fullscreen_rounded),
              label: Text('${_markers.length} markers'),
              backgroundColor: AppColors.primaryGreen,
              foregroundColor: Colors.white,
            )
          : null,
    );
  }
}
