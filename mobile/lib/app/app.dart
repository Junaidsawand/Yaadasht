import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/l10n/app_localizations.dart';
import '../core/l10n/locale_support.dart';
import '../core/providers/app_providers.dart';
import 'router.dart';
import 'theme.dart';

class YaadashtApp extends ConsumerWidget {
  const YaadashtApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);
    final largeText = ref.watch(largeTextProvider);
    final router = ref.watch(appRouterProvider);
    final isRtl = AppLocaleCodes.isRtl(locale);

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) => AppLocalizations.of(context).appName,
      locale: locale,
      supportedLocales: AppLocaleCodes.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        SindhiMaterialFallbackDelegate(),
        SindhiCupertinoFallbackDelegate(),
        SindhiWidgetsFallbackDelegate(),
      ],
      theme: YaadashtTheme.build(locale: locale, largeTextEnabled: largeText),
      routerConfig: router,
      builder: (context, child) {
        return Directionality(
          textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }
}
