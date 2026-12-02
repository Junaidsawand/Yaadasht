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
  /// **'Historical performance charts and session logs will become available in Milestone 4 once screening activities are active.'**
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
