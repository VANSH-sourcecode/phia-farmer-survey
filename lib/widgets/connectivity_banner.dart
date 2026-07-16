import 'package:flutter/material.dart';

/// A banner displayed at the top of screens showing connectivity status.
///
/// Shows green when online and red when offline, with an animated
/// transition between states.
class ConnectivityBanner extends StatelessWidget {
  final bool isConnected;

  const ConnectivityBanner({
    super.key,
    required this.isConnected,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      height: isConnected ? 0 : 32,
      color: isConnected
          ? Colors.green.shade700
          : Colors.red.shade700,
      child: isConnected
          ? const SizedBox.shrink()
          : const Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.cloud_off, color: Colors.white, size: 14),
                  SizedBox(width: 6),
                  Text(
                    'No internet connection — data saved offline',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
