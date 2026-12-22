import 'package:material_ui/material_ui.dart';

abstract final class AppColors {
  static const background = Color(0xFFF7F3EF);
  static const surface = Color(0xFFFFFFFF);
  static const cream = Color(0xFFF3E8DC);
  static const creamSoft = Color(0xFFFAF5EF);
  static const maroon = Color(0xFF7A1F2D);
  static const maroonDark = Color(0xFF5E1622);
  static const gold = Color(0xFFD9962E);
  static const green = Color(0xFF3F8F5B);
  static const purple = Color(0xFF6B4FA3);
  static const textPrimary = Color(0xFF2B211D);
  static const textMuted = Color(0xFF7B6F69);
  static const border = Color(0xFFEDE3DA);
  static const shadow = Color(0x1F3D2B22);
}

abstract final class AppText {
  static const serif = 'PlayfairDisplay';
  static const sans = 'Inter';

  static TextStyle heading({
    double size = 26,
    FontWeight weight = FontWeight.w700,
    Color color = AppColors.textPrimary,
    double? height,
    double? letterSpacing,
  }) => TextStyle(
    fontFamily: serif,
    fontSize: size,
    fontWeight: weight,
    color: color,
    height: height ?? 1.15,
    letterSpacing: letterSpacing,
  );

  static TextStyle body({
    double size = 14,
    FontWeight weight = FontWeight.w400,
    Color color = AppColors.textPrimary,
    double? height,
    double? letterSpacing,
  }) => TextStyle(
    fontFamily: sans,
    fontSize: size,
    fontWeight: weight,
    color: color,
    height: height ?? 1.4,
    letterSpacing: letterSpacing,
  );
}

abstract final class AppTheme {
  static ThemeData get light {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: AppColors.maroon,
          brightness: Brightness.light,
        ).copyWith(
          primary: AppColors.maroon,
          onPrimary: Colors.white,
          secondary: AppColors.gold,
          onSecondary: AppColors.textPrimary,
          surface: AppColors.surface,
          onSurface: AppColors.textPrimary,
          error: const Color(0xFFB3261E),
        );

    final baseText = Typography.material2021().black.apply(
      fontFamily: AppText.sans,
      bodyColor: AppColors.textPrimary,
      displayColor: AppColors.textPrimary,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.background,
      fontFamily: AppText.sans,
      textTheme: baseText.copyWith(
        displayLarge: AppText.heading(size: 34, weight: FontWeight.w800),
        displayMedium: AppText.heading(size: 30, weight: FontWeight.w800),
        displaySmall: AppText.heading(size: 26),
        headlineMedium: AppText.heading(size: 24),
        headlineSmall: AppText.heading(size: 21),
        titleLarge: AppText.heading(size: 19),
        titleMedium: AppText.body(size: 15, weight: FontWeight.w600),
        titleSmall: AppText.body(size: 13, weight: FontWeight.w600),
        bodyLarge: AppText.body(size: 15),
        bodyMedium: AppText.body(size: 14),
        bodySmall: AppText.body(size: 12, color: AppColors.textMuted),
        labelLarge: AppText.body(size: 14, weight: FontWeight.w600),
        labelMedium: AppText.body(size: 12, weight: FontWeight.w500),
        labelSmall: AppText.body(size: 11, weight: FontWeight.w500),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: AppColors.surface,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.border),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.maroon,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(54),
          elevation: 0,
          shape: const StadiumBorder(),
          textStyle: AppText.body(size: 15, weight: FontWeight.w600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.maroon,
          textStyle: AppText.body(size: 14, weight: FontWeight.w600),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        hintStyle: AppText.body(size: 14, color: AppColors.textMuted),
        prefixIconColor: AppColors.maroon,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(28),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(28),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(28),
          borderSide: const BorderSide(color: AppColors.maroon, width: 1.5),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        titleTextStyle: AppText.heading(size: 20),
        contentTextStyle: AppText.body(size: 14, color: AppColors.textMuted),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.maroonDark,
        contentTextStyle: AppText.body(size: 13, color: Colors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.border,
        thickness: 1,
        space: 1,
      ),
      splashFactory: InkSparkle.splashFactory,
    );
  }
}
