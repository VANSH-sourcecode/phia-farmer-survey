import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:phia_farmer_survey/config/theme/v2_app_radius.dart';
import 'package:phia_farmer_survey/providers/auth_provider.dart';
import 'package:phia_farmer_survey/providers/connectivity_provider.dart';
import 'package:phia_farmer_survey/providers/sync_provider.dart';
import 'package:provider/provider.dart';

/// Immersive hero area for the staff dashboard.
///
/// Not a conventional card — a gradient surface with ambient lighting, a
/// subtle faux-glass finish (translucent overlay + hairline border + inner
/// highlight, intentionally blur-free to stay GPU-friendly), the user's
/// greeting, avatar, organization, current date, and a live sync pill.
class DashboardHero extends StatelessWidget {
  const DashboardHero({super.key});

  static const String _organization = 'Phia Foundation';

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning';
    if (h < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final auth = context.watch<AuthProvider>();
    final sync = context.watch<SyncProvider>();
    final connectivity = context.watch<ConnectivityProvider>();
    final name = auth.displayName;
    final initial = (name.isNotEmpty ? name[0] : 'S').toUpperCase();

    final dateLabel = DateFormat('EEEE, d MMMM yyyy').format(DateTime.now());

    final heroGradient = isDark
        ? const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0C3B2B), Color(0xFF0A241C)],
          )
        : const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0F6B4F), Color(0xFF0C5640)],
          );

    return Semantics(
      label: 'Welcome, $name. $dateLabel.',
      child: ClipRRect(
        borderRadius: V2AppRadius.allXl,
        child: Container(
          decoration: BoxDecoration(
            gradient: heroGradient,
            border: Border.all(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.10)
                  : Colors.white.withValues(alpha: 0.22),
            ),
          ),
          child: Stack(
            children: [
              // Ambient lighting — soft glows inside the hero.
              Positioned(
                top: -60,
                right: -40,
                child: Container(
                  width: 220,
                  height: 220,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        theme.colorScheme.tertiary.withValues(alpha: 0.35),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: -50,
                left: -30,
                child: Container(
                  width: 180,
                  height: 180,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        Colors.white.withValues(alpha: 0.12),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
              // Faux-glass surface: translucent overlay for depth.
              Container(
                decoration: BoxDecoration(
                  color: isDark
                      ? Colors.black.withValues(alpha: 0.06)
                      : Colors.white.withValues(alpha: 0.05),
                ),
              ),
              // Inner top highlight.
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.center,
                    colors: [
                      Colors.white.withValues(alpha: 0.10),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _greeting(),
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: Colors.white.withValues(alpha: 0.78),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                name,
                                style: theme.textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  Icon(
                                    Icons.shield_outlined,
                                    size: 14,
                                    color: Colors.white.withValues(alpha: 0.7),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    _organization,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: Colors.white.withValues(alpha: 0.78),
                                      letterSpacing: 0.4,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              colors: [
                                theme.colorScheme.tertiary,
                                theme.colorScheme.primary,
                              ],
                            ),
                          ),
                          child: CircleAvatar(
                            radius: 26,
                            backgroundColor: isDark
                                ? const Color(0xFF0A241C)
                                : const Color(0xFF0C5640),
                            child: Text(
                              initial,
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.12),
                        borderRadius: V2AppRadius.allMd,
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.16),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.calendar_today_rounded,
                            size: 16,
                            color: Colors.white.withValues(alpha: 0.85),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              dateLabel,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: Colors.white.withValues(alpha: 0.9),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          _LiveSyncPill(
                            isSyncing: sync.isSyncing,
                            isConnected: connectivity.isConnected,
                            lastSyncTime: sync.lastSyncTime,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LiveSyncPill extends StatelessWidget {
  final bool isSyncing;
  final bool isConnected;
  final DateTime? lastSyncTime;

  const _LiveSyncPill({
    required this.isSyncing,
    required this.isConnected,
    this.lastSyncTime,
  });

  @override
  Widget build(BuildContext context) {
    final Color dotColor;
    final String label;
    if (isSyncing) {
      dotColor = const Color(0xFF7DF2C4);
      label = 'Syncing';
    } else if (isConnected) {
      dotColor = const Color(0xFF7DF2C4);
      label = 'Live';
    } else {
      dotColor = const Color(0xFFFFB4AB);
      label = 'Offline';
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: dotColor,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: dotColor.withValues(alpha: 0.6),
                blurRadius: 6,
              ),
            ],
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
