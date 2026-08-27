import 'package:flutter/material.dart';

/// City Mobile — motion design system.
/// Controlled, premium easing curves tuned for 60–120 fps.
class Motion {
  Motion._();

  /// Micro tap feedback (buttons, chips).
  static const Duration feedback = Duration(milliseconds: 100);

  /// Button press.
  static const Duration press = Duration(milliseconds: 140);

  /// Card press.
  static const Duration cardPress = Duration(milliseconds: 160);

  /// Screen transition.
  static const Duration screen = Duration(milliseconds: 320);

  /// Bottom sheet spring-up.
  static const Duration sheet = Duration(milliseconds: 380);

  /// List item entrance.
  static const Duration listItem = Duration(milliseconds: 260);

  /// Success moment.
  static const Duration success = Duration(milliseconds: 700);

  /// Fast, confident deceleration (approximation of easeOutExpo).
  static const Curve fastOut =
      Cubic(0.16, 1, 0.3, 1);

  /// Smooth energetic ease (easeInOutCubic).
  static const Curve smooth =
      Cubic(0.65, 0, 0.35, 1);

  /// Soft premium easing for sheets.
  static const Curve sheetEase =
      Cubic(0.32, 0.72, 0.24, 1.04);
}
