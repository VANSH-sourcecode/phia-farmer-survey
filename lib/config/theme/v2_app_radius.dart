import 'package:flutter/material.dart';

class V2AppRadius {
  V2AppRadius._();

  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 24.0;
  static const double xxl = 32.0;

  static const BorderRadius allXs = BorderRadius.all(Radius.circular(xs));
  static const BorderRadius allSm = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius allMd = BorderRadius.all(Radius.circular(md));
  static const BorderRadius allLg = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius allXl = BorderRadius.all(Radius.circular(xl));
  static const BorderRadius allXxl = BorderRadius.all(Radius.circular(xxl));

  static final BorderRadius topXs = const BorderRadius.only(topLeft: Radius.circular(xs), topRight: Radius.circular(xs));
  static final BorderRadius topSm = const BorderRadius.only(topLeft: Radius.circular(sm), topRight: Radius.circular(sm));
  static final BorderRadius topMd = const BorderRadius.only(topLeft: Radius.circular(md), topRight: Radius.circular(md));
  static final BorderRadius topLg = const BorderRadius.only(topLeft: Radius.circular(lg), topRight: Radius.circular(lg));
  static final BorderRadius topXl = const BorderRadius.only(topLeft: Radius.circular(xl), topRight: Radius.circular(xl));

  static final BorderRadius bottomXs = const BorderRadius.only(bottomLeft: Radius.circular(xs), bottomRight: Radius.circular(xs));
  static final BorderRadius bottomSm = const BorderRadius.only(bottomLeft: Radius.circular(sm), bottomRight: Radius.circular(sm));
  static final BorderRadius bottomMd = const BorderRadius.only(bottomLeft: Radius.circular(md), bottomRight: Radius.circular(md));
  static final BorderRadius bottomLg = const BorderRadius.only(bottomLeft: Radius.circular(lg), bottomRight: Radius.circular(lg));
  static final BorderRadius bottomXl = const BorderRadius.only(bottomLeft: Radius.circular(xl), bottomRight: Radius.circular(xl));
}
