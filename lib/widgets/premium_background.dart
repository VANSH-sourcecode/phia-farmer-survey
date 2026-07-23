import 'package:flutter/material.dart';

/// Flagship-quality app background.
///
/// A flat solid color is replaced by a subtle layered vertical gradient plus
/// one or two soft radial ambient glows anchored to the top of the screen
/// (behind the hero/greeting area). The effect is intentionally restrained —
/// no blur filters, no saturated color — so it stays GPU-friendly and keeps
/// text highly legible while giving the surface depth and an "expensive" feel.
class PremiumBackground extends StatelessWidget {
  final Widget child;

  const PremiumBackground({super.key, required this.child});

  static const LinearGradient _lightBase = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFFF9FBF8), // warm off-white
      Color(0xFFEEF4EF), // faint green-tinted base
    ],
  );

  static const LinearGradient _darkBase = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFF121413), // rich charcoal
      Color(0xFF0E1311), // charcoal with a whisper of emerald
    ],
  );

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final size = MediaQuery.of(context).size;

    return Stack(
      children: [
        // Base layered gradient.
        Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            gradient: isDark ? _darkBase : _lightBase,
          ),
        ),
        // Soft radial glow behind the greeting / hero section.
        Positioned(
          top: -size.height * 0.18,
          left: -size.width * 0.35,
          right: -size.width * 0.35,
          height: size.height * 0.42,
          child: Container(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment.topCenter,
                radius: 1.0,
                colors: [
                  const Color(0x2457DBA2), // emerald, very soft
                  const Color(0x00000000),
                ],
              ),
            ),
          ),
        ),
        // Second, fainter glow (bottom-right) for layered depth in dark mode.
        if (isDark)
          Positioned(
            bottom: -size.height * 0.2,
            right: -size.width * 0.4,
            left: size.width * 0.3,
            height: size.height * 0.4,
            child: Container(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.bottomRight,
                  radius: 1.0,
                  colors: [
                    const Color(0x1457DBA2),
                    const Color(0x00000000),
                  ],
                ),
              ),
            ),
          ),
        child,
      ],
    );
  }
}
