import 'package:flutter/material.dart';

class V2AppSpacing {
  V2AppSpacing._();

  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
  static const double xxl = 48.0;

  static const EdgeInsets allXs = EdgeInsets.all(xs);
  static const EdgeInsets allSm = EdgeInsets.all(sm);
  static const EdgeInsets allMd = EdgeInsets.all(md);
  static const EdgeInsets allLg = EdgeInsets.all(lg);
  static const EdgeInsets allXl = EdgeInsets.all(xl);

  static const EdgeInsets symXs = EdgeInsets.symmetric(horizontal: xs, vertical: xs);
  static const EdgeInsets symSm = EdgeInsets.symmetric(horizontal: sm, vertical: sm);
  static const EdgeInsets symMd = EdgeInsets.symmetric(horizontal: md, vertical: md);
  static const EdgeInsets symLg = EdgeInsets.symmetric(horizontal: lg, vertical: lg);
  static const EdgeInsets symXl = EdgeInsets.symmetric(horizontal: xl, vertical: xl);

  static const EdgeInsets horizXs = EdgeInsets.symmetric(horizontal: xs);
  static const EdgeInsets horizSm = EdgeInsets.symmetric(horizontal: sm);
  static const EdgeInsets horizMd = EdgeInsets.symmetric(horizontal: md);
  static const EdgeInsets horizLg = EdgeInsets.symmetric(horizontal: lg);
  static const EdgeInsets horizXl = EdgeInsets.symmetric(horizontal: xl);

  static const EdgeInsets vertXs = EdgeInsets.symmetric(vertical: xs);
  static const EdgeInsets vertSm = EdgeInsets.symmetric(vertical: sm);
  static const EdgeInsets vertMd = EdgeInsets.symmetric(vertical: md);
  static const EdgeInsets vertLg = EdgeInsets.symmetric(vertical: lg);
  static const EdgeInsets vertXl = EdgeInsets.symmetric(vertical: xl);
}
