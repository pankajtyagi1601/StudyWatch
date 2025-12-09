// lib/constants/app_constants.dart

import 'package:flutter/material.dart';

/// App-wide constants for colors, sizes, and durations
class AppConstants {
  // Private constructor to prevent instantiation
  AppConstants._();

  // ==================== COLORS ====================
  
  /// Primary green color (buttons, accents)
  static const Color primaryGreen = Color(0xFF0a7e3e);
  
  /// Secondary orange color (pause, warnings)
  static const Color secondaryOrange = Color(0xFFFF7518);
  
  /// Gold color (goal achieved)
  static const Color gold = Color(0xFFFFD700);
  
  /// Dark red (delete, errors)
  static const Color darkRed = Color(0xFF8b1a1a);
  
  /// Background colors
  static const Color backgroundBlack = Colors.black;
  static const Color backgroundDark = Color(0xFF1a1a1a);
  static const Color backgroundMedium = Color(0xFF2a2a2a);
  
  /// Border colors
  static const Color borderDark = Color(0xFF333333);
  static const Color borderWhite10 = Color(0x1AFFFFFF); // 10% opacity
  static const Color borderWhite44 = Color(0x70FFFFFF); // 44% opacity
  
  /// Text colors
  static const Color textWhite = Colors.white;
  static const Color textGray = Color(0xFF888888);
  static const Color textGrayLight = Color(0xFF666666);
  static const Color textGrayLight2 = Color.fromARGB(255, 60, 60, 60);
  static const Color textGrayLighter = Color(0xFFCCCCCC);
  static const Color textBeige = Color(0xFFb9afaf);
  
  // ==================== SIZES ====================
  
  /// Border radius
  static const double radiusSmall = 4.0;
  static const double radiusMedium = 12.0;
  static const double radiusLarge = 16.0;
  static const double radiusCircular = 20.0;
  
  /// Control button size (timer screen)
  static const double controlButtonSize = 85.0;
  
  /// Border widths
  static const double borderThin = 1.0;
  static const double borderMedium = 2.0;
  
  // ==================== DURATIONS ====================
  
  /// Timer update interval (10 milliseconds)
  static const Duration timerInterval = Duration(milliseconds: 10);
  
  // ==================== VALIDATION ====================
  
  /// Maximum daily goal in minutes (24 hours)
  static const int maxDailyGoalMinutes = 1440;
  
  /// Minimum daily goal in minutes
  static const int minDailyGoalMinutes = 1;
  
  /// Session duration validation tolerance (1 second)
  static const int durationToleranceMs = 1000;
}