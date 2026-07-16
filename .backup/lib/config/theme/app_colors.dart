import 'package:flutter/material.dart';

/// Centralized color constants for the application theme.
class AppColors {
  AppColors._();

  // ── Primary palette ──────────────────────────────────────────────────
  static const Color primaryGreen = Color(0xFF2E7D32);
  static const Color primaryGreenLight = Color(0xFF4CAF50);
  static const Color primaryGreenDark = Color(0xFF1B5E20);
  static const Color accent = Color(0xFF66BB6A);

  // ── Status colors ────────────────────────────────────────────────────
  static const Color statusSynced = Color(0xFF2E7D32);
  static const Color statusPending = Color(0xFFF57F17); // Amber 700-ish
  static const Color statusFailed = Color(0xFFD32F2F); // Red 700
  static const Color statusSyncing = Color(0xFF1E88E5); // Blue 600
  static const Color statusDraft = Color(0xFF757575); // Grey 600

  // ── Sync-status aliases used by dashboard StatCards ───────────────────
  static const Color draftColor = Color(0xFF757575); // Grey 600
  static const Color pendingColor = Color(0xFFF57F17); // Amber 700-ish
  static const Color syncedColor = Color(0xFF2E7D32);

  // ── Light theme surfaces ─────────────────────────────────────────────
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightBackground = Color(0xFFF5F5F5);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightTextPrimary = Color(0xFF212121);
  static const Color lightTextSecondary = Color(0xFF757575);
  static const Color lightTextHint = Color(0xFFBDBDBD);

  // ── Dark theme surfaces ──────────────────────────────────────────────
  static const Color darkSurface = Color(0xFF1E1E1E);
  static const Color darkBackground = Color(0xFF121212);
  static const Color darkCard = Color(0xFF2C2C2C);
  static const Color darkTextPrimary = Color(0xFFE0E0E0);
  static const Color darkTextSecondary = Color(0xFF9E9E9E);
  static const Color darkTextHint = Color(0xFF616161);

  // ── Semantic colors ──────────────────────────────────────────────────
  static const Color error = Color(0xFFD32F2F);
  static const Color warning = Color(0xFFF57F17);
  static const Color success = Color(0xFF2E7D32);
  static const Color info = Color(0xFF1E88E5);
}
