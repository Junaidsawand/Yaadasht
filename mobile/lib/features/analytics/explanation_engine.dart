import '../assessments/shared/assessment_models.dart';
import 'analysis_result_model.dart';

/// Deterministic, non-diagnostic rule-based explanation generator (zero hardcoded UI prose).
abstract final class ExplanationEngine {
  static List<ExplanationItem> explainSession({
    required SessionAnalytics session,
    required List<LongitudinalComparison> comparisonsForSession,
  }) {
    final items = <ExplanationItem>[];
    final dq = session.dataQuality;
    final caveats = [
      AnalyticsConstants.expNonDiagnosticNotice,
      if (session.activityAnalytics?.isExploratoryActivity ?? false)
        AnalyticsConstants.expExploratoryPrototypeNote,
    ];

    // 1. Session completion
    final String compTemplate;
    if (session.completenessStatus ==
        SessionCompletenessStatus.incompleteOrInvalid) {
      compTemplate = 'expSessionIncomplete';
    } else if (session.completenessStatus ==
        SessionCompletenessStatus.completedZeroValidResponses) {
      compTemplate = 'expSessionZeroValid';
    } else if (session.completenessStatus ==
        SessionCompletenessStatus.completedWithTimeouts) {
      compTemplate = 'expSessionCompletedWithTimeouts';
    } else {
      compTemplate = 'expSessionCompleted';
    }
    final durObs = session.commonMetrics['session.active_duration_ms'];
    items.add(
      ExplanationItem(
        category: 'session_completion',
        templateKey: compTemplate,
        reasonCodes: [
          if (dq.hasBlockingErrors) AnalyticsConstants.eligSessionBlocked else AnalyticsConstants.eligOk,
        ],
        metricId: 'session.completion_rate_pct',
        formulaSummaryCode: 'FORMULA_COMPLETION_RATE_PCT',
        sourceSessionId: session.sessionId,
        measuredParameters: {
          'status': dq.sessionStatus,
          'attemptedCount': session.attemptedTrialCount,
          'scheduledCount': session.scheduledTrialCount,
          'missedCount': session.explicitMissedCount + session.implicitMissingTrialCount,
          'completionRatePct':
              session.commonMetrics['session.completion_rate_pct']?.value ?? 0.0,
          'activeDurationMs': durObs?.value,
        },
        limitationCodes: caveats,
      ),
    );

    // 2. Accuracy
    final schedAcc = session.commonMetrics['session.scheduled_accuracy_pct'];
    final attAcc = session.commonMetrics['session.attempted_accuracy_pct'];
    if (schedAcc != null && schedAcc.isAvailable) {
      items.add(
        ExplanationItem(
          category: 'accuracy',
          templateKey: 'expAccuracyDescriptive',
          reasonCodes: [
            schedAcc.eligibility.reasonCode ?? AnalyticsConstants.eligOk,
          ],
          metricId: 'session.scheduled_accuracy_pct',
          formulaSummaryCode: 'FORMULA_SCHEDULED_ACCURACY_PCT',
          sourceSessionId: session.sessionId,
          measuredParameters: {
            'scheduledAccuracyPct': schedAcc.value,
            'attemptedAccuracyPct': attAcc?.value,
            'correctCount': session.correctCount,
            'incorrectCount': session.incorrectCount,
            'attemptedCount': session.attemptedTrialCount,
            'scheduledCount': session.scheduledTrialCount,
          },
          limitationCodes: caveats,
        ),
      );
    }

    // 3. Reaction time
    final medRt = session.commonMetrics['session.median_rt_ms'];
    final meanRt = session.commonMetrics['session.mean_rt_ms'];
    final stdRt = session.commonMetrics['session.rt_std_ms'];
    if (medRt != null && medRt.isAvailable && meanRt != null) {
      items.add(
        ExplanationItem(
          category: 'reaction_time',
          templateKey: 'expRtSummary',
          reasonCodes: [medRt.eligibility.reasonCode ?? AnalyticsConstants.eligOk],
          metricId: 'session.median_rt_ms',
          formulaSummaryCode: 'FORMULA_MEDIAN_RT_MS',
          sourceSessionId: session.sessionId,
          measuredParameters: {
            'medianRtMs': medRt.value,
            'meanRtMs': meanRt.value,
            'rtStdMs': stdRt?.value,
            'validTimedCount': session.validTimedResponseCount,
          },
          limitationCodes: caveats,
        ),
      );
    } else {
      items.add(
        ExplanationItem(
          category: 'insufficient_data',
          templateKey: 'expInsufficientDataForMetric',
          reasonCodes: [
            medRt?.eligibility.reasonCode ?? AnalyticsConstants.eligNoValidRt,
          ],
          metricId: 'session.median_rt_ms',
          formulaSummaryCode: 'FORMULA_MEDIAN_RT_MS',
          sourceSessionId: session.sessionId,
          measuredParameters: {
            'metricId': 'session.median_rt_ms',
            'observedCount': session.validTimedResponseCount,
            'requiredMinimumCount': 1,
            'reasonCode':
                medRt?.eligibility.reasonCode ?? AnalyticsConstants.eligNoValidRt,
          },
          limitationCodes: caveats,
        ),
      );
    }

    // 4. Response consistency
    final cons = session.commonMetrics['session.response_consistency_index'];
    if (cons != null && cons.isAvailable) {
      items.add(
        ExplanationItem(
          category: 'response_consistency',
          templateKey: 'expConsistencyAvailable',
          reasonCodes: [
            cons.eligibility.reasonCode ?? AnalyticsConstants.eligOk,
          ],
          metricId: 'session.response_consistency_index',
          formulaSummaryCode: 'FORMULA_RESPONSE_CONSISTENCY_INDEX',
          sourceSessionId: session.sessionId,
          measuredParameters: {
            'consistencyScore': cons.value,
            'validTimedCount': session.validTimedResponseCount,
            'missedCount':
                session.explicitMissedCount + session.implicitMissingTrialCount,
          },
          limitationCodes: caveats,
        ),
      );
    } else if (cons != null) {
      items.add(
        ExplanationItem(
          category: 'insufficient_data',
          templateKey: 'expInsufficientDataForMetric',
          reasonCodes: [
            cons.eligibility.reasonCode ??
                AnalyticsConstants.eligInsufficientRtForDispersion,
          ],
          metricId: 'session.response_consistency_index',
          formulaSummaryCode: 'FORMULA_RESPONSE_CONSISTENCY_INDEX',
          sourceSessionId: session.sessionId,
          measuredParameters: {
            'metricId': 'session.response_consistency_index',
            'observedCount': cons.eligibility.validObservationCount,
            'requiredMinimumCount': cons.eligibility.requiredMinimumObservations,
            'reasonCode':
                cons.eligibility.reasonCode ??
                AnalyticsConstants.eligInsufficientRtForDispersion,
          },
          limitationCodes: caveats,
        ),
      );
    }

    // 5. Activity-specific observations
    final act = session.activityAnalytics;
    if (act != null) {
      items.addAll(_explainActivityMetrics(session: session, activity: act, caveats: caveats));
    }

    // 11. Verified repeated-exposure caveat (only when >= 1 response-backed prior session).
    if (session.exposureStatus ==
        ExposureEvidenceStatus.verifiedTrialInteraction) {
      items.add(
        ExplanationItem(
          category: 'repeated_exposure_caveat',
          templateKey:
              session.priorAssistedWithRecordedTrialsCount > 0
                  ? 'expRepeatedExposureAssistedCaveat'
                  : 'expRepeatedExposureCaveat',
          reasonCodes: const [AnalyticsConstants.expRepeatedExposureCaveat],
          formulaSummaryCode: 'FORMULA_EXPOSURE_BOOKKEEPING',
          sourceSessionId: session.sessionId,
          measuredParameters: {
            'priorSessionsWithRecordedTrialsCount':
                session.priorSessionsWithRecordedTrialsCount,
            'priorCompletedSessionCount': session.priorCompletedSessionCount,
            'priorAssistedWithRecordedTrialsCount':
                session.priorAssistedWithRecordedTrialsCount,
          },
          limitationCodes: caveats,
        ),
      );
    }

    // 12. Data-quality & context warnings
    if (dq.assistedByCaregiver) {
      items.add(
        ExplanationItem(
          category: 'data_quality_warning',
          templateKey: 'expQualityCaregiverAssisted',
          reasonCodes: const [AnalyticsConstants.dqContextCaregiverAssisted],
          formulaSummaryCode: 'FORMULA_DQ_CONTEXT',
          sourceSessionId: session.sessionId,
          limitationCodes: caveats,
        ),
      );
    }
    if (!dq.planVerified) {
      items.add(
        ExplanationItem(
          category: 'data_quality_warning',
          templateKey: 'expQualityMissingPlan',
          reasonCodes: const [AnalyticsConstants.dqMissingSessionPlan],
          formulaSummaryCode: 'FORMULA_DQ_PLAN_FALLBACK',
          sourceSessionId: session.sessionId,
          measuredParameters: {'recordedCount': dq.recordedResponseCount},
          limitationCodes: caveats,
        ),
      );
    }
    if (dq.fastRtCount > 0) {
      items.add(
        ExplanationItem(
          category: 'data_quality_warning',
          templateKey: 'expQualityFastRts',
          reasonCodes: const [AnalyticsConstants.dqWarnFastOrZeroRt],
          formulaSummaryCode: 'FORMULA_DQ_RT_SANITY',
          sourceSessionId: session.sessionId,
          measuredParameters: {'fastRtCount': dq.fastRtCount},
          limitationCodes: caveats,
        ),
      );
    }
    if (dq.hasCode(AnalyticsConstants.dqDurationMismatch)) {
      items.add(
        ExplanationItem(
          category: 'data_quality_warning',
          templateKey: 'expQualityDurationMismatch',
          reasonCodes: const [AnalyticsConstants.dqDurationMismatch],
          metricId: 'session.active_duration_ms',
          formulaSummaryCode: 'FORMULA_VALIDATED_ACTIVE_DURATION_MS',
          sourceSessionId: session.sessionId,
          limitationCodes: caveats,
        ),
      );
    }
    if (dq.interruptionStatus == InterruptionStatus.unknown &&
        dq.sessionStatus == 'completed') {
      items.add(
        ExplanationItem(
          category: 'data_quality_warning',
          templateKey: 'expQualityInterruptionUnknown',
          reasonCodes: const [AnalyticsConstants.dqContextInterruptionUnknown],
          formulaSummaryCode: 'FORMULA_DQ_INTERRUPTION',
          sourceSessionId: session.sessionId,
          limitationCodes: caveats,
        ),
      );
    }

    // 7 / 8 / 10. Longitudinal comparisons targeting this session
    for (final cmp in comparisonsForSession) {
      if (cmp.comparisonSessionId != session.sessionId) continue;
      if (cmp.comparability == ComparabilityStatus.notComparable) {
        items.add(
          ExplanationItem(
            category: 'incomparable_sessions',
            templateKey: 'expSessionsNotComparable',
            reasonCodes: [
              cmp.incomparabilityReasonCode ??
                  AnalyticsConstants.cmpConfigSignatureMismatch,
            ],
            metricId: cmp.metricId,
            formulaSummaryCode: 'FORMULA_CONFIG_COMPARABILITY',
            sourceSessionId: cmp.comparisonSessionId,
            comparisonSessionId: cmp.baselineSessionId,
            measuredParameters: {
              'metricId': cmp.metricId,
              'reasonCode': cmp.incomparabilityReasonCode,
            },
            limitationCodes: caveats,
          ),
        );
      } else if (cmp.comparability == ComparabilityStatus.insufficientData) {
        items.add(
          ExplanationItem(
            category: 'insufficient_data',
            templateKey: 'expInsufficientDataForMetric',
            reasonCodes: [
              cmp.incomparabilityReasonCode ??
                  AnalyticsConstants.cmpInsufficientObservations,
            ],
            metricId: cmp.metricId,
            formulaSummaryCode: 'FORMULA_LONGITUDINAL_ELIGIBILITY',
            sourceSessionId: cmp.comparisonSessionId,
            comparisonSessionId: cmp.baselineSessionId,
            measuredParameters: {
              'metricId': cmp.metricId,
              'observedCount': 0,
              'requiredMinimumCount': 1,
              'reasonCode': cmp.incomparabilityReasonCode,
            },
            limitationCodes: caveats,
          ),
        );
      } else {
        final String tmpl;
        if (cmp.direction == ChangeDirection.noMeaningfulDifference) {
          tmpl = 'expLongitudinalNoDiff';
        } else if (cmp.unit == 'ms') {
          tmpl = 'expLongitudinalDiffRt';
        } else {
          tmpl = 'expLongitudinalDiffPct';
        }
        items.add(
          ExplanationItem(
            category: 'longitudinal_difference',
            templateKey: tmpl,
            reasonCodes: [AnalyticsConstants.cmpComparable, ...cmp.warningCodes],
            metricId: cmp.metricId,
            formulaSummaryCode: 'FORMULA_LONGITUDINAL_DELTA',
            sourceSessionId: cmp.comparisonSessionId,
            comparisonSessionId: cmp.baselineSessionId,
            measuredParameters: {
              'metricId': cmp.metricId,
              'earlierValue': cmp.earlierValue,
              'laterValue': cmp.laterValue,
              'absDelta': cmp.absoluteDelta,
              'relativeDeltaPct': cmp.relativeDeltaPct,
              'unit': cmp.unit,
              'direction': cmp.direction.name,
              'comparisonRole': cmp.comparisonRole.name,
            },
            limitationCodes: [
              ...caveats,
              if (cmp.priorSessionsWithRecordedTrialsCount >= 1)
                AnalyticsConstants.expRepeatedExposureCaveat,
            ],
          ),
        );
      }
    }

    return items;
  }

  static List<ExplanationItem> _explainActivityMetrics({
    required SessionAnalytics session,
    required ActivityAnalytics activity,
    required List<String> caveats,
  }) {
    final items = <ExplanationItem>[];

    void addOrWithheld({
      required String metricId,
      required String presentTemplate,
      required Map<String, Object?> Function(MetricObservation obs) paramsBuilder,
    }) {
      final obs = activity.metrics[metricId];
      if (obs == null) return;
      if (obs.isAvailable) {
        items.add(
          ExplanationItem(
            category: 'activity_specific',
            templateKey: presentTemplate,
            reasonCodes: [obs.eligibility.reasonCode ?? AnalyticsConstants.eligOk],
            metricId: metricId,
            formulaSummaryCode: obs.formulaId,
            sourceSessionId: session.sessionId,
            measuredParameters: {
              ...paramsBuilder(obs),
              ...obs.traceParameters,
            },
            limitationCodes: caveats,
          ),
        );
      } else {
        items.add(
          ExplanationItem(
            category: 'insufficient_data',
            templateKey: 'expInsufficientDataForMetric',
            reasonCodes: [
              obs.eligibility.reasonCode ?? AnalyticsConstants.eligZeroScheduledTrials,
            ],
            metricId: metricId,
            formulaSummaryCode: obs.formulaId,
            sourceSessionId: session.sessionId,
            measuredParameters: {
              'metricId': metricId,
              'observedCount': obs.eligibility.validObservationCount,
              'requiredMinimumCount': obs.eligibility.requiredMinimumObservations,
              'reasonCode': obs.eligibility.reasonCode,
            },
            limitationCodes: caveats,
          ),
        );
      }
    }

    switch (session.activityCode) {
      case ActivityCodes.memoryObjectRecall:
        addOrWithheld(
          metricId: 'mem_recall.mean_partial_recall_pct',
          presentTemplate: 'expMemoryPartialRecall',
          paramsBuilder: (o) => {'meanPartialRecallPct': o.value},
        );
      case ActivityCodes.attentionTargetScan:
        addOrWithheld(
          metricId: 'att_scan.mean_partial_hit_pct',
          presentTemplate: 'expAttentionScanPartial',
          paramsBuilder: (o) => {
            'meanPartialHitPct': o.value,
            'commissionErrors':
                activity.metrics['att_scan.commission_errors']?.value ?? 0,
          },
        );
      case ActivityCodes.executiveCueSwitch:
        addOrWithheld(
          metricId: 'exec_switch.switch_cost_rt_ms',
          presentTemplate: 'expExecSwitchCost',
          paramsBuilder: (o) => {
            'switchCostMs': o.value,
            'repeatMeanRtMs':
                activity.metrics['exec_switch.repeat_mean_rt_ms']?.value,
            'switchMeanRtMs':
                activity.metrics['exec_switch.switch_mean_rt_ms']?.value,
            'repeatAccuracyPct':
                activity.metrics['exec_switch.repeat_accuracy_pct']?.value,
            'switchAccuracyPct':
                activity.metrics['exec_switch.switch_accuracy_pct']?.value,
          },
        );
      case ActivityCodes.executiveStepSequencing:
        addOrWithheld(
          metricId: 'exec_seq.positional_match_pct',
          presentTemplate: 'expExecSeqPositional',
          paramsBuilder: (o) => {
            'positionalMatchPct': o.value,
            'firstResponseLatencyMs':
                activity.metrics['exec_seq.first_response_latency_ms']?.value,
            'distractorIntrusions':
                activity.metrics['exec_seq.distractor_intrusions']?.value ?? 0,
          },
        );
      case ActivityCodes.visuospatialPatternMatrix:
        addOrWithheld(
          metricId: 'vis_matrix.jaccard_overlap_pct',
          presentTemplate: 'expVisMatrixOverlap',
          paramsBuilder: (o) => {
            'jaccardPct': o.value,
            'partialPatternPct':
                activity.metrics['vis_matrix.partial_pattern_pct']?.value,
          },
        );
      case ActivityCodes.visuospatialMentalRotation:
        addOrWithheld(
          metricId: 'vis_rot.mirror_error_count',
          presentTemplate: 'expVisRotationErrors',
          paramsBuilder: (o) => {
            'mirrorCount': o.value,
            'structuralCount':
                activity.metrics['vis_rot.structural_error_count']?.value ?? 0,
            'disparityDeltaMs':
                activity.metrics['vis_rot.disparity_delta_ms']?.value,
          },
        );
        addOrWithheld(
          metricId: 'vis_rot.disparity_delta_ms',
          presentTemplate: 'expVisRotationDisparity',
          paramsBuilder: (o) => {
            'mirrorCount':
                activity.metrics['vis_rot.mirror_error_count']?.value ?? 0,
            'structuralCount':
                activity.metrics['vis_rot.structural_error_count']?.value ?? 0,
            'disparityDeltaMs': o.value,
          },
        );
    }

    return items;
  }

  /// Generates domain-level coverage and missing-activity explanations cleanly.
  static List<ExplanationItem> explainDomain(DomainAnalytics domain) {
    final items = <ExplanationItem>[];
    final domainSessionAnchor = 'domain_${domain.domainId}';

    final String tmpl;
    if (domain.coverageStatus == DomainCoverageStatus.empty) {
      tmpl = 'expDomainEmpty';
    } else if (domain.coverageStatus == DomainCoverageStatus.partialCoverage) {
      tmpl = 'expDomainPartialCoverage';
    } else {
      tmpl = 'expDomainFullCoverage';
    }

    items.add(
      ExplanationItem(
        category: 'domain_summary',
        templateKey: tmpl,
        reasonCodes: [
          if (domain.missingActivityCodes.isNotEmpty)
            AnalyticsConstants.domainMissingActivity
          else
            AnalyticsConstants.eligOk,
        ],
        formulaSummaryCode: 'FORMULA_DOMAIN_COVERAGE',
        sourceSessionId: domainSessionAnchor,
        measuredParameters: {
          'domainId': domain.domainId,
          'completedActivitiesCount': domain.distinctCoveredActivitiesCount,
          'totalActivitiesCount': domain.expectedActivityCount,
          'validCompletedSessionCount': domain.validCompletedSessionCount,
        },
        limitationCodes: const [
          AnalyticsConstants.expNonDiagnosticNotice,
          AnalyticsConstants.expConstructNotValidated,
        ],
      ),
    );

    for (final missing in domain.missingActivityCodes) {
      items.add(
        ExplanationItem(
          category: 'missing_activity_data',
          templateKey: 'expDomainMissingActivity',
          reasonCodes: const [AnalyticsConstants.domainMissingActivity],
          formulaSummaryCode: 'FORMULA_DOMAIN_COVERAGE',
          sourceSessionId: domainSessionAnchor,
          measuredParameters: {
            'domainId': domain.domainId,
            'missingActivityCode': missing,
          },
          limitationCodes: const [AnalyticsConstants.expNonDiagnosticNotice],
        ),
      );
    }

    for (final latestEntry in domain.latestChronologicalSessionStatusByActivity.entries) {
      final latest = latestEntry.value;
      if (latest.hasBlockingErrors || latest.status != 'completed') {
        items.add(
          ExplanationItem(
            category: 'data_quality_warning',
            templateKey: 'expSessionIncomplete',
            reasonCodes: [
              AnalyticsConstants.cmpLatestSessionIneligible,
              ...latest.blockingReasonCodes,
            ],
            formulaSummaryCode: 'FORMULA_DOMAIN_COVERAGE',
            sourceSessionId: latest.sessionId,
            measuredParameters: {
              'activityCode': latest.activityCode,
              'status': latest.status,
              'supersededByOlderValidSession':
                  latest.isSupersededByOlderValidSession,
            },
            limitationCodes: const [AnalyticsConstants.expNonDiagnosticNotice],
          ),
        );
      }
    }

    return items;
  }
}
