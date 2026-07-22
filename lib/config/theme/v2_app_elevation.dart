import 'package:flutter/material.dart';
import 'v2_app_colors.dart';

class V2AppElevation {
  V2AppElevation._();

  static final List<BoxShadow> soft = [
    BoxShadow(
      color: V2AppColors.lightShadow.withValues(alpha: 0.08),
      blurRadius: 10,
      offset: const Offset(0, 4),
    ),
     BoxShadow(
      color: V2AppColors.lightShadow.withValues(alpha: 0.03),
      blurRadius: 3,
      offset: const Offset(0, 1),
    ),
  ];

  static final List<BoxShadow> medium = [
    BoxShadow(
      color: V2AppColors.lightShadow.withValues(alpha: 0.12),
      blurRadius: 20,
      offset: const Offset(0, 8),
      spreadRadius: -4
    ),
    BoxShadow(
      color: V2AppColors.lightShadow.withValues(alpha: 0.05),
      blurRadius: 5,
      offset: const Offset(0, 2),
    ),
  ];

  static final List<BoxShadow> hard = [
    BoxShadow(
      color: V2AppColors.lightShadow.withValues(alpha: 0.18),
      blurRadius: 30,
      offset: const Offset(0, 15),
      spreadRadius: -5
    ),
     BoxShadow(
      color: V2AppColors.lightShadow.withValues(alpha: 0.08),
      blurRadius: 8,
      offset: const Offset(0, 4),
    ),
  ];

  static final List<BoxShadow> darkSoft = [
    BoxShadow(
      color: V2AppColors.darkShadow.withValues(alpha: 0.15),
      blurRadius: 10,
      offset: const Offset(0, 4),
    ),
  ];

  static final List<BoxShadow> darkMedium = [
     BoxShadow(
      color: V2AppColors.darkShadow.withValues(alpha: 0.20),
      blurRadius: 20,
      offset: const Offset(0, 8),
    ),
  ];

   static final List<BoxShadow> darkHard = [
     BoxShadow(
      color: V2AppColors.darkShadow.withValues(alpha: 0.25),
      blurRadius: 30,
      offset: const Offset(0, 15),
    ),
  ];
}
