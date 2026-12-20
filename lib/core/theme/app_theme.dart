import 'package:flutter/material.dart';

/// Design tokens taken from the Figma file.
class AppColors {
  const AppColors._();

  static const primary = Color(0xFF0B4AA2);
  static const background = Color(0xFFF4F6FA);
  static const surface = Colors.white;
  static const muted = Color(0xFFF1F3F7);
  static const border = Color(0xFFE5E7EB);
  static const textPrimary = Color(0xFF14171F);
  static const textSecondary = Color(0xFF6B7280);
  static const dark = Color(0xFF1A1C1E);
  static const warning = Color(0xFFF5B800);
  static const warningSoft = Color(0xFFFFF4CC);
  static const danger = Color(0xFFC62828);
  static const dangerSoft = Color(0xFFFDE8E8);
  static const success = Color(0xFF12945F);
}

class AppText {
  const AppText._();

  static const label = TextStyle(
    fontSize: 10,
    fontWeight: FontWeight.w700,
    letterSpacing: 1.1,
    color: AppColors.textSecondary,
  );
  static const title = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );
  static const body = TextStyle(
    fontSize: 13,
    height: 1.4,
    color: AppColors.textSecondary,
  );
  static const mono = TextStyle(
    fontFamily: 'monospace',
    fontSize: 11,
    color: AppColors.textSecondary,
  );
}

ThemeData buildAppTheme() {
  final scheme = ColorScheme.fromSeed(seedColor: AppColors.primary)
      .copyWith(primary: AppColors.primary, surface: AppColors.surface);

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.background,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.background,
      foregroundColor: AppColors.textPrimary,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: AppColors.surface,
      indicatorColor: AppColors.primary,
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          color: states.contains(WidgetState.selected)
              ? Colors.white
              : AppColors.textSecondary,
        ),
      ),
    ),
  );
}