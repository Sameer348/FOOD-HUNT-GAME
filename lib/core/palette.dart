import 'package:flutter/material.dart';

/// Brand colours plus the food/ant colours (index = colour id in level data).
abstract final class AppColors {
  static const purple = Color(0xFF7B4DFF);
  static const pink = Color(0xFFFF55A5);
  static const blue = Color(0xFF38BDF8);
  static const yellow = Color(0xFFFFD447);
  static const green = Color(0xFF45D483);
  static const orange = Color(0xFFFF9638);
  static const red = Color(0xFFFF4D5E);
  static const brown = Color(0xFFA0673F);
  static const background = Color(0xFFFFF7EB);
  static const dark = Color(0xFF29243A);

  /// Order matches the letters in food templates: P K B Y G O R N.
  static const food = [purple, pink, blue, yellow, green, orange, red, brown];
  static const names = ['Purple', 'Pink', 'Blue', 'Yellow', 'Green', 'Orange', 'Red', 'Brown'];

  static const bgGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFFFF7EB), Color(0xFFFFE6F1), Color(0xFFE9E1FF)],
  );
}
