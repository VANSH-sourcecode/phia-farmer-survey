import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:phia_farmer_survey/core/widgets/empty_state.dart';
import 'package:phia_farmer_survey/services/database/database_service.dart';

/// Admin map view showing GPS markers for all collected surveys.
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
    target: LatLng(32.2786, 75.6411), zoom: 9,
  );

  @override
  void initState() { super.initState(); _loadMarkers(); }

  Future<void> _loadMarkers() async {
    try {
      final surveys = await DatabaseService.instance.getAllSurveys(limit: 2000);
      final valid = surveys.where((s) => s.latitude != null && s.longitude != null).toList();
      if (valid.isEmpty) { if (mounted) setState(() => _isLoading = false); return; }

      double minLat = valid.first.latitude!, maxLat = valid.first.latitude!;
      double minLng = valid.first.longitude!, maxLng = valid.first.longitude!;
      for (final s in valid) {
        minLat = minLat < s.latitude! ? minLat : s.latitude!;
        maxLat = maxLat > s.latitude! ? maxLat : s.latitude!;
        minLng = minLng < s.longitude! ? minLng : s.longitude!;
        maxLng = maxLng > s.longitude! ? maxLng : s.longitude!;
        _markers[s.surveyId] = Marker(
          markerId: MarkerId(s.surveyId),
          position: LatLng(s.latitude!, s.longitude!),
          infoWindow: InfoWindow(title: s.farmerName, snippet: '${s.village} · ${s.createdByName}'),
        );
      }
      _initialCamera = CameraPosition(target: LatLng((minLat + maxLat) / 2, (minLng + maxLng) / 2), zoom: 10);
      if (mounted) setState(() => _isLoading = false);
    } catch (e) {
      if (mounted) setState(() { _error = 'Failed to load map data: $e'; _isLoading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Survey Map')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Padding(padding: const EdgeInsets.all(24),
                  child: Text(_error!, textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.red.shade700))))
              : _markers.isEmpty
                  ? const EmptyState(icon: Icons.map_outlined, title: 'No Locations Yet',
                      description: 'Surveys with captured GPS coordinates will appear here.')
                  : GoogleMap(
                      initialCameraPosition: _initialCamera,
                      markers: _markers.values.toSet(),
                      myLocationEnabled: true, myLocationButtonEnabled: true,
                      zoomControlsEnabled: true, mapType: MapType.hybrid,
                    ),
          );
  }
}
