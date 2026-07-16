import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:phia_farmer_survey/services/connectivity_service.dart';

/// State management for network connectivity status.
///
/// Thin wrapper around [ConnectivityService] for use with Provider.
class ConnectivityProvider extends ChangeNotifier {
  bool _isConnected = false;
  StreamSubscription<bool>? _subscription;

  /// Whether the device is currently connected to the internet.
  bool get isConnected => _isConnected;

  /// Initializes the provider and subscribes to connectivity changes.
  Future<void> initialize() async {
    _isConnected = ConnectivityService.instance.isConnected;
    _subscription = ConnectivityService.instance.connectivityStream.listen(
      (connected) {
        if (_isConnected != connected) {
          _isConnected = connected;
          notifyListeners();
        }
      },
    );
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
