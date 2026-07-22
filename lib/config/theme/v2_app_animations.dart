import 'package:flutter/animation.dart';

class V2AppAnimations {
  V2AppAnimations._();

  static const Duration fast = Duration(milliseconds: 150);
  static const Duration medium = Duration(milliseconds: 250);
  static const Duration slow = Duration(milliseconds: 350);
  static const Duration pageTransition = Duration(milliseconds: 300);

  static final Curve decelerate = Curves.decelerate;
  static final Curve fastOutSlowIn = Curves.fastOutSlowIn;
  static final Curve easeInOut = Curves.easeInOut;
}
