import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_sd.dart';
import 'app_localizations_ur.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('sd'),
    Locale('ur')
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Yaadasht'**
  String get appName;

  /// No description provided for @appTagline.
  ///
  /// In en, this message translates to:
  /// **'Multilingual Cognitive Screening Prototype'**
  String get appTagline;

  /// No description provided for @researchDisclaimerTitle.
  ///
  /// In en, this message translates to:
  /// **'Research Prototype Notice'**
  String get researchDisclaimerTitle;

  /// No description provided for @researchDisclaimerBody.
  ///
  /// In en, this message translates to:
  /// **'Yaadasht is an academic cognitive screening prototype. It does not diagnose Alzheimer\'s disease, dementia, or any medical condition. All data stays offline on this device.'**
  String get researchDisclaimerBody;

  /// No description provided for @onboardingWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Yaadasht'**
  String get onboardingWelcomeTitle;

  /// No description provided for @onboardingWelcomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Simple, calm cognitive screening activities designed for older adults, caregivers, and researchers.'**
  String get onboardingWelcomeSubtitle;

  /// No description provided for @onboardingOfflineNote.
  ///
  /// In en, this message translates to:
  /// **'Works 100% offline. No account or internet connection required.'**
  String get onboardingOfflineNote;

  /// No description provided for @chooseLanguage.
  ///
  /// In en, this message translates to:
  /// **'Choose Language'**
  String get chooseLanguage;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageUrdu.
  ///
  /// In en, this message translates to:
  /// **'اردو (Urdu)'**
  String get languageUrdu;

  /// No description provided for @languageSindhi.
  ///
  /// In en, this message translates to:
  /// **'سنڌي (Sindhi)'**
  String get languageSindhi;

  /// No description provided for @continueAction.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueAction;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get getStarted;

  /// No description provided for @backAction.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get backAction;

  /// No description provided for @cancelAction.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelAction;

  /// No description provided for @saveAction.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get saveAction;

  /// No description provided for @deleteAction.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteAction;

  /// No description provided for @editAction.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get editAction;

  /// No description provided for @selectAction.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get selectAction;

  /// No description provided for @navDashboard.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navDashboard;

  /// No description provided for @navAssessments.
  ///
  /// In en, this message translates to:
  /// **'Activities'**
  String get navAssessments;

  /// No description provided for @navHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get navHistory;

  /// No description provided for @navReports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get navReports;

  /// No description provided for @navProfiles.
  ///
  /// In en, this message translates to:
  /// **'Profiles'**
  String get navProfiles;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @dashboardWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get dashboardWelcome;

  /// No description provided for @dashboardWelcomeWithName.
  ///
  /// In en, this message translates to:
  /// **'Welcome, {name}'**
  String dashboardWelcomeWithName(String name);

  /// No description provided for @dashboardSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Offline cognitive screening workspace'**
  String get dashboardSubtitle;

  /// No description provided for @activeProfileLabel.
  ///
  /// In en, this message translates to:
  /// **'Active Profile'**
  String get activeProfileLabel;

  /// No description provided for @noActiveProfile.
  ///
  /// In en, this message translates to:
  /// **'No profile selected'**
  String get noActiveProfile;

  /// No description provided for @createOrSelectProfilePrompt.
  ///
  /// In en, this message translates to:
  /// **'Create or select a local profile to begin.'**
  String get createOrSelectProfilePrompt;

  /// No description provided for @switchProfileAction.
  ///
  /// In en, this message translates to:
  /// **'Switch Profile'**
  String get switchProfileAction;

  /// No description provided for @createProfileAction.
  ///
  /// In en, this message translates to:
  /// **'Create Profile'**
  String get createProfileAction;

  /// No description provided for @quickLanguageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get quickLanguageLabel;

  /// No description provided for @cardAssessmentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Cognitive Activities'**
  String get cardAssessmentsTitle;

  /// No description provided for @cardAssessmentsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'4 screening domains (Memory, Attention, Executive, Visuospatial)'**
  String get cardAssessmentsSubtitle;

  /// No description provided for @cardHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Assessment History'**
  String get cardHistoryTitle;

  /// No description provided for @cardHistorySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Past screening sessions and records'**
  String get cardHistorySubtitle;

  /// No description provided for @cardProgressTitle.
  ///
  /// In en, this message translates to:
  /// **'Progress & Trends'**
  String get cardProgressTitle;

  /// No description provided for @cardProgressSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Longitudinal performance insights'**
  String get cardProgressSubtitle;

  /// No description provided for @cardReportsTitle.
  ///
  /// In en, this message translates to:
  /// **'PDF Reports'**
  String get cardReportsTitle;

  /// No description provided for @cardReportsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Offline printable session summaries'**
  String get cardReportsSubtitle;

  /// No description provided for @cardProfilesTitle.
  ///
  /// In en, this message translates to:
  /// **'User Profiles'**
  String get cardProfilesTitle;

  /// No description provided for @cardProfilesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Manage older adult, caregiver, and researcher profiles'**
  String get cardProfilesSubtitle;

  /// No description provided for @cardSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings & Privacy'**
  String get cardSettingsTitle;

  /// No description provided for @cardSettingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Language, text size, and offline privacy details'**
  String get cardSettingsSubtitle;

  /// No description provided for @statusUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming (Milestone 2–5)'**
  String get statusUpcoming;

  /// No description provided for @statusUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Not Yet Active'**
  String get statusUnavailable;

  /// No description provided for @statusReady.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get statusReady;

  /// No description provided for @profilesTitle.
  ///
  /// In en, this message translates to:
  /// **'User Profiles'**
  String get profilesTitle;

  /// No description provided for @profilesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No Local Profiles Yet'**
  String get profilesEmptyTitle;

  /// No description provided for @profilesEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Create a local profile to store your preferred language and future screening sessions offline.'**
  String get profilesEmptyBody;

  /// No description provided for @newProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'New Profile'**
  String get newProfileTitle;

  /// No description provided for @editProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get editProfileTitle;

  /// No description provided for @profileNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Display Name or Alias'**
  String get profileNameLabel;

  /// No description provided for @profileNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., Abdul Rehman'**
  String get profileNameHint;

  /// No description provided for @profileNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter a name (at least 2 characters).'**
  String get profileNameRequired;

  /// No description provided for @profileNameTooLong.
  ///
  /// In en, this message translates to:
  /// **'Name must be 40 characters or fewer.'**
  String get profileNameTooLong;

  /// No description provided for @profileRoleLabel.
  ///
  /// In en, this message translates to:
  /// **'Profile Category'**
  String get profileRoleLabel;

  /// No description provided for @roleOlderAdult.
  ///
  /// In en, this message translates to:
  /// **'Older Adult'**
  String get roleOlderAdult;

  /// No description provided for @roleCaregiver.
  ///
  /// In en, this message translates to:
  /// **'Caregiver'**
  String get roleCaregiver;

  /// No description provided for @roleResearcher.
  ///
  /// In en, this message translates to:
  /// **'Researcher'**
  String get roleResearcher;

  /// No description provided for @profileAgeBracketLabel.
  ///
  /// In en, this message translates to:
  /// **'Age Group (Optional)'**
  String get profileAgeBracketLabel;

  /// No description provided for @ageBracketUnder60.
  ///
  /// In en, this message translates to:
  /// **'Under 60'**
  String get ageBracketUnder60;

  /// No description provided for @ageBracket60To69.
  ///
  /// In en, this message translates to:
  /// **'60–69'**
  String get ageBracket60To69;

  /// No description provided for @ageBracket70To79.
  ///
  /// In en, this message translates to:
  /// **'70–79'**
  String get ageBracket70To79;

  /// No description provided for @ageBracket80Plus.
  ///
  /// In en, this message translates to:
  /// **'80+'**
  String get ageBracket80Plus;

  /// No description provided for @ageBracketNotSpecified.
  ///
  /// In en, this message translates to:
  /// **'Prefer not to say'**
  String get ageBracketNotSpecified;

  /// No description provided for @profileLanguageLabel.
  ///
  /// In en, this message translates to:
  /// **'Preferred Language'**
  String get profileLanguageLabel;

  /// No description provided for @profileLargeTextLabel.
  ///
  /// In en, this message translates to:
  /// **'Extra Large Readable Text'**
  String get profileLargeTextLabel;

  /// No description provided for @profileLargeTextHint.
  ///
  /// In en, this message translates to:
  /// **'Increases font size for easier reading.'**
  String get profileLargeTextHint;

  /// No description provided for @activeBadge.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get activeBadge;

  /// No description provided for @deleteProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Profile?'**
  String get deleteProfileTitle;

  /// No description provided for @deleteProfileMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete \"{name}\"? Any linked local records on this device will also be removed.'**
  String deleteProfileMessage(String name);

  /// No description provided for @profileSavedMessage.
  ///
  /// In en, this message translates to:
  /// **'Profile saved locally.'**
  String get profileSavedMessage;

  /// No description provided for @profileDeletedMessage.
  ///
  /// In en, this message translates to:
  /// **'Profile deleted.'**
  String get profileDeletedMessage;

  /// No description provided for @profileSelectedMessage.
  ///
  /// In en, this message translates to:
  /// **'Active profile set to {name}.'**
  String profileSelectedMessage(String name);

  /// No description provided for @assessmentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Assessment Categories'**
  String get assessmentsTitle;

  /// No description provided for @assessmentsNotice.
  ///
  /// In en, this message translates to:
  /// **'Cognitive screening tasks will be unlocked in Milestones 2 and 3. Below are the four planned non-diagnostic domains.'**
  String get assessmentsNotice;

  /// No description provided for @domainMemoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Memory'**
  String get domainMemoryTitle;

  /// No description provided for @domainMemoryDesc.
  ///
  /// In en, this message translates to:
  /// **'Visual object recall and recognition speed.'**
  String get domainMemoryDesc;

  /// No description provided for @domainAttentionTitle.
  ///
  /// In en, this message translates to:
  /// **'Attention'**
  String get domainAttentionTitle;

  /// No description provided for @domainAttentionDesc.
  ///
  /// In en, this message translates to:
  /// **'Target identification and focus accuracy.'**
  String get domainAttentionDesc;

  /// No description provided for @domainExecutiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Executive Function'**
  String get domainExecutiveTitle;

  /// No description provided for @domainExecutiveDesc.
  ///
  /// In en, this message translates to:
  /// **'Sequencing and structured planning steps.'**
  String get domainExecutiveDesc;

  /// No description provided for @domainVisuospatialTitle.
  ///
  /// In en, this message translates to:
  /// **'Visuospatial Function'**
  String get domainVisuospatialTitle;

  /// No description provided for @domainVisuospatialDesc.
  ///
  /// In en, this message translates to:
  /// **'Visual pattern matching and spatial arrangement.'**
  String get domainVisuospatialDesc;

  /// No description provided for @milestone2Badge.
  ///
  /// In en, this message translates to:
  /// **'Planned: Milestone 2'**
  String get milestone2Badge;

  /// No description provided for @milestone3Badge.
  ///
  /// In en, this message translates to:
  /// **'Planned: Milestone 3'**
  String get milestone3Badge;

  /// No description provided for @historyTitle.
  ///
  /// In en, this message translates to:
  /// **'Assessment History'**
  String get historyTitle;

  /// No description provided for @historyEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No Completed Sessions Yet'**
  String get historyEmptyTitle;

  /// No description provided for @historyEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Historical performance charts and trend views will arrive in Milestone 5, built on the Milestone 4 offline analytics engine.'**
  String get historyEmptyBody;

  /// No description provided for @historySessionCount.
  ///
  /// In en, this message translates to:
  /// **'Recorded sessions in local database: {count}'**
  String historySessionCount(int count);

  /// No description provided for @reportsTitle.
  ///
  /// In en, this message translates to:
  /// **'Offline Reports'**
  String get reportsTitle;

  /// No description provided for @reportsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'PDF Reporting Coming in Milestone 5'**
  String get reportsEmptyTitle;

  /// No description provided for @reportsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Offline multilingual PDF report generation and printing will be enabled after assessment analytics are completed.'**
  String get reportsEmptyBody;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings & Privacy'**
  String get settingsTitle;

  /// No description provided for @settingsLanguageSection.
  ///
  /// In en, this message translates to:
  /// **'Application Language'**
  String get settingsLanguageSection;

  /// No description provided for @settingsAccessibilitySection.
  ///
  /// In en, this message translates to:
  /// **'Accessibility'**
  String get settingsAccessibilitySection;

  /// No description provided for @settingsLargeTextToggle.
  ///
  /// In en, this message translates to:
  /// **'Large Text Mode'**
  String get settingsLargeTextToggle;

  /// No description provided for @settingsLargeTextSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Scales interface typography for better legibility.'**
  String get settingsLargeTextSubtitle;

  /// No description provided for @settingsPrivacySection.
  ///
  /// In en, this message translates to:
  /// **'Offline Storage & Privacy'**
  String get settingsPrivacySection;

  /// No description provided for @settingsPrivacyBody.
  ///
  /// In en, this message translates to:
  /// **'All profile details and future screening records are stored locally in SQLite on this device. No personal identifiers (CNIC, phone, address) are collected.'**
  String get settingsPrivacyBody;

  /// No description provided for @settingsRevisitOnboarding.
  ///
  /// In en, this message translates to:
  /// **'View Welcome & Disclaimer Again'**
  String get settingsRevisitOnboarding;

  /// No description provided for @errorGenericLoad.
  ///
  /// In en, this message translates to:
  /// **'Could not load local data. Please try again.'**
  String get errorGenericLoad;

  /// No description provided for @retryAction.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retryAction;

  /// No description provided for @assessmentsActiveNotice.
  ///
  /// In en, this message translates to:
  /// **'Memory and Attention screening activities are now active offline. Executive Function and Visuospatial domains will arrive in Milestone 3.'**
  String get assessmentsActiveNotice;

  /// No description provided for @profileRequiredNotice.
  ///
  /// In en, this message translates to:
  /// **'Please create or select an active profile before starting an activity.'**
  String get profileRequiredNotice;

  /// No description provided for @startActivityAction.
  ///
  /// In en, this message translates to:
  /// **'Start Activity'**
  String get startActivityAction;

  /// No description provided for @resumeSessionBannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Unfinished Activity Found'**
  String get resumeSessionBannerTitle;

  /// No description provided for @resumeSessionBannerBody.
  ///
  /// In en, this message translates to:
  /// **'You have an unfinished {activity} session ({completed} of {total} steps saved). Resume where you left off or discard it.'**
  String resumeSessionBannerBody(String activity, int completed, int total);

  /// No description provided for @resumeAction.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get resumeAction;

  /// No description provided for @discardAction.
  ///
  /// In en, this message translates to:
  /// **'Start Fresh'**
  String get discardAction;

  /// No description provided for @caregiverAssistedLabel.
  ///
  /// In en, this message translates to:
  /// **'Caregiver assisted this session'**
  String get caregiverAssistedLabel;

  /// No description provided for @activityMemoryRecallTitle.
  ///
  /// In en, this message translates to:
  /// **'Everyday Object Recall'**
  String get activityMemoryRecallTitle;

  /// No description provided for @activityMemoryRecallDesc.
  ///
  /// In en, this message translates to:
  /// **'Study everyday objects briefly, then select the exact objects you saw.'**
  String get activityMemoryRecallDesc;

  /// No description provided for @activityMemoryRecallInst.
  ///
  /// In en, this message translates to:
  /// **'Look carefully at the objects shown on the screen. After a short pause, tap every object you saw and press Confirm.'**
  String get activityMemoryRecallInst;

  /// No description provided for @activityMemoryPairTitle.
  ///
  /// In en, this message translates to:
  /// **'Visual Pair Association'**
  String get activityMemoryPairTitle;

  /// No description provided for @activityMemoryPairDesc.
  ///
  /// In en, this message translates to:
  /// **'Remember which position held each object before the cards flip.'**
  String get activityMemoryPairDesc;

  /// No description provided for @activityMemoryPairInst.
  ///
  /// In en, this message translates to:
  /// **'Remember where each item sits on the board. After the cards turn over, tap the spot that held the asked item.'**
  String get activityMemoryPairInst;

  /// No description provided for @activityAttentionScanTitle.
  ///
  /// In en, this message translates to:
  /// **'Selective Target Identification'**
  String get activityAttentionScanTitle;

  /// No description provided for @activityAttentionScanDesc.
  ///
  /// In en, this message translates to:
  /// **'Find and tap all matching target symbols in the grid.'**
  String get activityAttentionScanDesc;

  /// No description provided for @activityAttentionScanInst.
  ///
  /// In en, this message translates to:
  /// **'Look at the target symbol shown at the top. Find and tap every matching symbol in the grid, then press Confirm.'**
  String get activityAttentionScanInst;

  /// No description provided for @activityAttentionRuleTitle.
  ///
  /// In en, this message translates to:
  /// **'Rule-Based Symbol-Digit Check'**
  String get activityAttentionRuleTitle;

  /// No description provided for @activityAttentionRuleDesc.
  ///
  /// In en, this message translates to:
  /// **'Decide whether each displayed number or pair matches the shown rule.'**
  String get activityAttentionRuleDesc;

  /// No description provided for @activityAttentionRuleInst.
  ///
  /// In en, this message translates to:
  /// **'Read the rule shown above each step. Tap \'Match\' if the display follows the rule, or \'Different\' if it does not.'**
  String get activityAttentionRuleInst;

  /// No description provided for @objectCup.
  ///
  /// In en, this message translates to:
  /// **'Cup'**
  String get objectCup;

  /// No description provided for @objectKey.
  ///
  /// In en, this message translates to:
  /// **'Key'**
  String get objectKey;

  /// No description provided for @objectBook.
  ///
  /// In en, this message translates to:
  /// **'Book'**
  String get objectBook;

  /// No description provided for @objectLamp.
  ///
  /// In en, this message translates to:
  /// **'Lamp'**
  String get objectLamp;

  /// No description provided for @objectClock.
  ///
  /// In en, this message translates to:
  /// **'Clock'**
  String get objectClock;

  /// No description provided for @objectApple.
  ///
  /// In en, this message translates to:
  /// **'Apple'**
  String get objectApple;

  /// No description provided for @objectSpoon.
  ///
  /// In en, this message translates to:
  /// **'Spoon'**
  String get objectSpoon;

  /// No description provided for @objectUmbrella.
  ///
  /// In en, this message translates to:
  /// **'Umbrella'**
  String get objectUmbrella;

  /// No description provided for @practiceBannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Ungraded Practice'**
  String get practiceBannerTitle;

  /// No description provided for @practiceMemoryRecallPrompt.
  ///
  /// In en, this message translates to:
  /// **'Practice: Remember this object, then select it on the next step.'**
  String get practiceMemoryRecallPrompt;

  /// No description provided for @practiceMemoryPairPrompt.
  ///
  /// In en, this message translates to:
  /// **'Practice: Remember which card holds the Cup, then tap its spot.'**
  String get practiceMemoryPairPrompt;

  /// No description provided for @practiceAttentionScanPrompt.
  ///
  /// In en, this message translates to:
  /// **'Practice: Tap the Star symbol below, then tap Confirm.'**
  String get practiceAttentionScanPrompt;

  /// No description provided for @practiceAttentionRuleTitle.
  ///
  /// In en, this message translates to:
  /// **'Rule Comprehension Check'**
  String get practiceAttentionRuleTitle;

  /// No description provided for @practiceAttentionRulePrompt1.
  ///
  /// In en, this message translates to:
  /// **'Check 1 of 2 — Rule: Tap Match when the number is 5.'**
  String get practiceAttentionRulePrompt1;

  /// No description provided for @practiceAttentionRulePrompt2.
  ///
  /// In en, this message translates to:
  /// **'Check 2 of 2 — Rule: Tap Match when both numbers are the same.'**
  String get practiceAttentionRulePrompt2;

  /// No description provided for @practiceCorrectFeedback.
  ///
  /// In en, this message translates to:
  /// **'Correct! You are ready to begin.'**
  String get practiceCorrectFeedback;

  /// No description provided for @practiceTryAgainFeedback.
  ///
  /// In en, this message translates to:
  /// **'Not quite—take a moment and try this practice step again.'**
  String get practiceTryAgainFeedback;

  /// No description provided for @beginScoredTrialsAction.
  ///
  /// In en, this message translates to:
  /// **'Begin Activity'**
  String get beginScoredTrialsAction;

  /// No description provided for @trialProgressLabel.
  ///
  /// In en, this message translates to:
  /// **'Step {current} of {total}'**
  String trialProgressLabel(int current, int total);

  /// No description provided for @pauseAction.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pauseAction;

  /// No description provided for @exitAction.
  ///
  /// In en, this message translates to:
  /// **'Exit'**
  String get exitAction;

  /// No description provided for @pausedOverlayTitle.
  ///
  /// In en, this message translates to:
  /// **'Activity Paused'**
  String get pausedOverlayTitle;

  /// No description provided for @pausedOverlayBody.
  ///
  /// In en, this message translates to:
  /// **'Take your time. Hidden items will restart cleanly when you resume.'**
  String get pausedOverlayBody;

  /// No description provided for @abandonDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave Activity?'**
  String get abandonDialogTitle;

  /// No description provided for @abandonDialogBody.
  ///
  /// In en, this message translates to:
  /// **'Leaving now will mark this session as abandoned and it cannot be resumed later.'**
  String get abandonDialogBody;

  /// No description provided for @stayAction.
  ///
  /// In en, this message translates to:
  /// **'Keep Going'**
  String get stayAction;

  /// No description provided for @leaveAction.
  ///
  /// In en, this message translates to:
  /// **'Leave Activity'**
  String get leaveAction;

  /// No description provided for @studyPhasePrompt.
  ///
  /// In en, this message translates to:
  /// **'Look carefully and remember these items'**
  String get studyPhasePrompt;

  /// No description provided for @retentionPhasePrompt.
  ///
  /// In en, this message translates to:
  /// **'Get ready to recall...'**
  String get retentionPhasePrompt;

  /// No description provided for @recallSelectPrompt.
  ///
  /// In en, this message translates to:
  /// **'Select {count} objects you saw'**
  String recallSelectPrompt(int count);

  /// No description provided for @pairMatchQuestion.
  ///
  /// In en, this message translates to:
  /// **'Which spot held: {objectName}?'**
  String pairMatchQuestion(String objectName);

  /// No description provided for @attentionTargetLabel.
  ///
  /// In en, this message translates to:
  /// **'Find all matching:'**
  String get attentionTargetLabel;

  /// No description provided for @ruleEqualsFive.
  ///
  /// In en, this message translates to:
  /// **'Rule: Tap Match if the number is 5'**
  String get ruleEqualsFive;

  /// No description provided for @ruleIdenticalPair.
  ///
  /// In en, this message translates to:
  /// **'Rule: Tap Match if both numbers are identical'**
  String get ruleIdenticalPair;

  /// No description provided for @ruleAscendingPlusOne.
  ///
  /// In en, this message translates to:
  /// **'Rule: Tap Match if the second number is +1 higher (e.g., 3 → 4)'**
  String get ruleAscendingPlusOne;

  /// No description provided for @confirmAction.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirmAction;

  /// No description provided for @matchAction.
  ///
  /// In en, this message translates to:
  /// **'Match'**
  String get matchAction;

  /// No description provided for @differentAction.
  ///
  /// In en, this message translates to:
  /// **'Different'**
  String get differentAction;

  /// No description provided for @timeoutNotice.
  ///
  /// In en, this message translates to:
  /// **'Time ended — moving to the next step.'**
  String get timeoutNotice;

  /// No description provided for @completionTitle.
  ///
  /// In en, this message translates to:
  /// **'Activity Complete'**
  String get completionTitle;

  /// No description provided for @completionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Descriptive Session Summary (Non-Diagnostic)'**
  String get completionSubtitle;

  /// No description provided for @metricAccuracy.
  ///
  /// In en, this message translates to:
  /// **'Exact-Match Accuracy'**
  String get metricAccuracy;

  /// No description provided for @metricPartialRecall.
  ///
  /// In en, this message translates to:
  /// **'Partial Item Recall'**
  String get metricPartialRecall;

  /// No description provided for @metricCorrectTrials.
  ///
  /// In en, this message translates to:
  /// **'Correct Steps'**
  String get metricCorrectTrials;

  /// No description provided for @metricIncorrectTrials.
  ///
  /// In en, this message translates to:
  /// **'Incorrect Steps'**
  String get metricIncorrectTrials;

  /// No description provided for @metricMissedTrials.
  ///
  /// In en, this message translates to:
  /// **'Timed-Out Steps'**
  String get metricMissedTrials;

  /// No description provided for @metricValidTimed.
  ///
  /// In en, this message translates to:
  /// **'Timed Responses'**
  String get metricValidTimed;

  /// No description provided for @metricMeanRt.
  ///
  /// In en, this message translates to:
  /// **'Mean Response Time'**
  String get metricMeanRt;

  /// No description provided for @metricMedianRt.
  ///
  /// In en, this message translates to:
  /// **'Median Response Time'**
  String get metricMedianRt;

  /// No description provided for @metricRtStd.
  ///
  /// In en, this message translates to:
  /// **'Response Time SD (Pop.)'**
  String get metricRtStd;

  /// No description provided for @metricConsistency.
  ///
  /// In en, this message translates to:
  /// **'Response Consistency Index'**
  String get metricConsistency;

  /// No description provided for @metricDuration.
  ///
  /// In en, this message translates to:
  /// **'Active Duration'**
  String get metricDuration;

  /// No description provided for @metricsNotAvailableRt.
  ///
  /// In en, this message translates to:
  /// **'No timed responses recorded'**
  String get metricsNotAvailableRt;

  /// No description provided for @millisecondsUnit.
  ///
  /// In en, this message translates to:
  /// **'{ms} ms'**
  String millisecondsUnit(String ms);

  /// No description provided for @secondsUnit.
  ///
  /// In en, this message translates to:
  /// **'{sec} s'**
  String secondsUnit(String sec);

  /// No description provided for @summaryBandAllResponded.
  ///
  /// In en, this message translates to:
  /// **'All steps completed with responses recorded.'**
  String get summaryBandAllResponded;

  /// No description provided for @summaryBandWithTimeouts.
  ///
  /// In en, this message translates to:
  /// **'Completed with some timed-out steps.'**
  String get summaryBandWithTimeouts;

  /// No description provided for @summaryBandZeroTimed.
  ///
  /// In en, this message translates to:
  /// **'Completed with zero timed responses.'**
  String get summaryBandZeroTimed;

  /// No description provided for @backToActivitiesAction.
  ///
  /// In en, this message translates to:
  /// **'Back to Activities'**
  String get backToActivitiesAction;

  /// No description provided for @backToDashboardAction.
  ///
  /// In en, this message translates to:
  /// **'Back to Home'**
  String get backToDashboardAction;

  /// No description provided for @cardAssessmentsActiveSubtitle.
  ///
  /// In en, this message translates to:
  /// **'All 4 cognitive screening domains active offline'**
  String get cardAssessmentsActiveSubtitle;

  /// No description provided for @assessmentsAllActiveNotice.
  ///
  /// In en, this message translates to:
  /// **'All four research-prototype domains (Memory, Attention, Executive Function, Visuospatial Ability) are active offline.'**
  String get assessmentsAllActiveNotice;

  /// No description provided for @activityExecSwitchTitle.
  ///
  /// In en, this message translates to:
  /// **'Alternating Cue-Rule Check'**
  String get activityExecSwitchTitle;

  /// No description provided for @activityExecSwitchDesc.
  ///
  /// In en, this message translates to:
  /// **'Classify shapes by the active Shape or Size rule as the cue alternates.'**
  String get activityExecSwitchDesc;

  /// No description provided for @activityExecSwitchInst.
  ///
  /// In en, this message translates to:
  /// **'Look at the rule badge at the top: Shape (Circle or Square) or Size (Large or Small). Tap the matching choice below. The rule may change between steps.'**
  String get activityExecSwitchInst;

  /// No description provided for @activityExecSeqTitle.
  ///
  /// In en, this message translates to:
  /// **'Rule-Ordered Tile Sequencing'**
  String get activityExecSeqTitle;

  /// No description provided for @activityExecSeqDesc.
  ///
  /// In en, this message translates to:
  /// **'Tap numbered dot tiles in ascending, descending, or filtered order.'**
  String get activityExecSeqDesc;

  /// No description provided for @activityExecSeqInst.
  ///
  /// In en, this message translates to:
  /// **'Tap the tiles in the exact order asked at the top. Each tile shows both dots and a number. Think through your order before tapping.'**
  String get activityExecSeqInst;

  /// No description provided for @activityVisMatrixTitle.
  ///
  /// In en, this message translates to:
  /// **'Grid Pattern Matrix Recall'**
  String get activityVisMatrixTitle;

  /// No description provided for @activityVisMatrixDesc.
  ///
  /// In en, this message translates to:
  /// **'Remember which squares light up in the grid and tap the same pattern.'**
  String get activityVisMatrixDesc;

  /// No description provided for @activityVisMatrixInst.
  ///
  /// In en, this message translates to:
  /// **'Watch which squares light up in the grid. After they disappear, tap the exact same squares and press Confirm.'**
  String get activityVisMatrixInst;

  /// No description provided for @activityVisRotateTitle.
  ///
  /// In en, this message translates to:
  /// **'2D Shape Turn & Match'**
  String get activityVisRotateTitle;

  /// No description provided for @activityVisRotateDesc.
  ///
  /// In en, this message translates to:
  /// **'Find the turned shape that matches the reference without mirror flips.'**
  String get activityVisRotateDesc;

  /// No description provided for @activityVisRotateInst.
  ///
  /// In en, this message translates to:
  /// **'Look at the reference shape at the top. Tap the one shape below that matches it after turning—do not pick flipped mirror shapes.'**
  String get activityVisRotateInst;

  /// No description provided for @cueRuleLabel.
  ///
  /// In en, this message translates to:
  /// **'Active Rule: {rule}'**
  String cueRuleLabel(String rule);

  /// No description provided for @cueShapeName.
  ///
  /// In en, this message translates to:
  /// **'Shape'**
  String get cueShapeName;

  /// No description provided for @cueSizeName.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get cueSizeName;

  /// No description provided for @choiceCircle.
  ///
  /// In en, this message translates to:
  /// **'Circle'**
  String get choiceCircle;

  /// No description provided for @choiceSquare.
  ///
  /// In en, this message translates to:
  /// **'Square'**
  String get choiceSquare;

  /// No description provided for @choiceLarge.
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get choiceLarge;

  /// No description provided for @choiceSmall.
  ///
  /// In en, this message translates to:
  /// **'Small'**
  String get choiceSmall;

  /// No description provided for @seqRuleAscending.
  ///
  /// In en, this message translates to:
  /// **'Tap from Smallest to Largest'**
  String get seqRuleAscending;

  /// No description provided for @seqRuleDescending.
  ///
  /// In en, this message translates to:
  /// **'Tap from Largest to Smallest'**
  String get seqRuleDescending;

  /// No description provided for @seqRuleFilteredAscending.
  ///
  /// In en, this message translates to:
  /// **'Tap ONLY solid-border tiles from Smallest to Largest (skip dashed tiles)'**
  String get seqRuleFilteredAscending;

  /// No description provided for @matrixSelectPrompt.
  ///
  /// In en, this message translates to:
  /// **'Tap the {count} squares you saw'**
  String matrixSelectPrompt(int count);

  /// No description provided for @rotationQuestionPrompt.
  ///
  /// In en, this message translates to:
  /// **'Which turned shape matches the top figure?'**
  String get rotationQuestionPrompt;

  /// No description provided for @practiceExecSwitchPrompt1.
  ///
  /// In en, this message translates to:
  /// **'Check 1 of 2 — Rule: Shape. Tap Circle.'**
  String get practiceExecSwitchPrompt1;

  /// No description provided for @practiceExecSwitchPrompt2.
  ///
  /// In en, this message translates to:
  /// **'Check 2 of 2 — Rule: Size. Tap Small.'**
  String get practiceExecSwitchPrompt2;

  /// No description provided for @practiceExecSwitchHint.
  ///
  /// In en, this message translates to:
  /// **'Hint: Look at the highlighted choice matching the active rule above.'**
  String get practiceExecSwitchHint;

  /// No description provided for @practiceExecSeqPrompt.
  ///
  /// In en, this message translates to:
  /// **'Practice: Tap 1, then 2, then 3 in ascending order.'**
  String get practiceExecSeqPrompt;

  /// No description provided for @practiceVisMatrixPrompt.
  ///
  /// In en, this message translates to:
  /// **'Practice: Remember the 2 lit squares, then tap them and press Confirm.'**
  String get practiceVisMatrixPrompt;

  /// No description provided for @practiceVisRotatePrompt.
  ///
  /// In en, this message translates to:
  /// **'Practice: Tap the turned shape below that matches the top L-shape (not the flipped mirror).'**
  String get practiceVisRotatePrompt;

  /// No description provided for @metricSwitchCost.
  ///
  /// In en, this message translates to:
  /// **'Exploratory Switch Cost (RT)'**
  String get metricSwitchCost;

  /// No description provided for @metricPositionalMatch.
  ///
  /// In en, this message translates to:
  /// **'Positional Match'**
  String get metricPositionalMatch;

  /// No description provided for @metricFirstResponseLatency.
  ///
  /// In en, this message translates to:
  /// **'Mean First-Tap Latency'**
  String get metricFirstResponseLatency;

  /// No description provided for @metricPatternOverlap.
  ///
  /// In en, this message translates to:
  /// **'Mean Pattern Overlap (Jaccard)'**
  String get metricPatternOverlap;

  /// No description provided for @metricMirrorErrors.
  ///
  /// In en, this message translates to:
  /// **'Mirror Distractor Errors'**
  String get metricMirrorErrors;

  /// No description provided for @metricAngleDisparityDelta.
  ///
  /// In en, this message translates to:
  /// **'90° vs 180° RT Difference'**
  String get metricAngleDisparityDelta;

  /// No description provided for @metricNotEnoughComparable.
  ///
  /// In en, this message translates to:
  /// **'Insufficient comparable trials'**
  String get metricNotEnoughComparable;

  /// No description provided for @expSessionCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed {attempted} of {scheduled} scheduled steps with valid responses.'**
  String expSessionCompleted(Object attempted, Object scheduled);

  /// No description provided for @expSessionCompletedWithTimeouts.
  ///
  /// In en, this message translates to:
  /// **'Completed {attempted} of {scheduled} scheduled steps ({missed} timed-out or unrecorded steps).'**
  String expSessionCompletedWithTimeouts(Object attempted, Object missed, Object scheduled);

  /// No description provided for @expSessionZeroValid.
  ///
  /// In en, this message translates to:
  /// **'Session recorded {scheduled} scheduled steps with zero valid timed responses.'**
  String expSessionZeroValid(Object scheduled);

  /// No description provided for @expSessionIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Session ({status}) cannot be included as a valid completed record.'**
  String expSessionIncomplete(Object status);

  /// No description provided for @expAccuracyDescriptive.
  ///
  /// In en, this message translates to:
  /// **'Exact-match scheduled accuracy was {scheduledPct}% ({correct} of {scheduled}); attempted-step accuracy was {attemptedPct}% ({correct} of {attempted}).'**
  String expAccuracyDescriptive(Object attempted, Object attemptedPct, Object correct, Object scheduled, Object scheduledPct);

  /// No description provided for @expRtSummary.
  ///
  /// In en, this message translates to:
  /// **'Median response time across {count} valid timed responses was {medianMs} ms (mean {meanMs} ms).'**
  String expRtSummary(Object count, Object meanMs, Object medianMs);

  /// No description provided for @expConsistencyAvailable.
  ///
  /// In en, this message translates to:
  /// **'Descriptive response consistency index was {score} across {count} valid timed responses.'**
  String expConsistencyAvailable(Object count, Object score);

  /// No description provided for @expMemoryPartialRecall.
  ///
  /// In en, this message translates to:
  /// **'Mean partial item recall across scheduled memory steps was {pct}%.'**
  String expMemoryPartialRecall(Object pct);

  /// No description provided for @expAttentionScanPartial.
  ///
  /// In en, this message translates to:
  /// **'Mean partial target hit rate across scheduled scan steps was {pct}% ({commissions} distractor taps).'**
  String expAttentionScanPartial(Object commissions, Object pct);

  /// No description provided for @expExecSwitchCost.
  ///
  /// In en, this message translates to:
  /// **'Exploratory cue-switch time difference was {deltaMs} ms (preliminary research metric).'**
  String expExecSwitchCost(Object deltaMs);

  /// No description provided for @expExecSeqPositional.
  ///
  /// In en, this message translates to:
  /// **'Mean positional sequence match across scheduled steps was {pct}% (exploratory).'**
  String expExecSeqPositional(Object pct);

  /// No description provided for @expVisMatrixOverlap.
  ///
  /// In en, this message translates to:
  /// **'Mean Jaccard spatial overlap was {jaccardPct}% across scheduled matrix steps (partial hit overlap {partialPct}%).'**
  String expVisMatrixOverlap(Object jaccardPct, Object partialPct);

  /// No description provided for @expVisRotationErrors.
  ///
  /// In en, this message translates to:
  /// **'Recorded {mirrorCount} mirror distractor selections and {structuralCount} structural distractor selections.'**
  String expVisRotationErrors(Object mirrorCount, Object structuralCount);

  /// No description provided for @expVisRotationDisparity.
  ///
  /// In en, this message translates to:
  /// **'Exploratory 4-block 180° vs 90° time difference was {deltaMs} ms (270° folded into 90° bin; 5-block excluded).'**
  String expVisRotationDisparity(Object deltaMs);

  /// No description provided for @expDomainPartialCoverage.
  ///
  /// In en, this message translates to:
  /// **'{domainName}: {completed} of {total} prototype activities have valid completed sessions (partial coverage; non-diagnostic).'**
  String expDomainPartialCoverage(Object completed, Object domainName, Object total);

  /// No description provided for @expDomainFullCoverage.
  ///
  /// In en, this message translates to:
  /// **'{domainName}: Both prototype activities ({completed} of {total}) have valid completed sessions (descriptive grouping; non-diagnostic).'**
  String expDomainFullCoverage(Object completed, Object domainName, Object total);

  /// No description provided for @expDomainEmpty.
  ///
  /// In en, this message translates to:
  /// **'{domainName}: No valid completed sessions recorded yet.'**
  String expDomainEmpty(Object domainName);

  /// No description provided for @expDomainMissingActivity.
  ///
  /// In en, this message translates to:
  /// **'{domainName}: No valid completed sessions yet for {activityName}.'**
  String expDomainMissingActivity(Object activityName, Object domainName);

  /// No description provided for @expLongitudinalDiffPct.
  ///
  /// In en, this message translates to:
  /// **'{metricName} measured {laterVal}% in this session versus {earlierVal}% earlier (change of {deltaPp} pp, {direction}).'**
  String expLongitudinalDiffPct(Object deltaPp, Object direction, Object earlierVal, Object laterVal, Object metricName);

  /// No description provided for @expLongitudinalDiffRt.
  ///
  /// In en, this message translates to:
  /// **'{metricName} measured {laterMs} ms in this session versus {earlierMs} ms earlier (difference of {deltaMs} ms, {direction}).'**
  String expLongitudinalDiffRt(Object deltaMs, Object direction, Object earlierMs, Object laterMs, Object metricName);

  /// No description provided for @expLongitudinalNoDiff.
  ///
  /// In en, this message translates to:
  /// **'{metricName} showed no meaningful numerical difference between sessions ({earlierVal} vs {laterVal}).'**
  String expLongitudinalNoDiff(Object earlierVal, Object laterVal, Object metricName);

  /// No description provided for @expInsufficientDataForMetric.
  ///
  /// In en, this message translates to:
  /// **'Observation withheld for {metricName}: recorded {observed} of {required} required valid observations ({reason}).'**
  String expInsufficientDataForMetric(Object metricName, Object observed, Object reason, Object required);

  /// No description provided for @expSessionsNotComparable.
  ///
  /// In en, this message translates to:
  /// **'Longitudinal comparison unavailable for {metricName} ({reason}).'**
  String expSessionsNotComparable(Object metricName, Object reason);

  /// No description provided for @expRepeatedExposureCaveat.
  ///
  /// In en, this message translates to:
  /// **'Repeated exposure caveat: {priorTrials} earlier session(s) had recorded trials ({priorCompleted} completed). Familiarity, fatigue, or testing conditions may influence scores.'**
  String expRepeatedExposureCaveat(Object priorCompleted, Object priorTrials);

  /// No description provided for @expRepeatedExposureAssistedCaveat.
  ///
  /// In en, this message translates to:
  /// **'Repeated exposure caveat: {priorTrials} earlier session(s) had recorded trials ({priorCompleted} completed; {priorAssisted} caregiver-assisted, which does not represent independent participation). Familiarity, fatigue, or assistance conditions may influence scores.'**
  String expRepeatedExposureAssistedCaveat(Object priorAssisted, Object priorCompleted, Object priorTrials);

  /// No description provided for @expQualityCaregiverAssisted.
  ///
  /// In en, this message translates to:
  /// **'Context note: Caregiver assistance was recorded for this session.'**
  String get expQualityCaregiverAssisted;

  /// No description provided for @expQualityInterruptionUnknown.
  ///
  /// In en, this message translates to:
  /// **'Context note: Prior pause or recovery transitions are not logged on completed records under database schema v3.'**
  String get expQualityInterruptionUnknown;

  /// No description provided for @expQualityMissingPlan.
  ///
  /// In en, this message translates to:
  /// **'Quality warning: Original session plan unavailable; denominator uses {recorded} recorded rows only.'**
  String expQualityMissingPlan(Object recorded);

  /// No description provided for @expQualityFastRts.
  ///
  /// In en, this message translates to:
  /// **'Quality note: {count} response(s) occurred faster than 100 ms.'**
  String expQualityFastRts(Object count);

  /// No description provided for @expQualityDurationMismatch.
  ///
  /// In en, this message translates to:
  /// **'Quality warning: Active duration was withheld because persisted duration counters differed.'**
  String get expQualityDurationMismatch;

  /// No description provided for @dirIncreased.
  ///
  /// In en, this message translates to:
  /// **'increased'**
  String get dirIncreased;

  /// No description provided for @dirDecreased.
  ///
  /// In en, this message translates to:
  /// **'decreased'**
  String get dirDecreased;

  /// No description provided for @dirNoMeaningfulDiff.
  ///
  /// In en, this message translates to:
  /// **'no meaningful numerical difference'**
  String get dirNoMeaningfulDiff;

  /// No description provided for @analyticsSectionDomains.
  ///
  /// In en, this message translates to:
  /// **'Domain Overview'**
  String get analyticsSectionDomains;

  /// No description provided for @analyticsSectionSessions.
  ///
  /// In en, this message translates to:
  /// **'Session History & Metrics'**
  String get analyticsSectionSessions;

  /// No description provided for @analyticsSessionDetailsLabel.
  ///
  /// In en, this message translates to:
  /// **'Explanations & Data Quality'**
  String get analyticsSessionDetailsLabel;

  /// No description provided for @analyticsMetricWithheld.
  ///
  /// In en, this message translates to:
  /// **'Withheld'**
  String get analyticsMetricWithheld;

  /// No description provided for @analyticsExploratoryTag.
  ///
  /// In en, this message translates to:
  /// **'Exploratory'**
  String get analyticsExploratoryTag;

  /// No description provided for @analyticsBlockedSessionTag.
  ///
  /// In en, this message translates to:
  /// **'Blocked / Incomplete'**
  String get analyticsBlockedSessionTag;

  /// No description provided for @analyticsIncompleteCountNote.
  ///
  /// In en, this message translates to:
  /// **'Incomplete or blocked sessions in local records: {count}'**
  String analyticsIncompleteCountNote(int count);

  /// No description provided for @analyticsStartFirstActivity.
  ///
  /// In en, this message translates to:
  /// **'Go to Activities'**
  String get analyticsStartFirstActivity;

  /// No description provided for @analyticsValidCompletedCount.
  ///
  /// In en, this message translates to:
  /// **'{valid} valid completed of {total} recorded session(s)'**
  String analyticsValidCompletedCount(Object total, Object valid);

  /// No description provided for @analyticsNoComparableBaseline.
  ///
  /// In en, this message translates to:
  /// **'No prior comparable baseline yet'**
  String get analyticsNoComparableBaseline;

  /// No description provided for @analyticsDashboardTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile Analytics'**
  String get analyticsDashboardTitle;

  /// No description provided for @analyticsDashboardSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Descriptive overview of offline screening sessions'**
  String get analyticsDashboardSubtitle;

  /// No description provided for @analyticsSectionOverview.
  ///
  /// In en, this message translates to:
  /// **'Assessment Overview'**
  String get analyticsSectionOverview;

  /// No description provided for @analyticsTotalRecorded.
  ///
  /// In en, this message translates to:
  /// **'Total Recorded'**
  String get analyticsTotalRecorded;

  /// No description provided for @analyticsValidCompletedLabel.
  ///
  /// In en, this message translates to:
  /// **'Valid Completed'**
  String get analyticsValidCompletedLabel;

  /// No description provided for @analyticsIncompleteBlockedLabel.
  ///
  /// In en, this message translates to:
  /// **'Incomplete / Blocked'**
  String get analyticsIncompleteBlockedLabel;

  /// No description provided for @analyticsCoveredActivitiesLabel.
  ///
  /// In en, this message translates to:
  /// **'Activities Covered'**
  String get analyticsCoveredActivitiesLabel;

  /// No description provided for @analyticsSectionActivities.
  ///
  /// In en, this message translates to:
  /// **'Activity Performance Overview'**
  String get analyticsSectionActivities;

  /// No description provided for @analyticsSectionRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent Assessment Activity'**
  String get analyticsSectionRecent;

  /// No description provided for @analyticsSectionProgress.
  ///
  /// In en, this message translates to:
  /// **'Progress & Comparability'**
  String get analyticsSectionProgress;

  /// No description provided for @analyticsViewDetailedHistory.
  ///
  /// In en, this message translates to:
  /// **'View Detailed Assessment History'**
  String get analyticsViewDetailedHistory;

  /// No description provided for @analyticsNoCompletedDesc.
  ///
  /// In en, this message translates to:
  /// **'Complete at least one screening activity to view domain, activity, and progress summaries.'**
  String get analyticsNoCompletedDesc;

  /// No description provided for @analyticsNoProgressYet.
  ///
  /// In en, this message translates to:
  /// **'Complete two comparable sessions of the same activity to view longitudinal comparisons.'**
  String get analyticsNoProgressYet;

  /// No description provided for @analyticsCoveredLabel.
  ///
  /// In en, this message translates to:
  /// **'Covered: {items}'**
  String analyticsCoveredLabel(String items);

  /// No description provided for @analyticsMissingLabel.
  ///
  /// In en, this message translates to:
  /// **'Not yet covered: {items}'**
  String analyticsMissingLabel(String items);

  /// No description provided for @analyticsWarningsPresent.
  ///
  /// In en, this message translates to:
  /// **'Quality / context notes present'**
  String get analyticsWarningsPresent;

  /// No description provided for @cardProgressActiveSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Profile summary, domain coverage, and comparability overview'**
  String get cardProgressActiveSubtitle;

  /// No description provided for @selectedCountOnly.
  ///
  /// In en, this message translates to:
  /// **'Selected: {count}'**
  String selectedCountOnly(int count);

  /// No description provided for @selectedCountProgress.
  ///
  /// In en, this message translates to:
  /// **'Selected: {selected} of {total}'**
  String selectedCountProgress(int selected, int total);

  /// No description provided for @pairCardBackSemantics.
  ///
  /// In en, this message translates to:
  /// **'Card {slot}'**
  String pairCardBackSemantics(int slot);

  /// No description provided for @practiceInstructionsHeading.
  ///
  /// In en, this message translates to:
  /// **'How to do this activity'**
  String get practiceInstructionsHeading;

  /// No description provided for @progressVizTitle.
  ///
  /// In en, this message translates to:
  /// **'Activity Progress Trends'**
  String get progressVizTitle;

  /// No description provided for @progressVizSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Comparable session history by activity (non-diagnostic)'**
  String get progressVizSubtitle;

  /// No description provided for @progressOpenChartsAction.
  ///
  /// In en, this message translates to:
  /// **'View Progress Charts'**
  String get progressOpenChartsAction;

  /// No description provided for @progressSelectActivityLabel.
  ///
  /// In en, this message translates to:
  /// **'Select Activity'**
  String get progressSelectActivityLabel;

  /// No description provided for @progressSelectMetricLabel.
  ///
  /// In en, this message translates to:
  /// **'Select Metric'**
  String get progressSelectMetricLabel;

  /// No description provided for @progressEligibleCount.
  ///
  /// In en, this message translates to:
  /// **'Eligible comparable observations: {count}'**
  String progressEligibleCount(Object count);

  /// No description provided for @progressEmptyNoSessions.
  ///
  /// In en, this message translates to:
  /// **'Complete an activity to begin building your history.'**
  String get progressEmptyNoSessions;

  /// No description provided for @progressEmptySingleSession.
  ///
  /// In en, this message translates to:
  /// **'One eligible session is available. More comparable sessions are needed to show a historical trend.'**
  String get progressEmptySingleSession;

  /// No description provided for @progressEmptyNoComparable.
  ///
  /// In en, this message translates to:
  /// **'Historical comparison is unavailable because the recorded sessions use different or incompatible configurations.'**
  String get progressEmptyNoComparable;

  /// No description provided for @progressAllExcludedBody.
  ///
  /// In en, this message translates to:
  /// **'Some sessions are excluded because they do not contain sufficient valid data.'**
  String get progressAllExcludedBody;

  /// No description provided for @progressMissingMetricBody.
  ///
  /// In en, this message translates to:
  /// **'This metric is not available for the selected activity.'**
  String get progressMissingMetricBody;

  /// No description provided for @progressExcludedDetailLine.
  ///
  /// In en, this message translates to:
  /// **'Excluded from trend: {incomplete} incomplete/blocked, {mismatch} different configuration, {withheld} withheld metric.'**
  String progressExcludedDetailLine(Object incomplete, Object mismatch, Object withheld);

  /// No description provided for @progressMetricScopeNote.
  ///
  /// In en, this message translates to:
  /// **'Descriptive historical record only — does not evaluate clinical improvement or cognitive decline.'**
  String get progressMetricScopeNote;

  /// No description provided for @progressLegendIndependent.
  ///
  /// In en, this message translates to:
  /// **'Valid comparable session'**
  String get progressLegendIndependent;

  /// No description provided for @progressLegendCaveat.
  ///
  /// In en, this message translates to:
  /// **'Caregiver-assisted or context-noted'**
  String get progressLegendCaveat;

  /// No description provided for @progressSelectedPointTitle.
  ///
  /// In en, this message translates to:
  /// **'Session {label}'**
  String progressSelectedPointTitle(String label);

  /// No description provided for @progressObservationsListTitle.
  ///
  /// In en, this message translates to:
  /// **'Comparable Session Points'**
  String get progressObservationsListTitle;

  /// No description provided for @progressLatestSnapshotLabel.
  ///
  /// In en, this message translates to:
  /// **'Recorded observation'**
  String get progressLatestSnapshotLabel;

  /// No description provided for @progressUnitPercent.
  ///
  /// In en, this message translates to:
  /// **'Unit: % (0–100)'**
  String get progressUnitPercent;

  /// No description provided for @progressUnitMs.
  ///
  /// In en, this message translates to:
  /// **'Unit: milliseconds (ms)'**
  String get progressUnitMs;

  /// No description provided for @progressUnitScore.
  ///
  /// In en, this message translates to:
  /// **'Unit: Index (0–100)'**
  String get progressUnitScore;

  /// No description provided for @progressUnitTrials.
  ///
  /// In en, this message translates to:
  /// **'Unit: count (trials)'**
  String get progressUnitTrials;

  /// No description provided for @progressDescAccuracy.
  ///
  /// In en, this message translates to:
  /// **'Share of scheduled trials answered with exact match.'**
  String get progressDescAccuracy;

  /// No description provided for @progressDescMedianRt.
  ///
  /// In en, this message translates to:
  /// **'Median time across valid timed trial responses.'**
  String get progressDescMedianRt;

  /// No description provided for @progressDescConsistency.
  ///
  /// In en, this message translates to:
  /// **'Descriptive intra-session response timing regularity index.'**
  String get progressDescConsistency;

  /// No description provided for @progressDescPartialRecall.
  ///
  /// In en, this message translates to:
  /// **'Average partial item overlap across scheduled trials.'**
  String get progressDescPartialRecall;

  /// No description provided for @progressDescPartialScan.
  ///
  /// In en, this message translates to:
  /// **'Average fraction of matching target symbols found per trial.'**
  String get progressDescPartialScan;

  /// No description provided for @progressDescSwitchCost.
  ///
  /// In en, this message translates to:
  /// **'Exploratory median reaction-time difference between rule-switch and repeat trials.'**
  String get progressDescSwitchCost;

  /// No description provided for @progressDescPositional.
  ///
  /// In en, this message translates to:
  /// **'Exploratory share of tapped tiles matching exact sequence order.'**
  String get progressDescPositional;

  /// No description provided for @progressDescFirstTap.
  ///
  /// In en, this message translates to:
  /// **'Exploratory average delay before tapping the first tile.'**
  String get progressDescFirstTap;

  /// No description provided for @progressDescJaccard.
  ///
  /// In en, this message translates to:
  /// **'Average spatial pattern intersection-over-union (Jaccard) across trials.'**
  String get progressDescJaccard;

  /// No description provided for @progressDescMirrorErrors.
  ///
  /// In en, this message translates to:
  /// **'Count of mirrored-orientation distractor selections recorded.'**
  String get progressDescMirrorErrors;

  /// No description provided for @progressDescDisparityDelta.
  ///
  /// In en, this message translates to:
  /// **'Exploratory 4-block 180° versus 90° median response-time difference.'**
  String get progressDescDisparityDelta;

  /// No description provided for @progressChartSemanticsSummary.
  ///
  /// In en, this message translates to:
  /// **'{activity} trend for {metric} across {count} comparable sessions, latest {latest}.'**
  String progressChartSemanticsSummary(String activity, String metric, Object count, String latest);

  /// No description provided for @reportGenerateAction.
  ///
  /// In en, this message translates to:
  /// **'Generate Research PDF'**
  String get reportGenerateAction;

  /// No description provided for @reportScreenSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Create an offline, non-diagnostic research summary from local M4 analytics.'**
  String get reportScreenSubtitle;

  /// No description provided for @reportConfirmProfileHeading.
  ///
  /// In en, this message translates to:
  /// **'Confirm Participant Profile'**
  String get reportConfirmProfileHeading;

  /// No description provided for @reportSelectLanguageHeading.
  ///
  /// In en, this message translates to:
  /// **'Report Document Language'**
  String get reportSelectLanguageHeading;

  /// No description provided for @reportLangSupportedTag.
  ///
  /// In en, this message translates to:
  /// **'Supported for PDF'**
  String get reportLangSupportedTag;

  /// No description provided for @reportLangUnsupportedTag.
  ///
  /// In en, this message translates to:
  /// **'UI only (PDF in English)'**
  String get reportLangUnsupportedTag;

  /// No description provided for @reportLanguageSupportNotice.
  ///
  /// In en, this message translates to:
  /// **'Offline PDF generation currently produces verified English documents so all tables, numbers, and symbols render accurately without broken Arabic/Nastaliq or Sindhi ligatures. The application interface remains localized in Urdu and Sindhi.'**
  String get reportLanguageSupportNotice;

  /// No description provided for @reportPrivacyNoticeTitle.
  ///
  /// In en, this message translates to:
  /// **'Offline Privacy & Export Notice'**
  String get reportPrivacyNoticeTitle;

  /// No description provided for @reportPrivacyNoticeBody.
  ///
  /// In en, this message translates to:
  /// **'The generated PDF may include participant alias, session timestamps, and activity metrics. Everything stays offline on this device and is only saved or shared when you explicitly tap Save/Print or Share.'**
  String get reportPrivacyNoticeBody;

  /// No description provided for @reportNoDataNotice.
  ///
  /// In en, this message translates to:
  /// **'No recorded sessions found for this profile yet. Complete at least one screening activity before generating a research report.'**
  String get reportNoDataNotice;

  /// No description provided for @reportGeneratingLabel.
  ///
  /// In en, this message translates to:
  /// **'Generating offline PDF research summary...'**
  String get reportGeneratingLabel;

  /// No description provided for @reportGeneratedReadyTitle.
  ///
  /// In en, this message translates to:
  /// **'Research PDF Ready'**
  String get reportGeneratedReadyTitle;

  /// No description provided for @reportFileInfoLine.
  ///
  /// In en, this message translates to:
  /// **'Safe filename: {filename} ({kb} KB)'**
  String reportFileInfoLine(String filename, Object kb);

  /// No description provided for @reportSavePrintAction.
  ///
  /// In en, this message translates to:
  /// **'Save / Print PDF'**
  String get reportSavePrintAction;

  /// No description provided for @reportShareAction.
  ///
  /// In en, this message translates to:
  /// **'Share PDF'**
  String get reportShareAction;

  /// No description provided for @reportPreviewAction.
  ///
  /// In en, this message translates to:
  /// **'Preview PDF'**
  String get reportPreviewAction;

  /// No description provided for @reportExportConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Platform confirmed PDF save or share action.'**
  String get reportExportConfirmed;

  /// No description provided for @reportExportCanceled.
  ///
  /// In en, this message translates to:
  /// **'Save or share action was canceled or not confirmed.'**
  String get reportExportCanceled;

  /// No description provided for @reportGenerationError.
  ///
  /// In en, this message translates to:
  /// **'Could not generate the offline PDF report. Please try again.'**
  String get reportGenerationError;

  /// No description provided for @reportExportError.
  ///
  /// In en, this message translates to:
  /// **'Could not open the platform save or share dialog.'**
  String get reportExportError;

  /// No description provided for @reportIncludedSectionsSummary.
  ///
  /// In en, this message translates to:
  /// **'Includes: Cover, Research Disclaimer, Assessment Overview, 4 Domain Summaries, Comparable Historical Tables, Data Quality & Methodology Versions.'**
  String get reportIncludedSectionsSummary;

  /// No description provided for @reportDisclaimerPreviewLabel.
  ///
  /// In en, this message translates to:
  /// **'Research disclaimer included in PDF'**
  String get reportDisclaimerPreviewLabel;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'sd', 'ur'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en': return AppLocalizationsEn();
    case 'sd': return AppLocalizationsSd();
    case 'ur': return AppLocalizationsUr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
