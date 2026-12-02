import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yaadasht_app/app/app.dart';
import 'package:yaadasht_app/core/database/app_database.dart';
import 'package:yaadasht_app/core/database/profile_repository.dart';
import 'package:yaadasht_app/core/l10n/app_localizations.dart';
import 'package:yaadasht_app/core/providers/app_providers.dart';
import 'package:yaadasht_app/features/analytics/analysis_result_model.dart';
import 'package:yaadasht_app/features/analytics/analytics_repository.dart';
import 'package:yaadasht_app/features/analytics/analytics_service.dart';
import 'package:yaadasht_app/features/analytics/progress_visualization_model.dart';
import 'package:yaadasht_app/features/assessments/executive/executive_trial_generator.dart';
import 'package:yaadasht_app/features/assessments/shared/assessment_models.dart';
import 'package:yaadasht_app/features/reports/pdf_export_service.dart';
import 'package:yaadasht_app/features/reports/research_pdf_generator.dart';
import 'package:yaadasht_app/features/reports/research_report_model.dart';

class _FakePdfExportService implements PdfExportService {
  _FakePdfExportService({
    required this.nextSaveResult,
    required this.nextShareResult,
  });

  bool nextSaveResult;
  bool nextShareResult;
  int saveCalls = 0;
  int shareCalls = 0;
  String? lastFilename;

  @override
  Future<bool> saveOrPrintPdf({
    required Uint8List pdfBytes,
    required String filename,
  }) async {
    saveCalls++;
    lastFilename = filename;
    return nextSaveResult;
  }

  @override
  Future<bool> sharePdf({
    required Uint8List pdfBytes,
    required String filename,
  }) async {
    shareCalls++;
    lastFilename = filename;
    return nextShareResult;
  }
}

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  Future<void> seedE1Session(
    AppDatabase db, {
    required String profileId,
    required String sessionId,
    required SessionPlan plan,
    required int startedAt,
    required int rtMs,
    String status = 'completed',
    bool assisted = false,
    bool forceZeroValidRt = false,
    String locale = 'en',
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
        status: Value(status),
        startedAt: startedAt,
        completedAt:
            status == 'completed'
                ? Value(startedAt + 12000)
                : const Value.absent(),
        totalDurationMs:
            status == 'completed' ? const Value(12000) : const Value.absent(),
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
            isCorrect: !forceZeroValidRt,
            isMissed: Value(forceZeroValidRt),
            responseTimeMs: forceZeroValidRt ? 12000 : rtMs,
            responsePayloadJson: Value(
              jsonEncode({
                'tier': t.tier,
                'transitionType': t.payload['transitionType'],
                'selectedChoice':
                    forceZeroValidRt ? null : t.payload['expectedChoice'],
                if (forceZeroValidRt) 'timeoutReason': 'timeout_no_input',
              }),
            ),
            respondedAt: startedAt + 500 + t.sequenceOrder * 500,
          ),
      ]);
    });
  }

  test(
    'ResearchReportDataBuilder preserves M4 comparability, exclusions, withheld metrics, safe filename, and offline PDF output',
    () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      await ProfileRepository(db).createProfile(
        id: 'prof_sensitive_9981',
        displayName: 'Test Participant Alpha',
        role: 'older_adult',
        preferredLocale: 'en',
        largeTextEnabled: false,
      );
      final profiles = await ProfileRepository(db).watchProfiles().first;
      final profile = profiles.single;
      final service = AnalyticsService(AnalyticsRepository(db));

      final planV1 = ExecutiveTrialGenerator.generateCueSwitchPlan(2);
      final planV2 = SessionPlan(
        activityCode: planV1.activityCode,
        activityVersion: 2,
        trialSeed: 7,
        trials: planV1.trials,
      );

      // 1 abandoned + 1 version=1 + 2 version=2 comparable sessions (one zero-RT withheld)
      await seedE1Session(
        db,
        profileId: profile.id,
        sessionId: 'rep-abandoned',
        plan: planV1,
        startedAt: 10000,
        rtMs: 1000,
        status: 'abandoned',
      );
      await seedE1Session(
        db,
        profileId: profile.id,
        sessionId: 'rep-v1',
        plan: planV1,
        startedAt: 20000,
        rtMs: 1100,
      );
      await seedE1Session(
        db,
        profileId: profile.id,
        sessionId: 'rep-v2-a',
        plan: planV2,
        startedAt: 30000,
        rtMs: 950,
        assisted: true,
      );
      await seedE1Session(
        db,
        profileId: profile.id,
        sessionId: 'rep-v2-b',
        plan: planV2,
        startedAt: 40000,
        rtMs: 0,
        forceZeroValidRt: true,
      );

      final bundle = await service.analyzeProfile(profile.id);
      final reportData = ResearchReportDataBuilder.build(
        profile: profile,
        analysis: bundle.payload,
        generatedAtEpochMs: 1796250000000,
      );

      // Privacy filename never includes displayName or sensitive text
      expect(reportData.safeFilename, startsWith('yaadasht_research_summary_'));
      expect(reportData.safeFilename, endsWith('.pdf'));
      expect(reportData.safeFilename.toLowerCase(), isNot(contains('alpha')));
      expect(
        reportData.safeFilename.toLowerCase(),
        isNot(contains('participant')),
      );

      // Overview counts match M4 exactly
      expect(reportData.overview.totalRecordedSessions, 4);
      expect(reportData.overview.validCompletedSessions, 3);
      expect(reportData.overview.incompleteOrExcludedSessions, 1);

      // Latest valid E1 session had zero valid timed RTs -> withheld metric surfaced cleanly
      final execDom = reportData.domains.firstWhere(
        (d) => d.domainId == 'executive',
      );
      final e1Act = execDom.activitySummaries.single;
      final rtRow = e1Act.metrics.firstWhere(
        (m) => m.metricId == 'session.median_rt_ms',
      );
      expect(rtRow.isAvailable, isFalse);
      expect(rtRow.withheldReasonCode, AnalyticsConstants.eligNoValidRt);

      // Progress table for E1 accuracy includes ONLY the 2 version=2 sessions, excluding 1 abandoned + 1 version=1 mismatch
      final e1AccProgress = reportData.progressSections.firstWhere(
        (p) =>
            p.activityCode == ActivityCodes.executiveCueSwitch &&
            p.metricId == 'session.scheduled_accuracy_pct',
      );
      expect(
        e1AccProgress.state,
        ProgressTrendState.comparableTrendAvailable,
      );
      expect(e1AccProgress.comparableRows.length, 2);
      expect(e1AccProgress.excludedIncompleteCount, 1);
      expect(e1AccProgress.excludedMismatchCount, 1);

      // Version invariants in metadata
      expect(
        reportData.metadata.analyticsAlgorithmVersion,
        AnalyticsConstants.analysisAlgorithmVersion,
      );
      expect(reportData.metadata.featureEngineVersion, 'descriptive_m2_v1');
      expect(reportData.metadata.configSignatureVersion, 'cfg_v1');
      expect(reportData.metadata.databaseSchemaVersion, 3);

      // Generates genuine valid PDF header bytes offline
      const generator = ResearchPdfGenerator();
      final pdfBytes = await generator.generate(
        reportData,
        language: ResearchReportLanguage.english,
      );
      expect(pdfBytes.length, greaterThan(1000));
      expect(utf8.decode(pdfBytes.take(5).toList()), '%PDF-');

      // Unsupported RTL PDF languages fail safely instead of silently emitting corrupted ligatures
      expect(
        () => generator.generate(
          reportData,
          language: ResearchReportLanguage.urdu,
        ),
        throwsUnsupportedError,
      );
      expect(
        () => generator.generate(
          reportData,
          language: ResearchReportLanguage.sindhi,
        ),
        throwsUnsupportedError,
      );
    },
  );

  for (final code in const ['en', 'ur', 'sd']) {
    testWidgets(
      'Dashboard -> Analytics -> Generate Research PDF workflow renders empty-state, language support notice, explicit save/share confirmation, and zero overflow on 360x640 largeText in locale=$code',
      (tester) async {
        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final layoutErrors = <String>[];
        final prevErr = FlutterError.onError;
        FlutterError.onError = (d) {
          layoutErrors.add(d.exceptionAsString());
          prevErr?.call(d);
        };
        addTearDown(() => FlutterError.onError = prevErr);

        SharedPreferences.setMockInitialValues({
          PrefKeys.onboardingDone: true,
          PrefKeys.activeProfileId: 'p-rep-$code',
          PrefKeys.localeCode: code,
        });
        final prefs = await SharedPreferences.getInstance();
        final db = AppDatabase.forTesting(NativeDatabase.memory());
        addTearDown(db.close);

        await ProfileRepository(db).createProfile(
          id: 'p-rep-$code',
          displayName: 'Tariq $code',
          role: 'caregiver',
          preferredLocale: code,
          largeTextEnabled: true,
        );

        final planA = ExecutiveTrialGenerator.generateCueSwitchPlan(2);
        await seedE1Session(
          db,
          profileId: 'p-rep-$code',
          sessionId: 'r1-$code',
          plan: planA,
          startedAt: 10000,
          rtMs: 1020,
          locale: code,
        );

        final fakeExporter = _FakePdfExportService(
          nextSaveResult: false,
          nextShareResult: true,
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              sharedPreferencesProvider.overrideWithValue(prefs),
              appDatabaseProvider.overrideWithValue(db),
              pdfExportServiceProvider.overrideWithValue(fakeExporter),
            ],
            child: const YaadashtApp(),
          ),
        );
        await tester.pumpAndSettle();

        // Dashboard -> Profile Analytics
        final analyticsCard = find.byIcon(Icons.insights_rounded);
        await tester.ensureVisible(analyticsCard);
        await tester.tap(analyticsCard);
        await tester.pumpAndSettle();

        // Profile Analytics -> Generate Research PDF
        final goPdfBtn = find.byKey(const ValueKey('dashboard_generate_pdf_btn'));
        await tester.ensureVisible(goPdfBtn);
        await tester.tap(goPdfBtn);
        await tester.pumpAndSettle();

        final l10n = AppLocalizations.of(
          tester.element(find.byType(Scaffold).first),
        );
        expect(find.text(l10n.reportPrivacyNoticeTitle), findsOneWidget);
        expect(find.text(l10n.reportLanguageSupportNotice), findsOneWidget);

        // Generate offline PDF
        final genBtn = find.byKey(const ValueKey('generate_research_pdf_btn'));
        await tester.ensureVisible(genBtn);
        await tester.tap(genBtn);
        await tester.pumpAndSettle();

        expect(find.text(l10n.reportGeneratedReadyTitle), findsOneWidget);
        expect(find.byKey(const ValueKey('preview_pdf_btn')), findsOneWidget);

        // Save/Print returns false -> must report canceled, never confirmed
        final saveBtn = find.byKey(const ValueKey('save_print_pdf_btn'));
        await tester.ensureVisible(saveBtn);
        await tester.tap(saveBtn);
        await tester.pumpAndSettle();
        expect(fakeExporter.saveCalls, 1);
        expect(find.text(l10n.reportExportCanceled), findsOneWidget);

        // Share returns true -> confirms export cleanly
        final shareBtn = find.byKey(const ValueKey('share_pdf_btn'));
        await tester.ensureVisible(shareBtn);
        await tester.tap(shareBtn);
        await tester.pumpAndSettle();
        expect(fakeExporter.shareCalls, 1);
        expect(find.text(l10n.reportExportConfirmed), findsOneWidget);
        expect(fakeExporter.lastFilename, startsWith('yaadasht_research_summary_'));

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(milliseconds: 20));

        expect(
          layoutErrors,
          isEmpty,
          reason: 'Layout errors in $code: ${layoutErrors.join('; ')}',
        );
      },
    );
  }
}
