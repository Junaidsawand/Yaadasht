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
  String get historyEmptyBody => 'Historical performance charts and session logs will become available in Milestone 4 once screening activities are active.';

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
}
