import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:phia_farmer_survey/providers/connectivity_provider.dart';

/// A banner displayed at the top of screens showing connectivity status.
///
/// Self-watches [ConnectivityProvider] via Provider and renders
/// a zero-height box when online or a slim offline banner when
/// disconnected. Fully respects light and dark mode.
class ConnectivityBanner extends StatelessWidget {
  const ConnectivityBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final isConnected = context.watch<ConnectivityProvider>().isConnected;
    final theme = Theme.of(context);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      height: isConnected ? 0 : 32,
      color: isConnected
          ? Colors.transparent
          : theme.colorScheme.error,
      child: isConnected
          ? const SizedBox.shrink()
          : Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.cloud_off_rounded,
                    color: theme.colorScheme.onError,
                    size: 14,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'No internet connection — data saved offline',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onError,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
