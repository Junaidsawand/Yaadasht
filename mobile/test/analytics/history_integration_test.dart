import 'dart:convert';

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yaadasht_app/app/app.dart';
import 'package:yaadasht_app/core/database/app_database.dart';
import 'package:yaadasht_app/core/database/profile_repository.dart';
import 'package:yaadasht_app/core/providers/app_providers.dart';
import 'package:yaadasht_app/features/assessments/executive/executive_trial_generator.dart';
import 'package:yaadasht_app/features/assessments/shared/assessment_models.dart';

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  Future<void> seedCompletedE1Session(
    AppDatabase db, {
    required String profileId,
    required String sessionId,
    required SessionPlan plan,
    required int startedAt,
    required bool assisted,
    required String locale,
    required int rtMs,
    bool durationMismatch = false,
  }) async {
    await db.into(db.assessmentSessions).insert(
      AssessmentSessionsCompanion.insert(
        id: sessionId,
        profileId: profileId,
        assessmentTypeId: 'executive',
        activityCode: Value(plan.activityCode),
        activityVersion: Value(plan.activityVersion),
        trialSeed: Value(plan.trialSeed),
        sessionPlanJson: Value(plan.toJsonString()),
        activeElapsedMs: const Value(12000),
        localeUsed: locale,
        assistedByCaregiver: Value(assisted),
        status: const Value('completed'),
        startedAt: startedAt,
        completedAt: Value(startedAt + 12000),
        totalDurationMs: Value(durationMismatch ? 18000 : 12000),
      ),
    );
    await db.batch((batch) {
      batch.insertAll(db.assessmentResponses, [
        for (final t in plan.trials)
          AssessmentResponsesCompanion.insert(
            id: '${sessionId}_${t.sequenceOrder}',
            sessionId: sessionId,
            trialKey: t.trialKey,
            sequenceOrder: t.sequenceOrder,
            attemptNumber: const Value(1),
            isCorrect: true,
            isMissed: const Value(false),
            responseTimeMs: rtMs,
            responsePayloadJson: Value(
              jsonEncode({
                'tier': t.tier,
                'transitionType': t.payload['transitionType'],
                'selectedChoice': t.payload['expectedChoice'],
              }),
            ),
            respondedAt: startedAt + 500 + t.sequenceOrder * 500,
          ),
      ]);
    });
  }

  for (final code in const ['en', 'ur', 'sd']) {
    testWidgets(
      'navigates from Dashboard to History Analytics in locale=$code on 360x640 largeText with domain overview, metrics, explanations, and zero overflow',
      (tester) async {
        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final errors = <FlutterErrorDetails>[];
        final prevErr = FlutterError.onError;
        FlutterError.onError = (d) => errors.add(d);
        addTearDown(() => FlutterError.onError = prevErr);

        SharedPreferences.setMockInitialValues({
          PrefKeys.onboardingDone: true,
          PrefKeys.activeProfileId: 'p-int-$code',
          PrefKeys.localeCode: code,
        });
        final prefs = await SharedPreferences.getInstance();
        final db = AppDatabase.forTesting(NativeDatabase.memory());
        addTearDown(db.close);

        await ProfileRepository(db).createProfile(
          id: 'p-int-$code',
          displayName: 'Tariq $code',
          role: 'older_adult',
          preferredLocale: code,
          largeTextEnabled: true,
        );

        final pA = ExecutiveTrialGenerator.generateCueSwitchPlan(2);
        final pB = ExecutiveTrialGenerator.generateCueSwitchPlan(3);
        await seedCompletedE1Session(
          db,
          profileId: 'p-int-$code',
          sessionId: 's1-$code',
          plan: pA,
          startedAt: 10000,
          assisted: true,
          locale: code,
          rtMs: 1100,
          durationMismatch: true,
        );
        await seedCompletedE1Session(
          db,
          profileId: 'p-int-$code',
          sessionId: 's2-$code',
          plan: pB,
          startedAt: 50000,
          assisted: false,
          locale: code,
          rtMs: 900,
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              sharedPreferencesProvider.overrideWithValue(prefs),
              appDatabaseProvider.overrideWithValue(db),
            ],
            child: const YaadashtApp(),
          ),
        );
        await tester.pumpAndSettle();

        // Navigate first to Profile Analytics Dashboard (/analytics), then link through to History (/history).
        final analyticsCardIcon = find.byIcon(Icons.insights_rounded);
        await tester.ensureVisible(analyticsCardIcon);
        await tester.pumpAndSettle();
        await tester.tap(analyticsCardIcon);
        await tester.pumpAndSettle();

        expect(find.text('Tariq $code'), findsOneWidget);
        if (code == 'en') {
          expect(find.text('Profile Analytics'), findsOneWidget);
          expect(find.text('Assessment Overview'), findsOneWidget);
          expect(find.text('Domain Overview'), findsOneWidget);
          expect(find.text('Activity Performance Overview'), findsOneWidget);
          expect(find.text('Recent Assessment Activity'), findsOneWidget);
          expect(find.text('Progress & Comparability'), findsOneWidget);
        }

        // Follow the Recent Assessment Activity link into Detailed History.
        final viewHistoryIcon = find.byIcon(Icons.history_rounded);
        await tester.ensureVisible(viewHistoryIcon);
        await tester.pumpAndSettle();
        await tester.tap(viewHistoryIcon);
        await tester.pumpAndSettle();

        // Verifies Domain Overview, Session cards, and Expandable Explanations render without overflow.
        expect(find.text('Tariq $code'), findsOneWidget);
        expect(find.byType(ExpansionTile), findsNWidgets(2));

        // Expand latest session's Explanations & Data Quality section.
        final firstExpTile = find.byType(ExpansionTile).first;
        await tester.ensureVisible(firstExpTile);
        await tester.pumpAndSettle();
        await tester.tap(firstExpTile);
        await tester.pumpAndSettle();

        if (code == 'en') {
          expect(find.text('Domain Overview'), findsOneWidget);
          expect(find.textContaining('caregiver-assisted'), findsWidgets);
        }

        expect(
          errors,
          isEmpty,
          reason:
              'Layout/overflow errors in $code: ${errors.map((e) => e.exceptionAsString()).join('; ')}',
        );

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(milliseconds: 20));
      },
    );
  }
}
