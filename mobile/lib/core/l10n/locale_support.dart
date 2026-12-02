import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

/// Supported language codes for Yaadasht.
abstract final class AppLocaleCodes {
  static const String english = 'en';
  static const String urdu = 'ur';
  static const String sindhi = 'sd';

  static const List<Locale> supportedLocales = [
    Locale(english),
    Locale(urdu),
    Locale(sindhi),
  ];

  static bool isRtl(Locale locale) {
    return locale.languageCode == urdu || locale.languageCode == sindhi;
  }

  static Locale fromCode(String? code) {
    return switch (code) {
      urdu => const Locale(urdu),
      sindhi => const Locale(sindhi),
      _ => const Locale(english),
    };
  }
}

/// Delegates Material localizations for Sindhi (`sd`) to Urdu RTL defaults
/// without duplicating a full MaterialLocalizations implementation.
class SindhiMaterialFallbackDelegate
    extends LocalizationsDelegate<MaterialLocalizations> {
  const SindhiMaterialFallbackDelegate();

  @override
  bool isSupported(Locale locale) =>
      locale.languageCode == AppLocaleCodes.sindhi;

  @override
  Future<MaterialLocalizations> load(Locale locale) {
    return GlobalMaterialLocalizations.delegate.load(
      const Locale(AppLocaleCodes.urdu),
    );
  }

  @override
  bool shouldReload(covariant SindhiMaterialFallbackDelegate old) => false;
}

/// Delegates Cupertino localizations for Sindhi (`sd`) to Urdu RTL defaults.
class SindhiCupertinoFallbackDelegate
    extends LocalizationsDelegate<CupertinoLocalizations> {
  const SindhiCupertinoFallbackDelegate();

  @override
  bool isSupported(Locale locale) =>
      locale.languageCode == AppLocaleCodes.sindhi;

  @override
  Future<CupertinoLocalizations> load(Locale locale) {
    return GlobalCupertinoLocalizations.delegate.load(
      const Locale(AppLocaleCodes.urdu),
    );
  }

  @override
  bool shouldReload(covariant SindhiCupertinoFallbackDelegate old) => false;
}

/// Delegates Widgets text-direction localizations for Sindhi (`sd`) to RTL.
class SindhiWidgetsFallbackDelegate
    extends LocalizationsDelegate<WidgetsLocalizations> {
  const SindhiWidgetsFallbackDelegate();

  @override
  bool isSupported(Locale locale) =>
      locale.languageCode == AppLocaleCodes.sindhi;

  @override
  Future<WidgetsLocalizations> load(Locale locale) {
    return GlobalWidgetsLocalizations.delegate.load(
      const Locale(AppLocaleCodes.urdu),
    );
  }

  @override
  bool shouldReload(covariant SindhiWidgetsFallbackDelegate old) => false;
}
