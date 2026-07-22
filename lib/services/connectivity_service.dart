import 'dart:async';
import 'dart:io';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:phia_farmer_survey/utils/logger.dart';

/// Monitors device connectivity and exposes a reactive stream of online/offline
/// state changes.
///
/// Uses [connectivity_plus] for radio-level checks and an actual internet
/// reachability probe ([InternetAddress.lookup]) so the reported state
/// reflects real internet access, not just a connected Wi-Fi / mobile radio.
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
  bool _isConnected = true;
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
      final radioOn = initialResult.any((r) => r != ConnectivityResult.none);
      _isConnected = radioOn && await _checkInternetReachability();
      _controller.add(_isConnected);

      // Subscribe to ongoing changes.
      _subscription = Connectivity().onConnectivityChanged.listen(
        (results) async {
          final wasConnected = _isConnected;
          if (results.any((r) => r != ConnectivityResult.none)) {
            final reachable = await _checkInternetReachability();
            if (reachable != wasConnected) {
              _isConnected = reachable;
              _controller.add(reachable);
            }
          } else {
            if (wasConnected) {
              _isConnected = false;
              _controller.add(false);
            }
          }
        },
        onError: (Object error) {
          AppLogger.error(_tag, 'Connectivity stream error: $error');
        },
      );

      AppLogger.info(
        _tag,
        'Connectivity service initialized – connected: $_isConnected',
      );
    } catch (e, stack) {
      AppLogger.error(
        _tag,
        'Failed to initialize connectivity service: $e\n$stack',
      );
    }
  }

  // ---------------------------------------------------------------------------
  // Internet reachability probe
  // ---------------------------------------------------------------------------

  /// Performs a DNS lookup on a well-known host to verify actual internet
  /// access.  Returns `true` if at least one address resolves.
  Future<bool> _checkInternetReachability() async {
    try {
      final result = await InternetAddress.lookup('google.com')
          .timeout(const Duration(seconds: 3));
      return result.isNotEmpty &&
          result.any((addr) => addr.rawAddress.isNotEmpty);
    } on SocketException catch (_) {
      return false;
    } on TimeoutException catch (_) {
      return false;
    }
  }

  // ---------------------------------------------------------------------------
  // Connectivity check (legacy, kept for manual triggers)
  // ---------------------------------------------------------------------------

  /// Performs a one-off connectivity check and returns the result.
  Future<bool> checkConnectivity() async {
    try {
      final results = await Connectivity().checkConnectivity();
      _isConnected = results.any((r) => r != ConnectivityResult.none) &&
          await _checkInternetReachability();
      return _isConnected;
    } catch (e, stack) {
      AppLogger.error(_tag, 'Failed to check connectivity: $e\n$stack');
      return _isConnected;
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
