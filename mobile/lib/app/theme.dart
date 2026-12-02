import 'package:flutter/material.dart';

import '../core/l10n/locale_support.dart';

/// Calm, high-contrast healthcare design tokens for Yaadasht.
abstract final class YaadashtColors {
  static const Color primary = Color(0xFF0F6B66);
  static const Color primaryDark = Color(0xFF0A4D49);
  static const Color primaryContainer = Color(0xFFD7EFEA);
  static const Color onPrimaryContainer = Color(0xFF083A37);

  static const Color secondary = Color(0xFF2D5F7C);
  static const Color secondaryContainer = Color(0xFFDCEBF4);

  static const Color background = Color(0xFFF6F8F7);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceMuted = Color(0xFFEDF2F0);
  static const Color border = Color(0xFFD2DEDC);

  static const Color textPrimary = Color(0xFF14211F);
  static const Color textSecondary = Color(0xFF475B58);

  static const Color warningBg = Color(0xFFFEF3C7);
  static const Color warningText = Color(0xFF92400E);
  static const Color warningBorder = Color(0xFFF59E0B);

  static const Color error = Color(0xFFB91C1C);
  static const Color errorBg = Color(0xFFFEE2E2);
}

abstract final class YaadashtTheme {
  static ThemeData build({
    required Locale locale,
    required bool largeTextEnabled,
  }) {
    final isRtl = AppLocaleCodes.isRtl(locale);
    final fontFamily = isRtl ? 'NotoNaskhArabic' : null;
    final scale = largeTextEnabled ? 1.12 : 1.0;
    final lineHeight = isRtl ? 1.55 : 1.35;

    final colorScheme = ColorScheme.fromSeed(
      seedColor: YaadashtColors.primary,
      primary: YaadashtColors.primary,
      onPrimary: Colors.white,
      primaryContainer: YaadashtColors.primaryContainer,
      onPrimaryContainer: YaadashtColors.onPrimaryContainer,
      secondary: YaadashtColors.secondary,
      secondaryContainer: YaadashtColors.secondaryContainer,
      surface: YaadashtColors.surface,
      error: YaadashtColors.error,
    );

    final baseTextTheme = ThemeData(
      useMaterial3: true,
      fontFamily: fontFamily,
    ).textTheme;

    TextStyle sized(
      TextStyle? base,
      double size, {
      FontWeight weight = FontWeight.w400,
      Color color = YaadashtColors.textPrimary,
    }) {
      return (base ?? const TextStyle()).copyWith(
        fontFamily: fontFamily,
        fontSize: size * scale,
        fontWeight: weight,
        color: color,
        height: lineHeight,
      );
    }

    final textTheme = baseTextTheme.copyWith(
      headlineMedium: sized(
        baseTextTheme.headlineMedium,
        24,
        weight: FontWeight.w700,
      ),
      headlineSmall: sized(
        baseTextTheme.headlineSmall,
        21,
        weight: FontWeight.w700,
      ),
      titleLarge: sized(baseTextTheme.titleLarge, 19, weight: FontWeight.w600),
      titleMedium: sized(baseTextTheme.titleMedium, 17, weight: FontWeight.w600),
      bodyLarge: sized(baseTextTheme.bodyLarge, 17),
      bodyMedium: sized(
        baseTextTheme.bodyMedium,
        15,
        color: YaadashtColors.textSecondary,
      ),
      labelLarge: sized(baseTextTheme.labelLarge, 16, weight: FontWeight.w600),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      fontFamily: fontFamily,
      scaffoldBackgroundColor: YaadashtColors.background,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: YaadashtColors.surface,
        foregroundColor: YaadashtColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 1,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
      ),
      cardTheme: CardTheme(
        color: YaadashtColors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: YaadashtColors.border, width: 1.2),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 56),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 56),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          side: const BorderSide(color: YaadashtColors.primary, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 48),
          textStyle: textTheme.labelLarge,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: YaadashtColors.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: YaadashtColors.border, width: 1.4),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: YaadashtColors.border, width: 1.4),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: YaadashtColors.primary, width: 2),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: YaadashtColors.border,
        thickness: 1,
      ),
    );
  }
}
