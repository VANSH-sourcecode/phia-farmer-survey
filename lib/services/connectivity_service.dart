import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:phia_farmer_survey/utils/logger.dart';

/// Monitors device connectivity and exposes a reactive stream of online/offline
/// state changes.
///
/// Uses the singleton pattern so that all consumers share the same subscription
/// to the platform connectivity events.
class ConnectivityService {
  // ---------------------------------------------------------------------------
  // Singleton
  // ---------------------------------------------------------------------------
  ConnectivityService._();
  static ConnectivityService? _instance;
  static ConnectivityService get instance {
    _instance ??= ConnectivityService._();
    return _instance!;
  }

  static const String _tag = 'ConnectivityService';

  // ---------------------------------------------------------------------------
  // State
  // ---------------------------------------------------------------------------
  bool _isConnected = false;
  StreamSubscription<List<ConnectivityResult>>? _subscription;
  final StreamController<bool> _controller = StreamController<bool>.broadcast();

  /// A broadcast stream that emits `true` when the device goes online and
  /// `false` when it goes offline.
  Stream<bool> get connectivityStream => _controller.stream;

  /// Synchronous getter for the last-known connectivity state.
  bool get isConnected => _isConnected;

  // ---------------------------------------------------------------------------
  // Initialization
  // ---------------------------------------------------------------------------

  /// Initializes the service by performing an immediate connectivity check and
  /// subscribing to future changes.
  Future<void> initialize() async {
    try {
      // Perform an initial check.
      final initialResult = await Connectivity().checkConnectivity();
      _updateStatus(initialResult);

      // Subscribe to ongoing changes.
      _subscription = Connectivity().onConnectivityChanged.listen(
        _updateStatus,
        onError: (Object error) {
          AppLogger.error(_tag, 'Connectivity stream error: $error',
          );
        },
      );

      AppLogger.info(_tag, 'Connectivity service initialized – connected: $_isConnected',
      );
    } catch (e, stack) {
      AppLogger.error(_tag, 'Failed to initialize connectivity service: $e\n$stack',
      );
    }
  }

  // ---------------------------------------------------------------------------
  // Connectivity check
  // ---------------------------------------------------------------------------

  /// Performs a one-off connectivity check and returns the result.
  Future<bool> checkConnectivity() async {
    try {
      final results = await Connectivity().checkConnectivity();
      _updateStatus(results);
      return _isConnected;
    } catch (e, stack) {
      AppLogger.error(_tag, 'Failed to check connectivity: $e\n$stack',
      );
      return _isConnected;
    }
  }

  // ---------------------------------------------------------------------------
  // Internal
  // ---------------------------------------------------------------------------

  void _updateStatus(List<ConnectivityResult> results) {
    final wasConnected = _isConnected;
    _isConnected =
        results.any((r) => r != ConnectivityResult.none);

    if (wasConnected != _isConnected) {
      AppLogger.info(_tag, _isConnected
            ? 'Device is now ONLINE (${results.map((r) => r.name).join(', ')})'
            : 'Device is now OFFLINE',
      );
      _controller.add(_isConnected);
    }
  }

  // ---------------------------------------------------------------------------
  // Lifecycle
  // ---------------------------------------------------------------------------

  /// Cancels subscriptions and closes the stream controller.
  void dispose() {
    _subscription?.cancel();
    _subscription = null;
    _controller.close();
    _instance = null;
    AppLogger.info(_tag, 'Connectivity service disposed');
  }
}
