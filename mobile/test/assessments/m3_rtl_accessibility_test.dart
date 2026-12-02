import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yaadasht_app/app/app.dart';
import 'package:yaadasht_app/core/database/app_database.dart';
import 'package:yaadasht_app/core/database/profile_repository.dart';
import 'package:yaadasht_app/core/providers/app_providers.dart';

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  Future<({AppDatabase db, SharedPreferences prefs})> setupProfileEnv(
    String locale, {
    bool largeText = true,
  }) async {
    SharedPreferences.setMockInitialValues({
      PrefKeys.onboardingDone: true,
      PrefKeys.activeProfileId: 'p-a11y-$locale',
      PrefKeys.localeCode: locale,
    });
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    await ProfileRepository(db).createProfile(
      id: 'p-a11y-$locale',
      displayName: 'Test $locale',
      role: 'older_adult',
      ageBracket: '70_79',
      preferredLocale: locale,
      largeTextEnabled: largeText,
    );
    return (db: db, prefs: prefs);
  }

  Widget buildApp(AppDatabase db, SharedPreferences prefs, int seed) {
    return ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        appDatabaseProvider.overrideWithValue(db),
        trialSeedFactoryProvider.overrideWithValue(() => seed),
      ],
      child: const YaadashtApp(),
    );
  }

  Future<void> unmountFlush(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 20));
  }

  void expectMinTouchTarget(WidgetTester tester, Finder finder) {
    final size = tester.getSize(finder);
    expect(size.width, greaterThanOrEqualTo(48.0));
    expect(size.height, greaterThanOrEqualTo(48.0));
  }

  testWidgets(
    'M3 activities render without overflow on 360x640 with large text across en, ur, and sd and isolate LTR stimuli',
    (tester) async {
      // Compact 360x640 phone screen.
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      // Capture any RenderFlex overflow or layout FlutterErrors.
      final layoutErrors = <FlutterErrorDetails>[];
      final originalOnError = FlutterError.onError;
      FlutterError.onError = (details) {
        layoutErrors.add(details);
        originalOnError?.call(details);
      };
      addTearDown(() => FlutterError.onError = originalOnError);

      // 1. English 360x640 + largeText: check categories -> E1/E2/V1/V2 touch targets >=48dp.
      final enEnv = await setupProfileEnv('en', largeText: true);
      addTearDown(enEnv.db.close);
      await tester.pumpWidget(buildApp(enEnv.db, enEnv.prefs, 42));
      await tester.pumpAndSettle();

      final actEn = find.text('Cognitive Activities');
      await tester.ensureVisible(actEn);
      await tester.tap(actEn);
      await tester.pumpAndSettle();
      expect(find.text('Executive Function'), findsOneWidget);
      expect(find.text('Visuospatial Function'), findsOneWidget);

      // Check E1 instructions + active trial touch targets.
      final e1Card = find.text('Alternating Cue-Rule Check');
      await tester.ensureVisible(e1Card);
      await tester.tap(e1Card);
      await tester.pumpAndSettle();

      final pCircle = find.byKey(const ValueKey('practice_cue_choice_circle'));
      await tester.ensureVisible(pCircle);
      expectMinTouchTarget(tester, pCircle);
      await tester.tap(pCircle);
      await tester.pumpAndSettle();
      final pSmall = find.byKey(const ValueKey('practice_cue_choice_small'));
      await tester.ensureVisible(pSmall);
      await tester.tap(pSmall);
      await tester.pumpAndSettle();
      final beginE1 = find.text('Begin Activity');
      await tester.ensureVisible(beginE1);
      await tester.tap(beginE1);
      await tester.pumpAndSettle();

      expectMinTouchTarget(tester, find.byKey(const ValueKey('cue_choice_circle')));
      expectMinTouchTarget(tester, find.byKey(const ValueKey('cue_choice_square')));
      await unmountFlush(tester);

      // 2. Urdu RTL (ur) 360x640 + largeText: verify RTL shell + explicit LTR E2 sequencing grid.
      final urEnv = await setupProfileEnv('ur', largeText: true);
      addTearDown(urEnv.db.close);
      await tester.pumpWidget(buildApp(urEnv.db, urEnv.prefs, 77));
      await tester.pumpAndSettle();

      final actUr = find.text('ذہنی سرگرمیاں');
      await tester.ensureVisible(actUr);
      await tester.tap(actUr);
      await tester.pumpAndSettle();
      expect(find.text('اصول کے مطابق ترتیب دہی'), findsOneWidget);

      final e2UrCard = find.text('اصول کے مطابق ترتیب دہی');
      await tester.ensureVisible(e2UrCard);
      await tester.tap(e2UrCard);
      await tester.pumpAndSettle();

      expect(
        tester
            .widgetList<Directionality>(find.byType(Directionality))
            .any((d) => d.textDirection == TextDirection.rtl),
        isTrue,
      );

      // E2 practice tiles must sit inside an explicit LTR Directionality.
      final seqPracticeTile = find.byKey(const ValueKey('practice_seq_tile_1'));
      await tester.ensureVisible(seqPracticeTile);
      final seqPracticeDirs =
          tester
              .widgetList<Directionality>(
                find.ancestor(
                  of: seqPracticeTile,
                  matching: find.byType(Directionality),
                ),
              )
              .toList();
      expect(seqPracticeDirs.first.textDirection, TextDirection.ltr);
      expectMinTouchTarget(tester, seqPracticeTile);

      await tester.tap(find.byKey(const ValueKey('practice_seq_tile_1')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('practice_seq_tile_2')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('practice_seq_tile_3')));
      await tester.pumpAndSettle();

      final beginE2Ur = find.byIcon(Icons.play_arrow_rounded);
      await tester.ensureVisible(beginE2Ur);
      await tester.tap(beginE2Ur);
      await tester.pumpAndSettle();

      final activeSeqTile = find.byKey(const ValueKey('seq_tile_1'));
      expectMinTouchTarget(tester, activeSeqTile);
      final activeSeqDirs =
          tester
              .widgetList<Directionality>(
                find.ancestor(
                  of: activeSeqTile,
                  matching: find.byType(Directionality),
                ),
              )
              .toList();
      expect(activeSeqDirs.first.textDirection, TextDirection.ltr);

      await unmountFlush(tester);

      // 3. Sindhi RTL (sd) 360x640 + largeText: verify V1 matrix LTR + V2 rotation LTR + CustomPaint.
      final sdEnv = await setupProfileEnv('sd', largeText: true);
      addTearDown(sdEnv.db.close);
      await tester.pumpWidget(buildApp(sdEnv.db, sdEnv.prefs, 2025));
      await tester.pumpAndSettle();

      final actSd = find.text('ذهني سرگرميون');
      await tester.ensureVisible(actSd);
      await tester.tap(actSd);
      await tester.pumpAndSettle();
      final v2SdCard = find.text('۲ڊي شڪل موڙ ۽ سڃاڻپ');
      await tester.ensureVisible(v2SdCard);
      await tester.tap(v2SdCard);
      await tester.pumpAndSettle();

      expect(
        tester
            .widgetList<Directionality>(find.byType(Directionality))
            .any((d) => d.textDirection == TextDirection.rtl),
        isTrue,
      );

      final rotOption0 = find.byKey(const ValueKey('practice_rot_option_0'));
      await tester.ensureVisible(rotOption0);
      expectMinTouchTarget(tester, rotOption0);
      final rotPracticeDirs =
          tester
              .widgetList<Directionality>(
                find.ancestor(
                  of: rotOption0,
                  matching: find.byType(Directionality),
                ),
              )
              .toList();
      expect(rotPracticeDirs.first.textDirection, TextDirection.ltr);

      final rotOption1 = find.byKey(const ValueKey('practice_rot_option_1'));
      await tester.ensureVisible(rotOption1);
      await tester.tap(rotOption1);
      await tester.pumpAndSettle();
      final beginV2Sd = find.byIcon(Icons.play_arrow_rounded);
      await tester.ensureVisible(beginV2Sd);
      await tester.tap(beginV2Sd);
      await tester.pumpAndSettle();

      final activeRotOption = find.byKey(const ValueKey('vis_rot_option_0'));
      expectMinTouchTarget(tester, activeRotOption);
      final activeRotDirs =
          tester
              .widgetList<Directionality>(
                find.ancestor(
                  of: activeRotOption,
                  matching: find.byType(Directionality),
                ),
              )
              .toList();
      expect(activeRotDirs.first.textDirection, TextDirection.ltr);

      await unmountFlush(tester);

      // 4. Sindhi RTL (sd) 360x640 + largeText on V1 Pattern Matrix: verify LTR grid & >=48dp cells.
      final sdV1Env = await setupProfileEnv('sd', largeText: true);
      addTearDown(sdV1Env.db.close);
      await tester.pumpWidget(buildApp(sdV1Env.db, sdV1Env.prefs, 314));
      await tester.pumpAndSettle();

      final actSd2 = find.text('ذهني سرگرميون');
      await tester.ensureVisible(actSd2);
      await tester.tap(actSd2);
      await tester.pumpAndSettle();
      final v1SdCard = find.text('گرڊ پيٽرن يادگيري');
      await tester.ensureVisible(v1SdCard);
      await tester.tap(v1SdCard);
      await tester.pumpAndSettle();

      await tester.pump(const Duration(milliseconds: 4050));
      await tester.pumpAndSettle();
      final practiceMatrixCell0 = find.byKey(
        const ValueKey('practice_matrix_cell_0'),
      );
      await tester.ensureVisible(practiceMatrixCell0);
      expectMinTouchTarget(tester, practiceMatrixCell0);
      final matrixPracticeDirs =
          tester
              .widgetList<Directionality>(
                find.ancestor(
                  of: practiceMatrixCell0,
                  matching: find.byType(Directionality),
                ),
              )
              .toList();
      expect(matrixPracticeDirs.first.textDirection, TextDirection.ltr);

      await tester.tap(practiceMatrixCell0);
      await tester.pump();
      final practiceMatrixCell3 = find.byKey(
        const ValueKey('practice_matrix_cell_3'),
      );
      await tester.ensureVisible(practiceMatrixCell3);
      await tester.tap(practiceMatrixCell3);
      await tester.pumpAndSettle();
      final confirmPracticeV1 = find.byType(FilledButton).first;
      await tester.ensureVisible(confirmPracticeV1);
      await tester.tap(confirmPracticeV1);
      await tester.pumpAndSettle();

      final beginV1Sd = find.byIcon(Icons.play_arrow_rounded);
      await tester.ensureVisible(beginV1Sd);
      await tester.tap(beginV1Sd);
      await tester.pumpAndSettle();

      // Study (4000ms) -> retention (1000ms) -> active grid cells.
      await tester.pump(const Duration(milliseconds: 4050));
      await tester.pump(const Duration(milliseconds: 1050));
      await tester.pumpAndSettle();

      final activeMatrixCell = find.byKey(const ValueKey('matrix_cell_0'));
      expectMinTouchTarget(tester, activeMatrixCell);
      final activeMatrixDirs =
          tester
              .widgetList<Directionality>(
                find.ancestor(
                  of: activeMatrixCell,
                  matching: find.byType(Directionality),
                ),
              )
              .toList();
      expect(activeMatrixDirs.first.textDirection, TextDirection.ltr);

      await unmountFlush(tester);

      expect(
        layoutErrors,
        isEmpty,
        reason: 'Expected zero RenderFlex overflow or layout errors.',
      );
    },
  );
}
