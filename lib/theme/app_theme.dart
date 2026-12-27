import 'package:material_ui/material_ui.dart';

class AppColors {
  AppColors._();

  static const Color bg = Color(0xFF0A0E17);
  static const Color surface = Color(0xFF111827);
  static const Color surfaceAlt = Color(0xFF182235);
  static const Color surfaceElevated = Color(0xFF1E2B42);
  static const Color border = Color(0xFF26334D);
  static const Color borderSoft = Color(0xFF1C273D);

  static const Color textPrimary = Color(0xFFF1F5F9);
  static const Color textSecondary = Color(0xFF94A3B8);
  static const Color textMuted = Color(0xFF64748B);

  static const Color emerald = Color(0xFF10B981);
  static const Color emeraldSoft = Color(0xFF064E3B);
  static const Color cyan = Color(0xFF38BDF8);
  static const Color cyanSoft = Color(0xFF0C4A6E);
  static const Color amber = Color(0xFFF59E0B);
  static const Color amberSoft = Color(0xFF78350F);
  static const Color red = Color(0xFFEF4444);
  static const Color redSoft = Color(0xFF7F1D1D);
  static const Color violet = Color(0xFF8B5CF6);
  static const Color violetSoft = Color(0xFF4C1D95);
  static const Color pink = Color(0xFFEC4899);
}

class AppTheme {
  AppTheme._();

  static ThemeData dark() {
    final colorScheme = const ColorScheme.dark(
      primary: AppColors.emerald,
      onPrimary: Color(0xFF052E16),
      secondary: AppColors.cyan,
      onSecondary: Color(0xFF082F49),
      surface: AppColors.surface,
      onSurface: AppColors.textPrimary,
      error: AppColors.red,
      onError: Colors.white,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.bg,
      cardColor: AppColors.surface,
      dividerColor: AppColors.borderSoft,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.bg,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: const Color(0xFF0D1320),
        indicatorColor: AppColors.emerald.withValues(alpha: 0.16),
        surfaceTintColor: Colors.transparent,
        height: 68,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 10.5,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? AppColors.emerald : AppColors.textMuted,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 21,
            color: selected ? AppColors.emerald : AppColors.textMuted,
          );
        }),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.surfaceElevated,
        contentTextStyle: const TextStyle(color: AppColors.textPrimary, fontSize: 13),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: AppColors.border),
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
