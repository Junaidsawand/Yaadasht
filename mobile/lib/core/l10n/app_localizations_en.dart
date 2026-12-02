// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Yaadasht';

  @override
  String get appTagline => 'Multilingual Cognitive Screening Prototype';

  @override
  String get researchDisclaimerTitle => 'Research Prototype Notice';

  @override
  String get researchDisclaimerBody => 'Yaadasht is an academic cognitive screening prototype. It does not diagnose Alzheimer\'s disease, dementia, or any medical condition. All data stays offline on this device.';

  @override
  String get onboardingWelcomeTitle => 'Welcome to Yaadasht';

  @override
  String get onboardingWelcomeSubtitle => 'Simple, calm cognitive screening activities designed for older adults, caregivers, and researchers.';

  @override
  String get onboardingOfflineNote => 'Works 100% offline. No account or internet connection required.';

  @override
  String get chooseLanguage => 'Choose Language';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageUrdu => 'اردو (Urdu)';

  @override
  String get languageSindhi => 'سنڌي (Sindhi)';

  @override
  String get continueAction => 'Continue';

  @override
  String get getStarted => 'Get Started';

  @override
  String get backAction => 'Back';

  @override
  String get cancelAction => 'Cancel';

  @override
  String get saveAction => 'Save';

  @override
  String get deleteAction => 'Delete';

  @override
  String get editAction => 'Edit';

  @override
  String get selectAction => 'Select';

  @override
  String get navDashboard => 'Home';

  @override
  String get navAssessments => 'Activities';

  @override
  String get navHistory => 'History';

  @override
  String get navReports => 'Reports';

  @override
  String get navProfiles => 'Profiles';

  @override
  String get navSettings => 'Settings';

  @override
  String get dashboardWelcome => 'Welcome';

  @override
  String dashboardWelcomeWithName(String name) {
    return 'Welcome, $name';
  }

  @override
  String get dashboardSubtitle => 'Offline cognitive screening workspace';

  @override
  String get activeProfileLabel => 'Active Profile';

  @override
  String get noActiveProfile => 'No profile selected';

  @override
  String get createOrSelectProfilePrompt => 'Create or select a local profile to begin.';

  @override
  String get switchProfileAction => 'Switch Profile';

  @override
  String get createProfileAction => 'Create Profile';

  @override
  String get quickLanguageLabel => 'Language';

  @override
  String get cardAssessmentsTitle => 'Cognitive Activities';

  @override
  String get cardAssessmentsSubtitle => '4 screening domains (Memory, Attention, Executive, Visuospatial)';

  @override
  String get cardHistoryTitle => 'Assessment History';

  @override
  String get cardHistorySubtitle => 'Past screening sessions and records';

  @override
  String get cardProgressTitle => 'Progress & Trends';

  @override
  String get cardProgressSubtitle => 'Longitudinal performance insights';

  @override
  String get cardReportsTitle => 'PDF Reports';

  @override
  String get cardReportsSubtitle => 'Offline printable session summaries';

  @override
  String get cardProfilesTitle => 'User Profiles';

  @override
  String get cardProfilesSubtitle => 'Manage older adult, caregiver, and researcher profiles';

  @override
  String get cardSettingsTitle => 'Settings & Privacy';

  @override
  String get cardSettingsSubtitle => 'Language, text size, and offline privacy details';

  @override
  String get statusUpcoming => 'Upcoming (Milestone 2–5)';

  @override
  String get statusUnavailable => 'Not Yet Active';

  @override
  String get statusReady => 'Active';

  @override
  String get profilesTitle => 'User Profiles';

  @override
  String get profilesEmptyTitle => 'No Local Profiles Yet';

  @override
  String get profilesEmptyBody => 'Create a local profile to store your preferred language and future screening sessions offline.';

  @override
  String get newProfileTitle => 'New Profile';

  @override
  String get editProfileTitle => 'Edit Profile';

  @override
  String get profileNameLabel => 'Display Name or Alias';

  @override
  String get profileNameHint => 'e.g., Abdul Rehman';

  @override
  String get profileNameRequired => 'Please enter a name (at least 2 characters).';

  @override
  String get profileNameTooLong => 'Name must be 40 characters or fewer.';

  @override
  String get profileRoleLabel => 'Profile Category';

  @override
  String get roleOlderAdult => 'Older Adult';

  @override
  String get roleCaregiver => 'Caregiver';

  @override
  String get roleResearcher => 'Researcher';

  @override
  String get profileAgeBracketLabel => 'Age Group (Optional)';

  @override
  String get ageBracketUnder60 => 'Under 60';

  @override
  String get ageBracket60To69 => '60–69';

  @override
  String get ageBracket70To79 => '70–79';

  @override
  String get ageBracket80Plus => '80+';

  @override
  String get ageBracketNotSpecified => 'Prefer not to say';

  @override
  String get profileLanguageLabel => 'Preferred Language';

  @override
  String get profileLargeTextLabel => 'Extra Large Readable Text';

  @override
  String get profileLargeTextHint => 'Increases font size for easier reading.';

  @override
  String get activeBadge => 'Active';

  @override
  String get deleteProfileTitle => 'Delete Profile?';

  @override
  String deleteProfileMessage(String name) {
    return 'Are you sure you want to delete \"$name\"? Any linked local records on this device will also be removed.';
  }

  @override
  String get profileSavedMessage => 'Profile saved locally.';

  @override
  String get profileDeletedMessage => 'Profile deleted.';

  @override
  String profileSelectedMessage(String name) {
    return 'Active profile set to $name.';
  }

  @override
  String get assessmentsTitle => 'Assessment Categories';

  @override
  String get assessmentsNotice => 'Cognitive screening tasks will be unlocked in Milestones 2 and 3. Below are the four planned non-diagnostic domains.';

  @override
  String get domainMemoryTitle => 'Memory';

  @override
  String get domainMemoryDesc => 'Visual object recall and recognition speed.';

  @override
  String get domainAttentionTitle => 'Attention';

  @override
  String get domainAttentionDesc => 'Target identification and focus accuracy.';

  @override
  String get domainExecutiveTitle => 'Executive Function';

  @override
  String get domainExecutiveDesc => 'Sequencing and structured planning steps.';

  @override
  String get domainVisuospatialTitle => 'Visuospatial Function';

  @override
  String get domainVisuospatialDesc => 'Visual pattern matching and spatial arrangement.';

  @override
  String get milestone2Badge => 'Planned: Milestone 2';

  @override
  String get milestone3Badge => 'Planned: Milestone 3';

  @override
  String get historyTitle => 'Assessment History';

  @override
  String get historyEmptyTitle => 'No Completed Sessions Yet';

  @override
  String get historyEmptyBody => 'Historical performance charts and trend views will arrive in Milestone 5, built on the Milestone 4 offline analytics engine.';

  @override
  String historySessionCount(int count) {
    return 'Recorded sessions in local database: $count';
  }

  @override
  String get reportsTitle => 'Offline Reports';

  @override
  String get reportsEmptyTitle => 'PDF Reporting Coming in Milestone 5';

  @override
  String get reportsEmptyBody => 'Offline multilingual PDF report generation and printing will be enabled after assessment analytics are completed.';

  @override
  String get settingsTitle => 'Settings & Privacy';

  @override
  String get settingsLanguageSection => 'Application Language';

  @override
  String get settingsAccessibilitySection => 'Accessibility';

  @override
  String get settingsLargeTextToggle => 'Large Text Mode';

  @override
  String get settingsLargeTextSubtitle => 'Scales interface typography for better legibility.';

  @override
  String get settingsPrivacySection => 'Offline Storage & Privacy';

  @override
  String get settingsPrivacyBody => 'All profile details and future screening records are stored locally in SQLite on this device. No personal identifiers (CNIC, phone, address) are collected.';

  @override
  String get settingsRevisitOnboarding => 'View Welcome & Disclaimer Again';

  @override
  String get errorGenericLoad => 'Could not load local data. Please try again.';

  @override
  String get retryAction => 'Retry';

  @override
  String get assessmentsActiveNotice => 'Memory and Attention screening activities are now active offline. Executive Function and Visuospatial domains will arrive in Milestone 3.';

  @override
  String get profileRequiredNotice => 'Please create or select an active profile before starting an activity.';

  @override
  String get startActivityAction => 'Start Activity';

  @override
  String get resumeSessionBannerTitle => 'Unfinished Activity Found';

  @override
  String resumeSessionBannerBody(String activity, int completed, int total) {
    return 'You have an unfinished $activity session ($completed of $total steps saved). Resume where you left off or discard it.';
  }

  @override
  String get resumeAction => 'Resume';

  @override
  String get discardAction => 'Start Fresh';

  @override
  String get caregiverAssistedLabel => 'Caregiver assisted this session';

  @override
  String get activityMemoryRecallTitle => 'Everyday Object Recall';

  @override
  String get activityMemoryRecallDesc => 'Study everyday objects briefly, then select the exact objects you saw.';

  @override
  String get activityMemoryRecallInst => 'Look carefully at the objects shown on the screen. After a short pause, tap every object you saw and press Confirm.';

  @override
  String get activityMemoryPairTitle => 'Visual Pair Association';

  @override
  String get activityMemoryPairDesc => 'Remember which position held each object before the cards flip.';

  @override
  String get activityMemoryPairInst => 'Remember where each item sits on the board. After the cards turn over, tap the spot that held the asked item.';

  @override
  String get activityAttentionScanTitle => 'Selective Target Identification';

  @override
  String get activityAttentionScanDesc => 'Find and tap all matching target symbols in the grid.';

  @override
  String get activityAttentionScanInst => 'Look at the target symbol shown at the top. Find and tap every matching symbol in the grid, then press Confirm.';

  @override
  String get activityAttentionRuleTitle => 'Rule-Based Symbol-Digit Check';

  @override
  String get activityAttentionRuleDesc => 'Decide whether each displayed number or pair matches the shown rule.';

  @override
  String get activityAttentionRuleInst => 'Read the rule shown above each step. Tap \'Match\' if the display follows the rule, or \'Different\' if it does not.';

  @override
  String get objectCup => 'Cup';

  @override
  String get objectKey => 'Key';

  @override
  String get objectBook => 'Book';

  @override
  String get objectLamp => 'Lamp';

  @override
  String get objectClock => 'Clock';

  @override
  String get objectApple => 'Apple';

  @override
  String get objectSpoon => 'Spoon';

  @override
  String get objectUmbrella => 'Umbrella';

  @override
  String get practiceBannerTitle => 'Ungraded Practice';

  @override
  String get practiceMemoryRecallPrompt => 'Practice: Remember this object, then select it on the next step.';

  @override
  String get practiceMemoryPairPrompt => 'Practice: Remember which card holds the Cup, then tap its spot.';

  @override
  String get practiceAttentionScanPrompt => 'Practice: Tap the Star symbol below, then tap Confirm.';

  @override
  String get practiceAttentionRuleTitle => 'Rule Comprehension Check';

  @override
  String get practiceAttentionRulePrompt1 => 'Check 1 of 2 — Rule: Tap Match when the number is 5.';

  @override
  String get practiceAttentionRulePrompt2 => 'Check 2 of 2 — Rule: Tap Match when both numbers are the same.';

  @override
  String get practiceCorrectFeedback => 'Correct! You are ready to begin.';

  @override
  String get practiceTryAgainFeedback => 'Not quite—take a moment and try this practice step again.';

  @override
  String get beginScoredTrialsAction => 'Begin Activity';

  @override
  String trialProgressLabel(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get pauseAction => 'Pause';

  @override
  String get exitAction => 'Exit';

  @override
  String get pausedOverlayTitle => 'Activity Paused';

  @override
  String get pausedOverlayBody => 'Take your time. Hidden items will restart cleanly when you resume.';

  @override
  String get abandonDialogTitle => 'Leave Activity?';

  @override
  String get abandonDialogBody => 'Leaving now will mark this session as abandoned and it cannot be resumed later.';

  @override
  String get stayAction => 'Keep Going';

  @override
  String get leaveAction => 'Leave Activity';

  @override
  String get studyPhasePrompt => 'Look carefully and remember these items';

  @override
  String get retentionPhasePrompt => 'Get ready to recall...';

  @override
  String recallSelectPrompt(int count) {
    return 'Select $count objects you saw';
  }

  @override
  String pairMatchQuestion(String objectName) {
    return 'Which spot held: $objectName?';
  }

  @override
  String get attentionTargetLabel => 'Find all matching:';

  @override
  String get ruleEqualsFive => 'Rule: Tap Match if the number is 5';

  @override
  String get ruleIdenticalPair => 'Rule: Tap Match if both numbers are identical';

  @override
  String get ruleAscendingPlusOne => 'Rule: Tap Match if the second number is +1 higher (e.g., 3 → 4)';

  @override
  String get confirmAction => 'Confirm';

  @override
  String get matchAction => 'Match';

  @override
  String get differentAction => 'Different';

  @override
  String get timeoutNotice => 'Time ended — moving to the next step.';

  @override
  String get completionTitle => 'Activity Complete';

  @override
  String get completionSubtitle => 'Descriptive Session Summary (Non-Diagnostic)';

  @override
  String get metricAccuracy => 'Exact-Match Accuracy';

  @override
  String get metricPartialRecall => 'Partial Item Recall';

  @override
  String get metricCorrectTrials => 'Correct Steps';

  @override
  String get metricIncorrectTrials => 'Incorrect Steps';

  @override
  String get metricMissedTrials => 'Timed-Out Steps';

  @override
  String get metricValidTimed => 'Timed Responses';

  @override
  String get metricMeanRt => 'Mean Response Time';

  @override
  String get metricMedianRt => 'Median Response Time';

  @override
  String get metricRtStd => 'Response Time SD (Pop.)';

  @override
  String get metricConsistency => 'Response Consistency Index';

  @override
  String get metricDuration => 'Active Duration';

  @override
  String get metricsNotAvailableRt => 'No timed responses recorded';

  @override
  String millisecondsUnit(String ms) {
    return '$ms ms';
  }

  @override
  String secondsUnit(String sec) {
    return '$sec s';
  }

  @override
  String get summaryBandAllResponded => 'All steps completed with responses recorded.';

  @override
  String get summaryBandWithTimeouts => 'Completed with some timed-out steps.';

  @override
  String get summaryBandZeroTimed => 'Completed with zero timed responses.';

  @override
  String get backToActivitiesAction => 'Back to Activities';

  @override
  String get backToDashboardAction => 'Back to Home';

  @override
  String get cardAssessmentsActiveSubtitle => 'All 4 cognitive screening domains active offline';

  @override
  String get assessmentsAllActiveNotice => 'All four research-prototype domains (Memory, Attention, Executive Function, Visuospatial Ability) are active offline.';

  @override
  String get activityExecSwitchTitle => 'Alternating Cue-Rule Check';

  @override
  String get activityExecSwitchDesc => 'Classify shapes by the active Shape or Size rule as the cue alternates.';

  @override
  String get activityExecSwitchInst => 'Look at the rule badge at the top: Shape (Circle or Square) or Size (Large or Small). Tap the matching choice below. The rule may change between steps.';

  @override
  String get activityExecSeqTitle => 'Rule-Ordered Tile Sequencing';

  @override
  String get activityExecSeqDesc => 'Tap numbered dot tiles in ascending, descending, or filtered order.';

  @override
  String get activityExecSeqInst => 'Tap the tiles in the exact order asked at the top. Each tile shows both dots and a number. Think through your order before tapping.';

  @override
  String get activityVisMatrixTitle => 'Grid Pattern Matrix Recall';

  @override
  String get activityVisMatrixDesc => 'Remember which squares light up in the grid and tap the same pattern.';

  @override
  String get activityVisMatrixInst => 'Watch which squares light up in the grid. After they disappear, tap the exact same squares and press Confirm.';

  @override
  String get activityVisRotateTitle => '2D Shape Turn & Match';

  @override
  String get activityVisRotateDesc => 'Find the turned shape that matches the reference without mirror flips.';

  @override
  String get activityVisRotateInst => 'Look at the reference shape at the top. Tap the one shape below that matches it after turning—do not pick flipped mirror shapes.';

  @override
  String cueRuleLabel(String rule) {
    return 'Active Rule: $rule';
  }

  @override
  String get cueShapeName => 'Shape';

  @override
  String get cueSizeName => 'Size';

  @override
  String get choiceCircle => 'Circle';

  @override
  String get choiceSquare => 'Square';

  @override
  String get choiceLarge => 'Large';

  @override
  String get choiceSmall => 'Small';

  @override
  String get seqRuleAscending => 'Tap from Smallest to Largest';

  @override
  String get seqRuleDescending => 'Tap from Largest to Smallest';

  @override
  String get seqRuleFilteredAscending => 'Tap ONLY solid-border tiles from Smallest to Largest (skip dashed tiles)';

  @override
  String matrixSelectPrompt(int count) {
    return 'Tap the $count squares you saw';
  }

  @override
  String get rotationQuestionPrompt => 'Which turned shape matches the top figure?';

  @override
  String get practiceExecSwitchPrompt1 => 'Check 1 of 2 — Rule: Shape. Tap Circle.';

  @override
  String get practiceExecSwitchPrompt2 => 'Check 2 of 2 — Rule: Size. Tap Small.';

  @override
  String get practiceExecSwitchHint => 'Hint: Look at the highlighted choice matching the active rule above.';

  @override
  String get practiceExecSeqPrompt => 'Practice: Tap 1, then 2, then 3 in ascending order.';

  @override
  String get practiceVisMatrixPrompt => 'Practice: Remember the 2 lit squares, then tap them and press Confirm.';

  @override
  String get practiceVisRotatePrompt => 'Practice: Tap the turned shape below that matches the top L-shape (not the flipped mirror).';

  @override
  String get metricSwitchCost => 'Exploratory Switch Cost (RT)';

  @override
  String get metricPositionalMatch => 'Positional Match';

  @override
  String get metricFirstResponseLatency => 'Mean First-Tap Latency';

  @override
  String get metricPatternOverlap => 'Mean Pattern Overlap (Jaccard)';

  @override
  String get metricMirrorErrors => 'Mirror Distractor Errors';

  @override
  String get metricAngleDisparityDelta => '90° vs 180° RT Difference';

  @override
  String get metricNotEnoughComparable => 'Insufficient comparable trials';

  @override
  String expSessionCompleted(Object attempted, Object scheduled) {
    return 'Completed $attempted of $scheduled scheduled steps with valid responses.';
  }

  @override
  String expSessionCompletedWithTimeouts(Object attempted, Object missed, Object scheduled) {
    return 'Completed $attempted of $scheduled scheduled steps ($missed timed-out or unrecorded steps).';
  }

  @override
  String expSessionZeroValid(Object scheduled) {
    return 'Session recorded $scheduled scheduled steps with zero valid timed responses.';
  }

  @override
  String expSessionIncomplete(Object status) {
    return 'Session ($status) cannot be included as a valid completed record.';
  }

  @override
  String expAccuracyDescriptive(Object attempted, Object attemptedPct, Object correct, Object scheduled, Object scheduledPct) {
    return 'Exact-match scheduled accuracy was $scheduledPct% ($correct of $scheduled); attempted-step accuracy was $attemptedPct% ($correct of $attempted).';
  }

  @override
  String expRtSummary(Object count, Object meanMs, Object medianMs) {
    return 'Median response time across $count valid timed responses was $medianMs ms (mean $meanMs ms).';
  }

  @override
  String expConsistencyAvailable(Object count, Object score) {
    return 'Descriptive response consistency index was $score across $count valid timed responses.';
  }

  @override
  String expMemoryPartialRecall(Object pct) {
    return 'Mean partial item recall across scheduled memory steps was $pct%.';
  }

  @override
  String expAttentionScanPartial(Object commissions, Object pct) {
    return 'Mean partial target hit rate across scheduled scan steps was $pct% ($commissions distractor taps).';
  }

  @override
  String expExecSwitchCost(Object deltaMs) {
    return 'Exploratory cue-switch time difference was $deltaMs ms (preliminary research metric).';
  }

  @override
  String expExecSeqPositional(Object pct) {
    return 'Mean positional sequence match across scheduled steps was $pct% (exploratory).';
  }

  @override
  String expVisMatrixOverlap(Object jaccardPct, Object partialPct) {
    return 'Mean Jaccard spatial overlap was $jaccardPct% across scheduled matrix steps (partial hit overlap $partialPct%).';
  }

  @override
  String expVisRotationErrors(Object mirrorCount, Object structuralCount) {
    return 'Recorded $mirrorCount mirror distractor selections and $structuralCount structural distractor selections.';
  }

  @override
  String expVisRotationDisparity(Object deltaMs) {
    return 'Exploratory 4-block 180° vs 90° time difference was $deltaMs ms (270° folded into 90° bin; 5-block excluded).';
  }

  @override
  String expDomainPartialCoverage(Object completed, Object domainName, Object total) {
    return '$domainName: $completed of $total prototype activities have valid completed sessions (partial coverage; non-diagnostic).';
  }

  @override
  String expDomainFullCoverage(Object completed, Object domainName, Object total) {
    return '$domainName: Both prototype activities ($completed of $total) have valid completed sessions (descriptive grouping; non-diagnostic).';
  }

  @override
  String expDomainEmpty(Object domainName) {
    return '$domainName: No valid completed sessions recorded yet.';
  }

  @override
  String expDomainMissingActivity(Object activityName, Object domainName) {
    return '$domainName: No valid completed sessions yet for $activityName.';
  }

  @override
  String expLongitudinalDiffPct(Object deltaPp, Object direction, Object earlierVal, Object laterVal, Object metricName) {
    return '$metricName measured $laterVal% in this session versus $earlierVal% earlier (change of $deltaPp pp, $direction).';
  }

  @override
  String expLongitudinalDiffRt(Object deltaMs, Object direction, Object earlierMs, Object laterMs, Object metricName) {
    return '$metricName measured $laterMs ms in this session versus $earlierMs ms earlier (difference of $deltaMs ms, $direction).';
  }

  @override
  String expLongitudinalNoDiff(Object earlierVal, Object laterVal, Object metricName) {
    return '$metricName showed no meaningful numerical difference between sessions ($earlierVal vs $laterVal).';
  }

  @override
  String expInsufficientDataForMetric(Object metricName, Object observed, Object reason, Object required) {
    return 'Observation withheld for $metricName: recorded $observed of $required required valid observations ($reason).';
  }

  @override
  String expSessionsNotComparable(Object metricName, Object reason) {
    return 'Longitudinal comparison unavailable for $metricName ($reason).';
  }

  @override
  String expRepeatedExposureCaveat(Object priorCompleted, Object priorTrials) {
    return 'Repeated exposure caveat: $priorTrials earlier session(s) had recorded trials ($priorCompleted completed). Familiarity, fatigue, or testing conditions may influence scores.';
  }

  @override
  String expRepeatedExposureAssistedCaveat(Object priorAssisted, Object priorCompleted, Object priorTrials) {
    return 'Repeated exposure caveat: $priorTrials earlier session(s) had recorded trials ($priorCompleted completed; $priorAssisted caregiver-assisted, which does not represent independent participation). Familiarity, fatigue, or assistance conditions may influence scores.';
  }

  @override
  String get expQualityCaregiverAssisted => 'Context note: Caregiver assistance was recorded for this session.';

  @override
  String get expQualityInterruptionUnknown => 'Context note: Prior pause or recovery transitions are not logged on completed records under database schema v3.';

  @override
  String expQualityMissingPlan(Object recorded) {
    return 'Quality warning: Original session plan unavailable; denominator uses $recorded recorded rows only.';
  }

  @override
  String expQualityFastRts(Object count) {
    return 'Quality note: $count response(s) occurred faster than 100 ms.';
  }

  @override
  String get expQualityDurationMismatch => 'Quality warning: Active duration was withheld because persisted duration counters differed.';

  @override
  String get dirIncreased => 'increased';

  @override
  String get dirDecreased => 'decreased';

  @override
  String get dirNoMeaningfulDiff => 'no meaningful numerical difference';

  @override
  String get analyticsSectionDomains => 'Domain Overview';

  @override
  String get analyticsSectionSessions => 'Session History & Metrics';

  @override
  String get analyticsSessionDetailsLabel => 'Explanations & Data Quality';

  @override
  String get analyticsMetricWithheld => 'Withheld';

  @override
  String get analyticsExploratoryTag => 'Exploratory';

  @override
  String get analyticsBlockedSessionTag => 'Blocked / Incomplete';

  @override
  String analyticsIncompleteCountNote(int count) {
    return 'Incomplete or blocked sessions in local records: $count';
  }

  @override
  String get analyticsStartFirstActivity => 'Go to Activities';

  @override
  String analyticsValidCompletedCount(Object total, Object valid) {
    return '$valid valid completed of $total recorded session(s)';
  }

  @override
  String get analyticsNoComparableBaseline => 'No prior comparable baseline yet';

  @override
  String get analyticsDashboardTitle => 'Profile Analytics';

  @override
  String get analyticsDashboardSubtitle => 'Descriptive overview of offline screening sessions';

  @override
  String get analyticsSectionOverview => 'Assessment Overview';

  @override
  String get analyticsTotalRecorded => 'Total Recorded';

  @override
  String get analyticsValidCompletedLabel => 'Valid Completed';

  @override
  String get analyticsIncompleteBlockedLabel => 'Incomplete / Blocked';

  @override
  String get analyticsCoveredActivitiesLabel => 'Activities Covered';

  @override
  String get analyticsSectionActivities => 'Activity Performance Overview';

  @override
  String get analyticsSectionRecent => 'Recent Assessment Activity';

  @override
  String get analyticsSectionProgress => 'Progress & Comparability';

  @override
  String get analyticsViewDetailedHistory => 'View Detailed Assessment History';

  @override
  String get analyticsNoCompletedDesc => 'Complete at least one screening activity to view domain, activity, and progress summaries.';

  @override
  String get analyticsNoProgressYet => 'Complete two comparable sessions of the same activity to view longitudinal comparisons.';

  @override
  String analyticsCoveredLabel(String items) {
    return 'Covered: $items';
  }

  @override
  String analyticsMissingLabel(String items) {
    return 'Not yet covered: $items';
  }

  @override
  String get analyticsWarningsPresent => 'Quality / context notes present';

  @override
  String get cardProgressActiveSubtitle => 'Profile summary, domain coverage, and comparability overview';

  @override
  String selectedCountOnly(int count) {
    return 'Selected: $count';
  }

  @override
  String selectedCountProgress(int selected, int total) {
    return 'Selected: $selected of $total';
  }

  @override
  String pairCardBackSemantics(int slot) {
    return 'Card $slot';
  }

  @override
  String get practiceInstructionsHeading => 'How to do this activity';

  @override
  String get progressVizTitle => 'Activity Progress Trends';

  @override
  String get progressVizSubtitle => 'Comparable session history by activity (non-diagnostic)';

  @override
  String get progressOpenChartsAction => 'View Progress Charts';

  @override
  String get progressSelectActivityLabel => 'Select Activity';

  @override
  String get progressSelectMetricLabel => 'Select Metric';

  @override
  String progressEligibleCount(Object count) {
    return 'Eligible comparable observations: $count';
  }

  @override
  String get progressEmptyNoSessions => 'Complete an activity to begin building your history.';

  @override
  String get progressEmptySingleSession => 'One eligible session is available. More comparable sessions are needed to show a historical trend.';

  @override
  String get progressEmptyNoComparable => 'Historical comparison is unavailable because the recorded sessions use different or incompatible configurations.';

  @override
  String get progressAllExcludedBody => 'Some sessions are excluded because they do not contain sufficient valid data.';

  @override
  String get progressMissingMetricBody => 'This metric is not available for the selected activity.';

  @override
  String progressExcludedDetailLine(Object incomplete, Object mismatch, Object withheld) {
    return 'Excluded from trend: $incomplete incomplete/blocked, $mismatch different configuration, $withheld withheld metric.';
  }

  @override
  String get progressMetricScopeNote => 'Descriptive historical record only — does not evaluate clinical improvement or cognitive decline.';

  @override
  String get progressLegendIndependent => 'Valid comparable session';

  @override
  String get progressLegendCaveat => 'Caregiver-assisted or context-noted';

  @override
  String progressSelectedPointTitle(String label) {
    return 'Session $label';
  }

  @override
  String get progressObservationsListTitle => 'Comparable Session Points';

  @override
  String get progressLatestSnapshotLabel => 'Recorded observation';

  @override
  String get progressUnitPercent => 'Unit: % (0–100)';

  @override
  String get progressUnitMs => 'Unit: milliseconds (ms)';

  @override
  String get progressUnitScore => 'Unit: Index (0–100)';

  @override
  String get progressUnitTrials => 'Unit: count (trials)';

  @override
  String get progressDescAccuracy => 'Share of scheduled trials answered with exact match.';

  @override
  String get progressDescMedianRt => 'Median time across valid timed trial responses.';

  @override
  String get progressDescConsistency => 'Descriptive intra-session response timing regularity index.';

  @override
  String get progressDescPartialRecall => 'Average partial item overlap across scheduled trials.';

  @override
  String get progressDescPartialScan => 'Average fraction of matching target symbols found per trial.';

  @override
  String get progressDescSwitchCost => 'Exploratory median reaction-time difference between rule-switch and repeat trials.';

  @override
  String get progressDescPositional => 'Exploratory share of tapped tiles matching exact sequence order.';

  @override
  String get progressDescFirstTap => 'Exploratory average delay before tapping the first tile.';

  @override
  String get progressDescJaccard => 'Average spatial pattern intersection-over-union (Jaccard) across trials.';

  @override
  String get progressDescMirrorErrors => 'Count of mirrored-orientation distractor selections recorded.';

  @override
  String get progressDescDisparityDelta => 'Exploratory 4-block 180° versus 90° median response-time difference.';

  @override
  String progressChartSemanticsSummary(String activity, String metric, Object count, String latest) {
    return '$activity trend for $metric across $count comparable sessions, latest $latest.';
  }

  @override
  String get reportGenerateAction => 'Generate Research PDF';

  @override
  String get reportScreenSubtitle => 'Create an offline, non-diagnostic research summary from local M4 analytics.';

  @override
  String get reportConfirmProfileHeading => 'Confirm Participant Profile';

  @override
  String get reportSelectLanguageHeading => 'Report Document Language';

  @override
  String get reportLangSupportedTag => 'Supported for PDF';

  @override
  String get reportLangUnsupportedTag => 'UI only (PDF in English)';

  @override
  String get reportLanguageSupportNotice => 'Offline PDF generation currently produces verified English documents so all tables, numbers, and symbols render accurately without broken Arabic/Nastaliq or Sindhi ligatures. The application interface remains localized in Urdu and Sindhi.';

  @override
  String get reportPrivacyNoticeTitle => 'Offline Privacy & Export Notice';

  @override
  String get reportPrivacyNoticeBody => 'The generated PDF may include participant alias, session timestamps, and activity metrics. Everything stays offline on this device and is only saved or shared when you explicitly tap Save/Print or Share.';

  @override
  String get reportNoDataNotice => 'No recorded sessions found for this profile yet. Complete at least one screening activity before generating a research report.';

  @override
  String get reportGeneratingLabel => 'Generating offline PDF research summary...';

  @override
  String get reportGeneratedReadyTitle => 'Research PDF Ready';

  @override
  String reportFileInfoLine(String filename, Object kb) {
    return 'Safe filename: $filename ($kb KB)';
  }

  @override
  String get reportSavePrintAction => 'Save / Print PDF';

  @override
  String get reportShareAction => 'Share PDF';

  @override
  String get reportPreviewAction => 'Preview PDF';

  @override
  String get reportExportConfirmed => 'Platform confirmed PDF save or share action.';

  @override
  String get reportExportCanceled => 'Save or share action was canceled or not confirmed.';

  @override
  String get reportGenerationError => 'Could not generate the offline PDF report. Please try again.';

  @override
  String get reportExportError => 'Could not open the platform save or share dialog.';

  @override
  String get reportIncludedSectionsSummary => 'Includes: Cover, Research Disclaimer, Assessment Overview, 4 Domain Summaries, Comparable Historical Tables, Data Quality & Methodology Versions.';

  @override
  String get reportDisclaimerPreviewLabel => 'Research disclaimer included in PDF';
}
