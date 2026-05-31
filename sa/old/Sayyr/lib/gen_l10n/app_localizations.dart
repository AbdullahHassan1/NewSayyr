import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen_l10n/app_localizations.dart';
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
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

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
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en')
  ];

  /// The title of the application
  ///
  /// In en, this message translates to:
  /// **'Sayyr'**
  String get appTitle;

  /// Settings page title
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// Account section header
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// Personal information option
  ///
  /// In en, this message translates to:
  /// **'Personal Information'**
  String get personalInfo;

  /// Personal information subtitle
  ///
  /// In en, this message translates to:
  /// **'Email and date of birth'**
  String get personalInfoSubtitle;

  /// Language option
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// Language selection subtitle
  ///
  /// In en, this message translates to:
  /// **'Choose app language'**
  String get languageSubtitle;

  /// Support section header
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get support;

  /// Contact us option
  ///
  /// In en, this message translates to:
  /// **'Contact Us'**
  String get contactUs;

  /// Sign out button
  ///
  /// In en, this message translates to:
  /// **'Sign Out'**
  String get signOut;

  /// Language selection page title
  ///
  /// In en, this message translates to:
  /// **'Language Selection'**
  String get languageSelection;

  /// Select app language instruction
  ///
  /// In en, this message translates to:
  /// **'Choose the app language'**
  String get selectLanguage;

  /// Arabic language name
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get arabic;

  /// English language name
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// Current language label
  ///
  /// In en, this message translates to:
  /// **'Current Language'**
  String get currentLanguage;

  /// Language changed success message
  ///
  /// In en, this message translates to:
  /// **'Language changed successfully'**
  String get languageChanged;

  /// Restart app message
  ///
  /// In en, this message translates to:
  /// **'You may need to restart the app to see all changes'**
  String get restartApp;

  /// Theme selection page title
  ///
  /// In en, this message translates to:
  /// **'Theme Selection'**
  String get themeSelection;

  /// Select app theme instruction
  ///
  /// In en, this message translates to:
  /// **'Choose the app theme'**
  String get selectTheme;

  /// Light theme name
  ///
  /// In en, this message translates to:
  /// **'Light Theme'**
  String get lightTheme;

  /// Dark theme name
  ///
  /// In en, this message translates to:
  /// **'Dark Theme'**
  String get darkTheme;

  /// System theme name
  ///
  /// In en, this message translates to:
  /// **'System Theme'**
  String get systemTheme;

  /// Light theme description
  ///
  /// In en, this message translates to:
  /// **'Bright theme comfortable for daytime'**
  String get lightThemeDescription;

  /// Dark theme description
  ///
  /// In en, this message translates to:
  /// **'Dark theme that\'s easy on the eyes at night'**
  String get darkThemeDescription;

  /// System theme description
  ///
  /// In en, this message translates to:
  /// **'Follows your device\'s theme settings'**
  String get systemThemeDescription;

  /// Current theme label
  ///
  /// In en, this message translates to:
  /// **'Current Theme'**
  String get currentTheme;

  /// Theme changed success message
  ///
  /// In en, this message translates to:
  /// **'Theme changed to'**
  String get themeChanged;

  /// Theme selection information
  ///
  /// In en, this message translates to:
  /// **'The theme will be applied to all app screens immediately'**
  String get themeSelectionInfo;

  /// Appearance section header
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// Appearance subtitle
  ///
  /// In en, this message translates to:
  /// **'Choose app theme'**
  String get appearanceSubtitle;

  /// Welcome screen title
  ///
  /// In en, this message translates to:
  /// **'Welcome to Sayyr'**
  String get welcomeTitle;

  /// Welcome screen subtitle
  ///
  /// In en, this message translates to:
  /// **'Discover new places and share your experiences'**
  String get welcomeSubtitle;

  /// Login button text
  ///
  /// In en, this message translates to:
  /// **'Log In'**
  String get login;

  /// Create account button text
  ///
  /// In en, this message translates to:
  /// **'Create New Account'**
  String get createAccount;

  /// Username field label
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get username;

  /// Email field label
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// Password field label
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// Confirm password field label
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get confirmPassword;

  /// Forgot password link
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get forgotPassword;

  /// Don't have account question
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get dontHaveAccount;

  /// Already have account question
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get alreadyHaveAccount;

  /// Sign up button text
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get signup;

  /// Divider text for social login
  ///
  /// In en, this message translates to:
  /// **'Or continue with'**
  String get orContinueWith;

  /// Google login button
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueWithGoogle;

  /// Terms agreement text
  ///
  /// In en, this message translates to:
  /// **'By signing up, you agree to our'**
  String get agreeToTerms;

  /// Terms and conditions link
  ///
  /// In en, this message translates to:
  /// **'Terms and Conditions'**
  String get termsAndConditions;

  /// Conjunction word
  ///
  /// In en, this message translates to:
  /// **'and'**
  String get and;

  /// Privacy policy link
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// Verifying loading message
  ///
  /// In en, this message translates to:
  /// **'Verifying...'**
  String get verifying;

  /// Username exists error
  ///
  /// In en, this message translates to:
  /// **'Username already exists'**
  String get usernameAlreadyExists;

  /// Username too long error
  ///
  /// In en, this message translates to:
  /// **'Username is too long'**
  String get usernameTooLong;

  /// Username available success
  ///
  /// In en, this message translates to:
  /// **'Username available'**
  String get usernameAvailable;

  /// Username minimum length error
  ///
  /// In en, this message translates to:
  /// **'Username must be at least 3 characters'**
  String get usernameMinLength;

  /// Name field label
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// Name too long error
  ///
  /// In en, this message translates to:
  /// **'Name is too long'**
  String get nameTooLong;

  /// Profile screen title
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// Edit profile button/screen title
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get editProfile;

  /// Save profile button
  ///
  /// In en, this message translates to:
  /// **'Save Profile'**
  String get saveProfile;

  /// Profile saved success message
  ///
  /// In en, this message translates to:
  /// **'Profile saved successfully'**
  String get profileSavedSuccessfully;

  /// Photo gallery option
  ///
  /// In en, this message translates to:
  /// **'Photo Gallery'**
  String get photoGallery;

  /// Camera option
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get camera;

  /// Remove photo option
  ///
  /// In en, this message translates to:
  /// **'Remove Photo'**
  String get removePhoto;

  /// Image too large error
  ///
  /// In en, this message translates to:
  /// **'Image is too large ({size}). Maximum is {maxSize}.'**
  String imageTooLarge(String size, String maxSize);

  /// OK button
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// Permission denied error
  ///
  /// In en, this message translates to:
  /// **'Permission to {source} was not granted'**
  String permissionDenied(String source);

  /// Settings action button
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsAction;

  /// Generic error message
  ///
  /// In en, this message translates to:
  /// **'An error occurred: {message}'**
  String errorOccurred(String message);

  /// Photo removed message
  ///
  /// In en, this message translates to:
  /// **'Profile photo removed'**
  String get profilePhotoRemoved;

  /// Undo action
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// Gender field label
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get gender;

  /// Male gender option
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get male;

  /// Female gender option
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get female;

  /// Prefer not to say gender option
  ///
  /// In en, this message translates to:
  /// **'Prefer not to say'**
  String get preferNotToSay;

  /// Select gender prompt
  ///
  /// In en, this message translates to:
  /// **'Select Gender'**
  String get selectGender;

  /// Date of birth field
  ///
  /// In en, this message translates to:
  /// **'Date of Birth'**
  String get dateOfBirth;

  /// Explore tab/section
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get explore;

  /// Search tab/section
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// Plans tab/section
  ///
  /// In en, this message translates to:
  /// **'Plans'**
  String get plans;

  /// Collections tab/section
  ///
  /// In en, this message translates to:
  /// **'Collections'**
  String get collections;

  /// Your plans title
  ///
  /// In en, this message translates to:
  /// **'Your Plans'**
  String get yourPlans;

  /// Your collections title
  ///
  /// In en, this message translates to:
  /// **'Your Collections'**
  String get yourCollections;

  /// Interests section title
  ///
  /// In en, this message translates to:
  /// **'Interests'**
  String get interests;

  /// Select interests instruction
  ///
  /// In en, this message translates to:
  /// **'Select Your Interests'**
  String get selectInterests;

  /// Select interests subtitle
  ///
  /// In en, this message translates to:
  /// **'Choose at least 3 interests to help us personalize your experience'**
  String get selectInterestsSubtitle;

  /// Continue button
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueButton;

  /// Skip button
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// Creating account loading message
  ///
  /// In en, this message translates to:
  /// **'Creating account...'**
  String get creatingAccount;

  /// Favorite sport question
  ///
  /// In en, this message translates to:
  /// **'What is your favorite sport?'**
  String get whatIsFavoriteSport;

  /// Favorite cuisine question
  ///
  /// In en, this message translates to:
  /// **'What is your favorite cuisine?'**
  String get whatIsFavoriteCuisine;

  /// Favorite teams question
  ///
  /// In en, this message translates to:
  /// **'What are your favorite teams?'**
  String get whatAreFavoriteTeams;

  /// Cultural interests question
  ///
  /// In en, this message translates to:
  /// **'What are your cultural interests?'**
  String get whatAreCulturalInterests;

  /// Loading error message
  ///
  /// In en, this message translates to:
  /// **'An error occurred while loading data'**
  String get loadingError;

  /// Date of birth updated message
  ///
  /// In en, this message translates to:
  /// **'Date of birth updated successfully'**
  String get dateOfBirthUpdated;

  /// Update date of birth error
  ///
  /// In en, this message translates to:
  /// **'An error occurred while updating date of birth'**
  String get updateDateOfBirthError;

  /// Create new plan button
  ///
  /// In en, this message translates to:
  /// **'Create New Plan'**
  String get createNewPlan;

  /// Plan name field
  ///
  /// In en, this message translates to:
  /// **'Plan Name'**
  String get planName;

  /// Enter plan name hint
  ///
  /// In en, this message translates to:
  /// **'Enter plan name'**
  String get enterPlanName;

  /// Please enter plan name validation
  ///
  /// In en, this message translates to:
  /// **'Please enter a plan name'**
  String get pleaseEnterPlanName;

  /// Create button
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get create;

  /// Cancel button
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// Add destination button
  ///
  /// In en, this message translates to:
  /// **'Add Destination'**
  String get addDestination;

  /// No destinations message
  ///
  /// In en, this message translates to:
  /// **'No destinations added yet'**
  String get noDestinations;

  /// No current plans message
  ///
  /// In en, this message translates to:
  /// **'No current plans'**
  String get noCurrentPlans;

  /// Create new collection button
  ///
  /// In en, this message translates to:
  /// **'Create New Collection'**
  String get createNewCollection;

  /// Collection name field
  ///
  /// In en, this message translates to:
  /// **'Collection Name'**
  String get collectionName;

  /// Enter collection name hint
  ///
  /// In en, this message translates to:
  /// **'Enter collection name'**
  String get enterCollectionName;

  /// Select icon instruction
  ///
  /// In en, this message translates to:
  /// **'Select Icon'**
  String get selectIcon;

  /// Add to collection button
  ///
  /// In en, this message translates to:
  /// **'Add to Collection'**
  String get addToCollection;

  /// Save button
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// Delete button
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// Edit button
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// Share button
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// Favorites section
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get favorites;

  /// Add to favorites action
  ///
  /// In en, this message translates to:
  /// **'Add to Favorites'**
  String get addToFavorites;

  /// Remove from favorites action
  ///
  /// In en, this message translates to:
  /// **'Remove from Favorites'**
  String get removeFromFavorites;

  /// Search destinations hint
  ///
  /// In en, this message translates to:
  /// **'Search destinations'**
  String get searchDestinations;

  /// Nearby places section
  ///
  /// In en, this message translates to:
  /// **'Nearby Places'**
  String get nearbyPlaces;

  /// Top rated section
  ///
  /// In en, this message translates to:
  /// **'Top Rated'**
  String get topRated;

  /// Recommended section
  ///
  /// In en, this message translates to:
  /// **'Recommended'**
  String get recommended;

  /// Categories section
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categories;

  /// View all button
  ///
  /// In en, this message translates to:
  /// **'View All'**
  String get viewAll;

  /// Loading message
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// No results message
  ///
  /// In en, this message translates to:
  /// **'No results found'**
  String get noResults;

  /// Try again button
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get tryAgain;

  /// Get directions button
  ///
  /// In en, this message translates to:
  /// **'Get Directions'**
  String get getDirections;

  /// Opening hours label
  ///
  /// In en, this message translates to:
  /// **'Opening Hours'**
  String get openingHours;

  /// Phone number label
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get phoneNumber;

  /// Website label
  ///
  /// In en, this message translates to:
  /// **'Website'**
  String get website;

  /// Address label
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get address;

  /// Rating label
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get rating;

  /// Reviews label
  ///
  /// In en, this message translates to:
  /// **'Reviews'**
  String get reviews;

  /// Photos label
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get photos;

  /// Description label
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get description;

  /// Overview label
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get overview;

  /// Details label
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get details;

  /// Location label
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get location;

  /// Select location button
  ///
  /// In en, this message translates to:
  /// **'Select Location'**
  String get selectLocation;

  /// Current location option
  ///
  /// In en, this message translates to:
  /// **'Current Location'**
  String get currentLocation;

  /// Search location hint
  ///
  /// In en, this message translates to:
  /// **'Search for a location'**
  String get searchLocation;

  /// Confirm button
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// Back button
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// Next button
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// Done button
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// Close button
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// Yes button
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yes;

  /// No button
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get no;

  /// Confirmation question
  ///
  /// In en, this message translates to:
  /// **'Are you sure?'**
  String get areYouSure;

  /// Delete confirmation message
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this?'**
  String get deleteConfirmation;

  /// Distance label
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get distance;

  /// Duration label
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get duration;

  /// Route label
  ///
  /// In en, this message translates to:
  /// **'Route'**
  String get route;

  /// Start button
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get start;

  /// End label
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get end;

  /// Stops label
  ///
  /// In en, this message translates to:
  /// **'Stops'**
  String get stops;

  /// No plans message
  ///
  /// In en, this message translates to:
  /// **'No plans yet'**
  String get noPlans;

  /// No collections message
  ///
  /// In en, this message translates to:
  /// **'No collections yet'**
  String get noCollections;

  /// Create first plan prompt
  ///
  /// In en, this message translates to:
  /// **'Create your first plan'**
  String get createYourFirstPlan;

  /// Create first collection prompt
  ///
  /// In en, this message translates to:
  /// **'Create your first collection'**
  String get createYourFirstCollection;

  /// Logout button
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// Logout confirmation
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to logout?'**
  String get logoutConfirmation;

  /// Open status
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get open;

  /// Closed status
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get closed;

  /// Closing soon status
  ///
  /// In en, this message translates to:
  /// **'Closing soon'**
  String get closingSoon;

  /// Opening soon status
  ///
  /// In en, this message translates to:
  /// **'Opening soon'**
  String get openingSoon;

  /// All day label
  ///
  /// In en, this message translates to:
  /// **'All day'**
  String get allDay;

  /// Not available message
  ///
  /// In en, this message translates to:
  /// **'Not available'**
  String get notAvailable;

  /// Filters button
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get filters;

  /// Sort by label
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get sortBy;

  /// Sort by distance option
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get sortByDistance;

  /// Sort by rating option
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get sortByRating;

  /// Sort by newest option
  ///
  /// In en, this message translates to:
  /// **'Newest'**
  String get sortByNewest;

  /// All filter option
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// Kilometer unit abbreviation
  ///
  /// In en, this message translates to:
  /// **'km'**
  String get unitKilometer;

  /// Meter unit abbreviation
  ///
  /// In en, this message translates to:
  /// **'m'**
  String get unitMeter;

  /// Minute unit
  ///
  /// In en, this message translates to:
  /// **'minute'**
  String get unitMinute;

  /// Minutes unit (plural)
  ///
  /// In en, this message translates to:
  /// **'minutes'**
  String get unitMinutes;

  /// Hour unit (singular)
  ///
  /// In en, this message translates to:
  /// **'hour'**
  String get unitHour;

  /// Hours unit (plural)
  ///
  /// In en, this message translates to:
  /// **'hours'**
  String get unitHours;

  /// Apply button
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get apply;

  /// Reset button
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// Select all button
  ///
  /// In en, this message translates to:
  /// **'Select All'**
  String get selectAll;

  /// Deselect all button
  ///
  /// In en, this message translates to:
  /// **'Deselect All'**
  String get deselectAll;

  /// Select location prompt in app bar
  ///
  /// In en, this message translates to:
  /// **'Select location'**
  String get selectYourLocation;

  /// Restaurants category
  ///
  /// In en, this message translates to:
  /// **'Restaurants'**
  String get categoryRestaurants;

  /// Cafes category
  ///
  /// In en, this message translates to:
  /// **'Cafes'**
  String get categoryCafes;

  /// Parks category
  ///
  /// In en, this message translates to:
  /// **'Parks'**
  String get categoryParks;

  /// Shopping category
  ///
  /// In en, this message translates to:
  /// **'Shopping'**
  String get categoryShopping;

  /// Tourist attractions category
  ///
  /// In en, this message translates to:
  /// **'Tourist Attractions'**
  String get categoryTouristAttractions;

  /// Entertainment category
  ///
  /// In en, this message translates to:
  /// **'Entertainment'**
  String get categoryEntertainment;

  /// Health and beauty category
  ///
  /// In en, this message translates to:
  /// **'Health & Beauty'**
  String get categoryHealthBeauty;

  /// Services category
  ///
  /// In en, this message translates to:
  /// **'Services'**
  String get categoryServices;

  /// Arabic cuisine filter
  ///
  /// In en, this message translates to:
  /// **'Arabic'**
  String get filterArabic;

  /// Italian cuisine filter
  ///
  /// In en, this message translates to:
  /// **'Italian'**
  String get filterItalian;

  /// Asian cuisine filter
  ///
  /// In en, this message translates to:
  /// **'Asian'**
  String get filterAsian;

  /// American cuisine filter
  ///
  /// In en, this message translates to:
  /// **'American'**
  String get filterAmerican;

  /// Desserts filter
  ///
  /// In en, this message translates to:
  /// **'Desserts'**
  String get filterDesserts;

  /// Specialty coffee filter
  ///
  /// In en, this message translates to:
  /// **'Specialty Coffee'**
  String get filterSpecialtyCoffee;

  /// Popular cafes filter
  ///
  /// In en, this message translates to:
  /// **'Popular Cafes'**
  String get filterPopularCafes;

  /// Quiet cafes filter
  ///
  /// In en, this message translates to:
  /// **'Quiet Cafes'**
  String get filterQuietCafes;

  /// Work cafes filter
  ///
  /// In en, this message translates to:
  /// **'Work Cafes'**
  String get filterWorkCafes;

  /// Public gardens filter
  ///
  /// In en, this message translates to:
  /// **'Public Gardens'**
  String get filterPublicGardens;

  /// Playgrounds filter
  ///
  /// In en, this message translates to:
  /// **'Playgrounds'**
  String get filterPlaygrounds;

  /// Picnic areas filter
  ///
  /// In en, this message translates to:
  /// **'Picnic Areas'**
  String get filterPicnicAreas;

  /// Natural gardens filter
  ///
  /// In en, this message translates to:
  /// **'Natural Gardens'**
  String get filterNaturalGardens;

  /// Malls filter
  ///
  /// In en, this message translates to:
  /// **'Malls'**
  String get filterMalls;

  /// Traditional markets filter
  ///
  /// In en, this message translates to:
  /// **'Traditional Markets'**
  String get filterTraditionalMarkets;

  /// Specialty stores filter
  ///
  /// In en, this message translates to:
  /// **'Specialty Stores'**
  String get filterSpecialtyStores;

  /// Outlets filter
  ///
  /// In en, this message translates to:
  /// **'Outlets'**
  String get filterOutlets;

  /// Historical filter
  ///
  /// In en, this message translates to:
  /// **'Historical'**
  String get filterHistorical;

  /// Cultural filter
  ///
  /// In en, this message translates to:
  /// **'Cultural'**
  String get filterCultural;

  /// Natural filter
  ///
  /// In en, this message translates to:
  /// **'Natural'**
  String get filterNatural;

  /// Recreational filter
  ///
  /// In en, this message translates to:
  /// **'Recreational'**
  String get filterRecreational;

  /// Games filter
  ///
  /// In en, this message translates to:
  /// **'Games'**
  String get filterGames;

  /// Cinema filter
  ///
  /// In en, this message translates to:
  /// **'Cinema'**
  String get filterCinema;

  /// Bowling filter
  ///
  /// In en, this message translates to:
  /// **'Bowling'**
  String get filterBowling;

  /// Karting filter
  ///
  /// In en, this message translates to:
  /// **'Karting'**
  String get filterKarting;

  /// Trampoline filter
  ///
  /// In en, this message translates to:
  /// **'Trampoline'**
  String get filterTrampoline;

  /// Salons filter
  ///
  /// In en, this message translates to:
  /// **'Salons'**
  String get filterSalons;

  /// Beauty centers filter
  ///
  /// In en, this message translates to:
  /// **'Beauty Centers'**
  String get filterBeautyCenters;

  /// Massage filter
  ///
  /// In en, this message translates to:
  /// **'Massage'**
  String get filterMassage;

  /// Gyms filter
  ///
  /// In en, this message translates to:
  /// **'Gyms'**
  String get filterGyms;

  /// Banks filter
  ///
  /// In en, this message translates to:
  /// **'Banks'**
  String get filterBanks;

  /// ATMs filter
  ///
  /// In en, this message translates to:
  /// **'ATMs'**
  String get filterATMs;

  /// Hospitals filter
  ///
  /// In en, this message translates to:
  /// **'Hospitals'**
  String get filterHospitals;

  /// Pharmacies filter
  ///
  /// In en, this message translates to:
  /// **'Pharmacies'**
  String get filterPharmacies;

  /// Post offices filter
  ///
  /// In en, this message translates to:
  /// **'Post Offices'**
  String get filterPostOffices;

  /// Restaurants category subtitle
  ///
  /// In en, this message translates to:
  /// **'Discover the best restaurants'**
  String get categoryRestaurantsSubtitle;

  /// Cafes category subtitle
  ///
  /// In en, this message translates to:
  /// **'Unique atmosphere and drinks'**
  String get categoryCafesSubtitle;

  /// Parks category subtitle
  ///
  /// In en, this message translates to:
  /// **'Enjoy nature'**
  String get categoryParksSubtitle;

  /// Shopping category subtitle
  ///
  /// In en, this message translates to:
  /// **'Shopping centers and malls'**
  String get categoryShoppingSubtitle;

  /// Tourist attractions category subtitle
  ///
  /// In en, this message translates to:
  /// **'Discover city history'**
  String get categoryTouristAttractionsSubtitle;

  /// Entertainment category subtitle
  ///
  /// In en, this message translates to:
  /// **'Fun and exciting activities'**
  String get categoryEntertainmentSubtitle;

  /// Health and beauty category subtitle
  ///
  /// In en, this message translates to:
  /// **'Health and wellness'**
  String get categoryHealthBeautySubtitle;

  /// Services category subtitle
  ///
  /// In en, this message translates to:
  /// **'Banks and financial services'**
  String get categoryServicesSubtitle;

  /// Browse categories title
  ///
  /// In en, this message translates to:
  /// **'Browse Categories'**
  String get browseCategories;

  /// Sort and filter label
  ///
  /// In en, this message translates to:
  /// **'Sort & Filter:'**
  String get sortAndFilter;

  /// Filter options title
  ///
  /// In en, this message translates to:
  /// **'Filter & Sort Options'**
  String get filterOptions;

  /// Sort by label
  ///
  /// In en, this message translates to:
  /// **'Sort by:'**
  String get sortByLabel;

  /// Filter by type label
  ///
  /// In en, this message translates to:
  /// **'Filter by type:'**
  String get filterByType;

  /// Places found count
  ///
  /// In en, this message translates to:
  /// **'{count} place(s) found'**
  String placesFound(int count);

  /// Near you label
  ///
  /// In en, this message translates to:
  /// **'Near you'**
  String get nearYou;

  /// No results for search query
  ///
  /// In en, this message translates to:
  /// **'No results for \"{query}\"'**
  String noResultsFor(String query);

  /// Filter options tooltip
  ///
  /// In en, this message translates to:
  /// **'Filter options'**
  String get filterOptionsTooltip;

  /// No places in category message
  ///
  /// In en, this message translates to:
  /// **'No places in this category'**
  String get noPlacesInCategory;

  /// Try searching with other keywords
  ///
  /// In en, this message translates to:
  /// **'Try searching with other keywords'**
  String get tryOtherKeywords;

  /// Try searching in another area
  ///
  /// In en, this message translates to:
  /// **'Try searching in another area'**
  String get tryOtherArea;

  /// Search in category hint
  ///
  /// In en, this message translates to:
  /// **'Search in {category}...'**
  String searchInCategory(String category);

  /// Search bar hint text
  ///
  /// In en, this message translates to:
  /// **'Search for destinations, restaurants, cafes...'**
  String get searchHint;

  /// Try other keywords or choose from suggestions
  ///
  /// In en, this message translates to:
  /// **'Try searching with other keywords or choose from suggestions'**
  String get tryOtherKeywordsOrSuggestions;

  /// New search button text
  ///
  /// In en, this message translates to:
  /// **'New Search'**
  String get newSearch;

  /// Search history title
  ///
  /// In en, this message translates to:
  /// **'Search History'**
  String get searchHistory;

  /// Clear all button text
  ///
  /// In en, this message translates to:
  /// **'Clear All'**
  String get clearAll;

  /// No previous searches message
  ///
  /// In en, this message translates to:
  /// **'No previous searches'**
  String get noPreviousSearches;

  /// Your current location label
  ///
  /// In en, this message translates to:
  /// **'Your Current Location'**
  String get yourCurrentLocation;

  /// Starting point label for route
  ///
  /// In en, this message translates to:
  /// **'Starting Point'**
  String get startingPoint;

  /// Cafe place type
  ///
  /// In en, this message translates to:
  /// **'Cafe'**
  String get placeTypeCafe;

  /// Restaurant place type
  ///
  /// In en, this message translates to:
  /// **'Restaurant'**
  String get placeTypeRestaurant;

  /// Bakery place type
  ///
  /// In en, this message translates to:
  /// **'Bakery'**
  String get placeTypeBakery;

  /// Bar place type
  ///
  /// In en, this message translates to:
  /// **'Bar'**
  String get placeTypeBar;

  /// Tourist attraction place type
  ///
  /// In en, this message translates to:
  /// **'Tourist Attraction'**
  String get placeTypeTouristAttraction;

  /// Landmark place type
  ///
  /// In en, this message translates to:
  /// **'Landmark'**
  String get placeTypeLandmark;

  /// Point of interest place type
  ///
  /// In en, this message translates to:
  /// **'Point of Interest'**
  String get placeTypePointOfInterest;

  /// Store place type
  ///
  /// In en, this message translates to:
  /// **'Store'**
  String get placeTypeStore;

  /// Shopping mall place type
  ///
  /// In en, this message translates to:
  /// **'Shopping Mall'**
  String get placeTypeShoppingMall;

  /// Clothing store place type
  ///
  /// In en, this message translates to:
  /// **'Clothing'**
  String get placeTypeClothing;

  /// Hotel place type
  ///
  /// In en, this message translates to:
  /// **'Hotel'**
  String get placeTypeHotel;

  /// Resort place type
  ///
  /// In en, this message translates to:
  /// **'Resort'**
  String get placeTypeResort;

  /// Museum place type
  ///
  /// In en, this message translates to:
  /// **'Museum'**
  String get placeTypeMuseum;

  /// Art gallery place type
  ///
  /// In en, this message translates to:
  /// **'Art Gallery'**
  String get placeTypeArtGallery;

  /// Park place type
  ///
  /// In en, this message translates to:
  /// **'Park'**
  String get placeTypePark;

  /// Mosque place type
  ///
  /// In en, this message translates to:
  /// **'Mosque'**
  String get placeTypeMosque;

  /// Stadium place type
  ///
  /// In en, this message translates to:
  /// **'Stadium'**
  String get placeTypeStadium;

  /// Gym place type
  ///
  /// In en, this message translates to:
  /// **'Gym'**
  String get placeTypeGym;

  /// Beauty salon place type
  ///
  /// In en, this message translates to:
  /// **'Salon'**
  String get placeTypeSalon;

  /// Barber shop place type
  ///
  /// In en, this message translates to:
  /// **'Barber'**
  String get placeTypeBarber;

  /// Supermarket place type
  ///
  /// In en, this message translates to:
  /// **'Supermarket'**
  String get placeTypeSupermarket;

  /// Library place type
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get placeTypeLibrary;

  /// Cinema place type
  ///
  /// In en, this message translates to:
  /// **'Cinema'**
  String get placeTypeCinema;

  /// School place type
  ///
  /// In en, this message translates to:
  /// **'School'**
  String get placeTypeSchool;

  /// University place type
  ///
  /// In en, this message translates to:
  /// **'University'**
  String get placeTypeUniversity;

  /// Pharmacy place type
  ///
  /// In en, this message translates to:
  /// **'Pharmacy'**
  String get placeTypePharmacy;

  /// Hospital place type
  ///
  /// In en, this message translates to:
  /// **'Hospital'**
  String get placeTypeHospital;

  /// Spa place type
  ///
  /// In en, this message translates to:
  /// **'Spa'**
  String get placeTypeSpa;

  /// Entertainment place type
  ///
  /// In en, this message translates to:
  /// **'Entertainment'**
  String get placeTypeEntertainment;

  /// Electronics store place type
  ///
  /// In en, this message translates to:
  /// **'Electronics'**
  String get placeTypeElectronics;

  /// Generic destination place type
  ///
  /// In en, this message translates to:
  /// **'Destination'**
  String get placeTypeDestination;

  /// Saving changes loading message
  ///
  /// In en, this message translates to:
  /// **'Saving...'**
  String get savingChanges;

  /// Save changes button
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get saveChanges;

  /// Username validation error
  ///
  /// In en, this message translates to:
  /// **'Only English letters and numbers are allowed'**
  String get onlyEnglishLetters;

  /// Gender privacy message
  ///
  /// In en, this message translates to:
  /// **'This will not be part of your public profile'**
  String get publicProfile;

  /// Date picker title
  ///
  /// In en, this message translates to:
  /// **'Select Date of Birth'**
  String get selectDateOfBirth;

  /// Default gender selected message
  ///
  /// In en, this message translates to:
  /// **'Gender selected'**
  String get genderSelected;

  /// Name validation error
  ///
  /// In en, this message translates to:
  /// **'Name must not exceed 30 characters'**
  String get nameMaxLength;

  /// Username validation error
  ///
  /// In en, this message translates to:
  /// **'Username must not exceed 15 characters'**
  String get usernameMaxLength;

  /// Username min length validation
  ///
  /// In en, this message translates to:
  /// **'Username must be at least 3 characters'**
  String get usernameMinLengthValidation;

  /// Stats card title
  ///
  /// In en, this message translates to:
  /// **'Your Stats'**
  String get yourStats;

  /// Morning greeting
  ///
  /// In en, this message translates to:
  /// **'Good Morning'**
  String get goodMorning;

  /// Afternoon greeting
  ///
  /// In en, this message translates to:
  /// **'Good Afternoon'**
  String get goodAfternoon;

  /// Evening greeting
  ///
  /// In en, this message translates to:
  /// **'Good Evening'**
  String get goodEvening;

  /// Explore prompt message
  ///
  /// In en, this message translates to:
  /// **'Where do you want to visit today?'**
  String get whereDoYouWantToExplore;

  /// Sayyr's curated selections section title
  ///
  /// In en, this message translates to:
  /// **'Sayyr\'s Selections'**
  String get sayyrSelections;

  /// Games and activities section title
  ///
  /// In en, this message translates to:
  /// **'Explore Games and Activities'**
  String get gamesAndActivities;

  /// Empty state for games and activities
  ///
  /// In en, this message translates to:
  /// **'No nearby games and activities'**
  String get noGamesAndActivities;

  /// Hotel booking tile title
  ///
  /// In en, this message translates to:
  /// **'Hotel Booking'**
  String get hotelBooking;

  /// Ticket booking tile title
  ///
  /// In en, this message translates to:
  /// **'Ticket Booking'**
  String get ticketBooking;

  /// AlQiddiya news label
  ///
  /// In en, this message translates to:
  /// **'AlQiddiya News'**
  String get alqiddiyaNews;

  /// Empty state for news section
  ///
  /// In en, this message translates to:
  /// **'No news available'**
  String get noNews;

  /// Nearby restaurants section title
  ///
  /// In en, this message translates to:
  /// **'Nearby Restaurants'**
  String get nearbyRestaurants;

  /// Nearby coffee shops section title
  ///
  /// In en, this message translates to:
  /// **'Nearby Coffee Shops'**
  String get nearbyCoffeeShops;

  /// Empty state for selections
  ///
  /// In en, this message translates to:
  /// **'No selections available'**
  String get noSelectionsAvailable;

  /// Empty state for restaurants
  ///
  /// In en, this message translates to:
  /// **'No nearby restaurants'**
  String get noNearbyRestaurants;

  /// Empty state for coffee shops
  ///
  /// In en, this message translates to:
  /// **'No nearby coffee shops'**
  String get noNearbyCoffeeShops;

  /// Retry button
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// Call button
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get call;

  /// Enter your location title
  ///
  /// In en, this message translates to:
  /// **'Enter Your Location'**
  String get enterYourLocation;

  /// Loading address message
  ///
  /// In en, this message translates to:
  /// **'Looking for you...'**
  String get lookingForYou;

  /// Confirm location button
  ///
  /// In en, this message translates to:
  /// **'Confirm Location'**
  String get confirmLocation;

  /// Saving message
  ///
  /// In en, this message translates to:
  /// **'Saving...'**
  String get saving;

  /// Select location in Saudi Arabia message
  ///
  /// In en, this message translates to:
  /// **'Please select a location within Saudi Arabia'**
  String get selectLocationInSaudi;

  /// Please select location message
  ///
  /// In en, this message translates to:
  /// **'❗ Please select a location'**
  String get pleaseSelectLocation;

  /// Enter address manually hint
  ///
  /// In en, this message translates to:
  /// **'Enter address manually'**
  String get enterAddressManually;

  /// Location not found message
  ///
  /// In en, this message translates to:
  /// **'⚠️ Unable to find this address, please try again'**
  String get locationNotFound;

  /// Location permission denied message
  ///
  /// In en, this message translates to:
  /// **'Location permission denied. Please enable it from device settings for a better experience.'**
  String get locationPermissionDenied;

  /// Unknown location default text
  ///
  /// In en, this message translates to:
  /// **'Unknown location'**
  String get unknownLocation;

  /// Directions button
  ///
  /// In en, this message translates to:
  /// **'Directions'**
  String get directions;

  /// Destination location not available
  ///
  /// In en, this message translates to:
  /// **'Destination location not available'**
  String get destinationNotAvailable;

  /// Failed to call destination
  ///
  /// In en, this message translates to:
  /// **'Failed to call destination'**
  String get failedToCall;

  /// Phone number not available
  ///
  /// In en, this message translates to:
  /// **'Phone number not available'**
  String get phoneNotAvailable;

  /// Failed to open website
  ///
  /// In en, this message translates to:
  /// **'Failed to open website'**
  String get failedToOpenWebsite;

  /// Website not available
  ///
  /// In en, this message translates to:
  /// **'Website not available'**
  String get websiteNotAvailable;

  /// Open now status
  ///
  /// In en, this message translates to:
  /// **'Open now'**
  String get openNow;

  /// Closed now status
  ///
  /// In en, this message translates to:
  /// **'Closed now'**
  String get closedNow;

  /// Unavailable label
  ///
  /// In en, this message translates to:
  /// **'Not available'**
  String get unavailable;

  /// Item not available
  ///
  /// In en, this message translates to:
  /// **'{item} not available'**
  String notAvailableWith(String item);

  /// Ratings count
  ///
  /// In en, this message translates to:
  /// **'{count} ratings'**
  String ratingsCount(int count);

  /// Single review label
  ///
  /// In en, this message translates to:
  /// **'review'**
  String get reviewsSingular;

  /// No reviews available
  ///
  /// In en, this message translates to:
  /// **'No reviews available'**
  String get noReviewsAvailable;

  /// Anonymous user
  ///
  /// In en, this message translates to:
  /// **'Anonymous user'**
  String get anonymousUser;

  /// Arrival time label
  ///
  /// In en, this message translates to:
  /// **'Arrival time'**
  String get arrivalTime;

  /// With traffic label
  ///
  /// In en, this message translates to:
  /// **'with traffic'**
  String get withTraffic;

  /// Arrival time with traffic
  ///
  /// In en, this message translates to:
  /// **'Arrival time: {time} (with traffic)'**
  String arrivalTimeWithTraffic(String time);

  /// Normal arrival time
  ///
  /// In en, this message translates to:
  /// **'Arrival time: {time}'**
  String arrivalTimeNormal(String time);

  /// Change transport mode tooltip
  ///
  /// In en, this message translates to:
  /// **'Change transport mode'**
  String get changeTransportMode;

  /// Cannot calculate travel time
  ///
  /// In en, this message translates to:
  /// **'Cannot calculate travel time, location information not available'**
  String get cannotCalculateTravelTime;

  /// Select transport mode
  ///
  /// In en, this message translates to:
  /// **'Select transport mode'**
  String get selectTransportMode;

  /// From label
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get from;

  /// From location
  ///
  /// In en, this message translates to:
  /// **'From: {location}'**
  String fromLocation(String location);

  /// Car transport mode
  ///
  /// In en, this message translates to:
  /// **'Car'**
  String get car;

  /// Walking transport mode
  ///
  /// In en, this message translates to:
  /// **'Walking'**
  String get walking;

  /// Transit transport mode
  ///
  /// In en, this message translates to:
  /// **'Transit'**
  String get transit;

  /// Bicycle transport mode
  ///
  /// In en, this message translates to:
  /// **'Bicycle'**
  String get bicycle;

  /// Location not available
  ///
  /// In en, this message translates to:
  /// **'Location not available'**
  String get locationNotAvailable;

  /// Travel info not available
  ///
  /// In en, this message translates to:
  /// **'Travel info not available'**
  String get travelInfoNotAvailable;

  /// Distance label
  ///
  /// In en, this message translates to:
  /// **'Distance: {distance}'**
  String distanceLabel(String distance);

  /// Unknown destination label
  ///
  /// In en, this message translates to:
  /// **'Unknown destination'**
  String get unknownDestination;

  /// Failed to share destination error
  ///
  /// In en, this message translates to:
  /// **'Failed to share destination'**
  String get failedToShareDestination;

  /// Added to collections tooltip
  ///
  /// In en, this message translates to:
  /// **'Added to collections'**
  String get addedToCollections;

  /// Save to collections tooltip
  ///
  /// In en, this message translates to:
  /// **'Save to collections'**
  String get saveToCollections;

  /// Additional information section title
  ///
  /// In en, this message translates to:
  /// **'Additional Information'**
  String get additionalInformation;

  /// Location on map section title
  ///
  /// In en, this message translates to:
  /// **'Location on Map'**
  String get locationOnMap;

  /// Ratings section title
  ///
  /// In en, this message translates to:
  /// **'Ratings'**
  String get ratingsSection;

  /// Arrival time section title
  ///
  /// In en, this message translates to:
  /// **'Arrival Time'**
  String get arrivalTimeSection;

  /// Dine-in attribute
  ///
  /// In en, this message translates to:
  /// **'Dine-in'**
  String get dineIn;

  /// Takeout attribute
  ///
  /// In en, this message translates to:
  /// **'Takeout'**
  String get takeout;

  /// Delivery attribute
  ///
  /// In en, this message translates to:
  /// **'Delivery'**
  String get delivery;

  /// Curbside pickup attribute
  ///
  /// In en, this message translates to:
  /// **'Curbside pickup'**
  String get curbsidePickup;

  /// Reservable attribute
  ///
  /// In en, this message translates to:
  /// **'Reservable'**
  String get reservable;

  /// Serves breakfast attribute
  ///
  /// In en, this message translates to:
  /// **'Serves breakfast'**
  String get servesBreakfast;

  /// Serves lunch attribute
  ///
  /// In en, this message translates to:
  /// **'Serves lunch'**
  String get servesLunch;

  /// Serves dinner attribute
  ///
  /// In en, this message translates to:
  /// **'Serves dinner'**
  String get servesDinner;

  /// Serves beer attribute
  ///
  /// In en, this message translates to:
  /// **'Serves beer'**
  String get servesBeer;

  /// Serves wine attribute
  ///
  /// In en, this message translates to:
  /// **'Serves wine'**
  String get servesWine;

  /// Serves brunch attribute
  ///
  /// In en, this message translates to:
  /// **'Serves brunch'**
  String get servesBrunch;

  /// Serves vegetarian food attribute
  ///
  /// In en, this message translates to:
  /// **'Serves vegetarian food'**
  String get servesVegetarianFood;

  /// Outdoor seating attribute
  ///
  /// In en, this message translates to:
  /// **'Outdoor seating'**
  String get outdoorSeating;

  /// Live music attribute
  ///
  /// In en, this message translates to:
  /// **'Live music'**
  String get liveMusic;

  /// Menu for children attribute
  ///
  /// In en, this message translates to:
  /// **'Menu for children'**
  String get menuForChildren;

  /// Serves cocktails attribute
  ///
  /// In en, this message translates to:
  /// **'Serves cocktails'**
  String get servesCocktails;

  /// Serves dessert attribute
  ///
  /// In en, this message translates to:
  /// **'Serves dessert'**
  String get servesDessert;

  /// Serves coffee attribute
  ///
  /// In en, this message translates to:
  /// **'Serves coffee'**
  String get servesCoffee;

  /// Good for children attribute
  ///
  /// In en, this message translates to:
  /// **'Good for children'**
  String get goodForChildren;

  /// Allows dogs attribute
  ///
  /// In en, this message translates to:
  /// **'Allows dogs'**
  String get allowsDogs;

  /// Restroom attribute
  ///
  /// In en, this message translates to:
  /// **'Restroom'**
  String get restroom;

  /// Good for groups attribute
  ///
  /// In en, this message translates to:
  /// **'Good for groups'**
  String get goodForGroups;

  /// Good for watching sports attribute
  ///
  /// In en, this message translates to:
  /// **'Good for watching sports'**
  String get goodForWatchingSports;

  /// Payment options attribute
  ///
  /// In en, this message translates to:
  /// **'Payment options'**
  String get paymentOptions;

  /// Parking options attribute
  ///
  /// In en, this message translates to:
  /// **'Parking options'**
  String get parkingOptions;

  /// Accessibility options attribute
  ///
  /// In en, this message translates to:
  /// **'Accessibility options'**
  String get accessibilityOptions;

  /// Destination order saved successfully
  ///
  /// In en, this message translates to:
  /// **'Destination order saved successfully'**
  String get destinationOrderSaved;

  /// Changes cancelled message
  ///
  /// In en, this message translates to:
  /// **'Changes cancelled'**
  String get changesCancelled;

  /// Not enough destinations for directions
  ///
  /// In en, this message translates to:
  /// **'Not enough destinations for directions'**
  String get notEnoughDestinationsForDirections;

  /// Reorder destinations mode name
  ///
  /// In en, this message translates to:
  /// **'Reorder Destinations'**
  String get reorderDestinations;

  /// More options tooltip
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get more;

  /// Drag to reorder instruction
  ///
  /// In en, this message translates to:
  /// **'Drag destinations to reorder them'**
  String get dragToReorder;

  /// By user label
  ///
  /// In en, this message translates to:
  /// **'By User'**
  String get byUser;

  /// Destination singular
  ///
  /// In en, this message translates to:
  /// **'Destination'**
  String get destination;

  /// Destinations plural
  ///
  /// In en, this message translates to:
  /// **'Destinations'**
  String get destinations;

  /// Calculating time message
  ///
  /// In en, this message translates to:
  /// **'Calculating time...'**
  String get calculatingTime;

  /// Calculating distance message
  ///
  /// In en, this message translates to:
  /// **'Calculating distance...'**
  String get calculatingDistance;

  /// Destination changed successfully
  ///
  /// In en, this message translates to:
  /// **'Destination changed successfully'**
  String get destinationChangedSuccessfully;

  /// Failed to change destination
  ///
  /// In en, this message translates to:
  /// **'Failed to change destination'**
  String get failedToChangeDestination;

  /// Delete destination dialog title
  ///
  /// In en, this message translates to:
  /// **'Delete Destination'**
  String get deleteDestination;

  /// No description provided for @deleteDestinationConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete {name}?\nThis action cannot be undone.'**
  String deleteDestinationConfirmation(String name);

  /// This destination fallback
  ///
  /// In en, this message translates to:
  /// **'this destination'**
  String get thisDestination;

  /// No description provided for @destinationDeleted.
  ///
  /// In en, this message translates to:
  /// **'{name} deleted successfully'**
  String destinationDeleted(String name);

  /// The destination fallback
  ///
  /// In en, this message translates to:
  /// **'the destination'**
  String get theDestination;

  /// Failed to delete destination
  ///
  /// In en, this message translates to:
  /// **'Failed to delete destination'**
  String get failedToDeleteDestination;

  /// Failed to add destination
  ///
  /// In en, this message translates to:
  /// **'Failed to add destination'**
  String get failedToAddDestination;

  /// No description provided for @destinationAdded.
  ///
  /// In en, this message translates to:
  /// **'{name} added successfully'**
  String destinationAdded(String name);

  /// Plan updated successfully
  ///
  /// In en, this message translates to:
  /// **'Plan updated successfully'**
  String get planUpdatedSuccessfully;

  /// Plan deleted successfully
  ///
  /// In en, this message translates to:
  /// **'Plan deleted successfully'**
  String get planDeletedSuccessfully;

  /// No description provided for @maxDestinationsReached.
  ///
  /// In en, this message translates to:
  /// **'You have reached the maximum number of destinations ({max})'**
  String maxDestinationsReached(int max);

  /// Edit plan dialog title
  ///
  /// In en, this message translates to:
  /// **'Edit Plan'**
  String get editPlan;

  /// Delete plan dialog title
  ///
  /// In en, this message translates to:
  /// **'Delete Plan'**
  String get deletePlan;

  /// Delete plan confirmation message
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this plan?'**
  String get deletePlanConfirmation;

  /// Plan created successfully
  ///
  /// In en, this message translates to:
  /// **'Plan created successfully'**
  String get planCreatedSuccessfully;

  /// Error creating plan
  ///
  /// In en, this message translates to:
  /// **'An error occurred while creating the plan'**
  String get errorCreatingPlan;

  /// View details button
  ///
  /// In en, this message translates to:
  /// **'View Details'**
  String get viewDetails;

  /// Search in plans hint
  ///
  /// In en, this message translates to:
  /// **'Search in plans'**
  String get searchInPlans;

  /// No search results found
  ///
  /// In en, this message translates to:
  /// **'No search results found'**
  String get noSearchResultsFound;

  /// Try different keywords suggestion
  ///
  /// In en, this message translates to:
  /// **'Try different keywords'**
  String get tryDifferentKeywords;

  /// Add new plan prompt
  ///
  /// In en, this message translates to:
  /// **'Add a new plan by clicking the add button'**
  String get addNewPlanPrompt;

  /// Search for destinations hint
  ///
  /// In en, this message translates to:
  /// **'Search for destinations, restaurants, cafes...'**
  String get searchForDestinations;

  /// Nearby cafes
  ///
  /// In en, this message translates to:
  /// **'Nearby Cafes'**
  String get nearbyCafes;

  /// Parks
  ///
  /// In en, this message translates to:
  /// **'Parks'**
  String get parks;

  /// Shopping mall
  ///
  /// In en, this message translates to:
  /// **'Shopping Mall'**
  String get shoppingMall;

  /// Tourist attractions
  ///
  /// In en, this message translates to:
  /// **'Tourist Attractions'**
  String get touristAttractions;

  /// Smart search title
  ///
  /// In en, this message translates to:
  /// **'Smart Search'**
  String get smartSearch;

  /// Smart search description
  ///
  /// In en, this message translates to:
  /// **'Describe what you\'re looking for and Sayyr will find it for you'**
  String get smartSearchDescription;

  /// Loading plan details message
  ///
  /// In en, this message translates to:
  /// **'Loading plan details...'**
  String get loadingPlanDetails;

  /// No description provided for @cannotAddMoreDestinations.
  ///
  /// In en, this message translates to:
  /// **'Cannot add more than {max} destinations'**
  String cannotAddMoreDestinations(int max);

  /// Error label
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get error;

  /// Map service taking too long error
  ///
  /// In en, this message translates to:
  /// **'Map service is taking too long. Please try again.'**
  String get mapServiceTakingTooLong;

  /// Connection timeout error
  ///
  /// In en, this message translates to:
  /// **'Connection timeout. Please check your internet connection and try again.'**
  String get connectionTimeout;

  /// Error loading map
  ///
  /// In en, this message translates to:
  /// **'An error occurred while loading the map. Please try again.'**
  String get errorLoadingMap;

  /// No destinations specified
  ///
  /// In en, this message translates to:
  /// **'No destinations specified'**
  String get noDestinationsSpecified;

  /// Calculating route message
  ///
  /// In en, this message translates to:
  /// **'Calculating route...'**
  String get calculatingRoute;

  /// Cannot find route error
  ///
  /// In en, this message translates to:
  /// **'Cannot find a route between the specified destinations. Please try again.'**
  String get cannotFindRoute;

  /// Need two destinations message
  ///
  /// In en, this message translates to:
  /// **'Please specify at least two destinations to view the route'**
  String get needTwoDestinations;

  /// No description provided for @destinationNumber.
  ///
  /// In en, this message translates to:
  /// **'Destination {number}'**
  String destinationNumber(int number);

  /// Plan on map title
  ///
  /// In en, this message translates to:
  /// **'Plan on Map'**
  String get planOnMap;

  /// Loading map message
  ///
  /// In en, this message translates to:
  /// **'Loading map...'**
  String get loadingMap;

  /// No description provided for @maxDestinationsReachedInfo.
  ///
  /// In en, this message translates to:
  /// **'Maximum reached ({max} destinations)'**
  String maxDestinationsReachedInfo(int max);

  /// Change destination menu item
  ///
  /// In en, this message translates to:
  /// **'Change Destination'**
  String get changeDestination;

  /// Delete destination menu item
  ///
  /// In en, this message translates to:
  /// **'Delete Destination'**
  String get deleteDestinationMenu;

  /// Unknown fallback text
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get unknown;

  /// Address not available
  ///
  /// In en, this message translates to:
  /// **'Address not available'**
  String get addressNotAvailable;

  /// Search in collections hint
  ///
  /// In en, this message translates to:
  /// **'Search in collections'**
  String get searchInCollections;

  /// No search results message
  ///
  /// In en, this message translates to:
  /// **'No search results found'**
  String get noSearchResults;

  /// Try different search terms suggestion
  ///
  /// In en, this message translates to:
  /// **'Try different search terms'**
  String get tryDifferentSearchTerms;

  /// No destinations yet message
  ///
  /// In en, this message translates to:
  /// **'No destinations yet'**
  String get noDestinationsYet;

  /// Single destination text
  ///
  /// In en, this message translates to:
  /// **'One destination'**
  String get singleDestination;

  /// No description provided for @destinationsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} destinations'**
  String destinationsCount(int count);

  /// Error removing destination
  ///
  /// In en, this message translates to:
  /// **'An error occurred while removing the destination'**
  String get errorRemovingDestination;

  /// Cannot delete default collection
  ///
  /// In en, this message translates to:
  /// **'Cannot delete the default collection'**
  String get cannotDeleteDefaultCollection;

  /// No description provided for @collectionDeletedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" deleted successfully'**
  String collectionDeletedSuccessfully(String name);

  /// Error deleting collection
  ///
  /// In en, this message translates to:
  /// **'An error occurred while deleting the collection'**
  String get errorDeletingCollection;

  /// Collection will be deleted permanently message
  ///
  /// In en, this message translates to:
  /// **'The collection will be permanently deleted from your collections list.'**
  String get collectionWillBeDeletedPermanently;

  /// Destinations order saved successfully
  ///
  /// In en, this message translates to:
  /// **'Destinations order saved successfully'**
  String get destinationsOrderSavedSuccessfully;

  /// Error saving destinations order
  ///
  /// In en, this message translates to:
  /// **'An error occurred while saving destinations order'**
  String get errorSavingDestinationsOrder;

  /// Cannot reorder empty list
  ///
  /// In en, this message translates to:
  /// **'Cannot reorder an empty list'**
  String get cannotReorderEmptyList;

  /// Drag items to reorder instruction
  ///
  /// In en, this message translates to:
  /// **'Drag items to reorder them, then press save'**
  String get dragItemsToReorder;

  /// Cannot edit default collection
  ///
  /// In en, this message translates to:
  /// **'Cannot edit the default collection'**
  String get cannotEditDefaultCollection;

  /// New collection title
  ///
  /// In en, this message translates to:
  /// **'New Collection'**
  String get newCollection;

  /// Enter collection name hint
  ///
  /// In en, this message translates to:
  /// **'Enter a name for the collection'**
  String get enterCollectionNameHint;

  /// Choose icon label
  ///
  /// In en, this message translates to:
  /// **'Choose Icon'**
  String get chooseIcon;

  /// Choose color label
  ///
  /// In en, this message translates to:
  /// **'Choose Color'**
  String get chooseColor;

  /// Please enter collection name validation
  ///
  /// In en, this message translates to:
  /// **'Please enter a collection name'**
  String get pleaseEnterCollectionName;

  /// Collection created successfully
  ///
  /// In en, this message translates to:
  /// **'Collection created successfully'**
  String get collectionCreatedSuccessfully;

  /// Error creating collection
  ///
  /// In en, this message translates to:
  /// **'An error occurred while creating the collection'**
  String get errorCreatingCollection;

  /// Message when destination is removed from collection
  ///
  /// In en, this message translates to:
  /// **'Removed \"{destinationName}\" from {collectionName}'**
  String removedFromCollection(String destinationName, String collectionName);

  /// Error message when removing destination fails
  ///
  /// In en, this message translates to:
  /// **'An error occurred while removing the destination'**
  String get errorRemovingDestinationMessage;

  /// Message when trying to delete default collection
  ///
  /// In en, this message translates to:
  /// **'Cannot delete the default collection'**
  String get cannotDeleteDefaultCollectionMessage;

  /// Success message when collection is deleted
  ///
  /// In en, this message translates to:
  /// **'Successfully deleted \"{collectionName}\"'**
  String collectionDeletedMessage(String collectionName);

  /// Confirm delete dialog title
  ///
  /// In en, this message translates to:
  /// **'Confirm Deletion'**
  String get confirmDelete;

  /// Confirm delete collection message
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete the collection \"{collectionName}\"?'**
  String confirmDeleteCollection(String collectionName);

  /// Success message when destinations order is saved
  ///
  /// In en, this message translates to:
  /// **'Destinations order saved successfully'**
  String get destinationsOrderSavedMessage;

  /// Error message when saving destinations order fails
  ///
  /// In en, this message translates to:
  /// **'An error occurred while saving destinations order'**
  String get errorSavingDestinationsOrderMessage;

  /// Message when trying to reorder empty list
  ///
  /// In en, this message translates to:
  /// **'Cannot reorder an empty list'**
  String get cannotReorderEmptyListMessage;

  /// Instructions for reordering items
  ///
  /// In en, this message translates to:
  /// **'Drag items to reorder them, then press save'**
  String get dragItemsToReorderMessage;

  /// Error message when saving destination fails
  ///
  /// In en, this message translates to:
  /// **'An error occurred while saving the destination'**
  String get errorSavingDestination;

  /// Success message when destination is added to a collection
  ///
  /// In en, this message translates to:
  /// **'Added \"{destinationName}\" to {collectionName}'**
  String addedToCollectionSuccess(
      String destinationName, String collectionName);

  /// Success message when destination is removed from a collection
  ///
  /// In en, this message translates to:
  /// **'Removed \"{destinationName}\" from {collectionName}'**
  String removedFromCollectionSuccess(
      String destinationName, String collectionName);

  /// Success message when destination is saved to multiple collections
  ///
  /// In en, this message translates to:
  /// **'Saved to collections'**
  String get savedToCollections;

  /// Edit collection menu item
  ///
  /// In en, this message translates to:
  /// **'Edit Collection'**
  String get editCollection;

  /// Message when trying to edit default collection
  ///
  /// In en, this message translates to:
  /// **'Cannot edit the default collection'**
  String get cannotEditDefaultCollectionMessage;

  /// Reorder menu item
  ///
  /// In en, this message translates to:
  /// **'Reorder'**
  String get reorder;

  /// Delete collection menu item
  ///
  /// In en, this message translates to:
  /// **'Delete Collection'**
  String get deleteCollection;

  /// Menu item for default collection that cannot be deleted
  ///
  /// In en, this message translates to:
  /// **'Cannot delete the default collection'**
  String get cannotDeleteDefaultCollectionMenuItem;

  /// Validation message when collection name is empty
  ///
  /// In en, this message translates to:
  /// **'Please enter a collection name'**
  String get pleaseEnterCollectionNameMessage;

  /// Success message when collection is updated
  ///
  /// In en, this message translates to:
  /// **'Collection updated successfully'**
  String get collectionUpdatedSuccessfully;

  /// Error message when updating collection fails
  ///
  /// In en, this message translates to:
  /// **'An error occurred while updating the collection'**
  String get errorUpdatingCollection;

  /// Explore destinations button
  ///
  /// In en, this message translates to:
  /// **'Explore Destinations'**
  String get exploreDestinations;

  /// Destination count with proper pluralization
  ///
  /// In en, this message translates to:
  /// **'{count} {count, plural, =1{destination} other{destinations}}'**
  String destinationCount(int count);

  /// Message when collection has no destinations
  ///
  /// In en, this message translates to:
  /// **'No destinations in {collectionName} yet'**
  String noDestinationsInCollection(String collectionName);

  /// Instructions to add destinations to collection
  ///
  /// In en, this message translates to:
  /// **'Add destinations to {collectionName} to see them here'**
  String addDestinationsToCollection(String collectionName);

  /// Error message when deleting collection fails in details screen
  ///
  /// In en, this message translates to:
  /// **'An error occurred while deleting the collection'**
  String get errorDeletingCollectionDetails;

  /// Password reset link sent message
  ///
  /// In en, this message translates to:
  /// **'Password reset link sent to {email}'**
  String passwordResetLinkSent(String email);

  /// Account not found for email error
  ///
  /// In en, this message translates to:
  /// **'Sorry, we couldn\'t find an account associated with this email.'**
  String get accountNotFoundEmail;

  /// Generic error prefix
  ///
  /// In en, this message translates to:
  /// **'Error: {message}'**
  String errorWithMessage(String message);

  /// Forgot password screen title
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get forgotPasswordTitle;

  /// Forgot password instructions
  ///
  /// In en, this message translates to:
  /// **'Enter your email to receive a password reset link'**
  String get forgotPasswordInstructions;

  /// Send reset link button
  ///
  /// In en, this message translates to:
  /// **'Send Reset Link'**
  String get sendResetLink;

  /// Google account already registered error
  ///
  /// In en, this message translates to:
  /// **'This Google account email is already registered, please login'**
  String get googleAccountAlreadyRegistered;

  /// Fill all fields validation error
  ///
  /// In en, this message translates to:
  /// **'Please fill in all fields'**
  String get fillAllFields;

  /// Username minimum 3 characters error
  ///
  /// In en, this message translates to:
  /// **'Username must be at least 3 characters'**
  String get usernameMinLength3;

  /// Username maximum 15 characters error
  ///
  /// In en, this message translates to:
  /// **'Username must not exceed 15 characters'**
  String get usernameMaxLength15;

  /// Email too long error
  ///
  /// In en, this message translates to:
  /// **'Email is too long (maximum 254 characters)'**
  String get emailTooLong;

  /// Enter valid email error
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email'**
  String get enterValidEmail;

  /// Email local part too long error
  ///
  /// In en, this message translates to:
  /// **'Email local part is too long (maximum 64 characters)'**
  String get emailLocalPartTooLong;

  /// Email domain too long error
  ///
  /// In en, this message translates to:
  /// **'Email domain is too long (maximum 255 characters)'**
  String get emailDomainTooLong;

  /// Password minimum 8 characters error
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters'**
  String get passwordMinLength8;

  /// Password invalid characters error
  ///
  /// In en, this message translates to:
  /// **'Password must contain only English letters, numbers, and symbols'**
  String get passwordInvalidCharacters;

  /// Passwords do not match error
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get passwordsDoNotMatch;

  /// Email already in use error
  ///
  /// In en, this message translates to:
  /// **'Email is already in use'**
  String get emailAlreadyInUse;

  /// Please enter email error
  ///
  /// In en, this message translates to:
  /// **'Please enter email'**
  String get pleaseEnterEmail;

  /// Email format invalid error
  ///
  /// In en, this message translates to:
  /// **'Email format is invalid'**
  String get emailFormatInvalid;

  /// Password strength indicator
  ///
  /// In en, this message translates to:
  /// **'Password strength: {strength}'**
  String passwordStrength(String strength);

  /// Weak password strength
  ///
  /// In en, this message translates to:
  /// **'Weak'**
  String get passwordStrengthWeak;

  /// Medium password strength
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get passwordStrengthMedium;

  /// Strong password strength
  ///
  /// In en, this message translates to:
  /// **'Strong'**
  String get passwordStrengthStrong;

  /// Password requirements hint
  ///
  /// In en, this message translates to:
  /// **'Must contain at least 8 characters with English letters'**
  String get passwordRequirements;

  /// Username allowed characters hint
  ///
  /// In en, this message translates to:
  /// **'Only English letters, numbers, and symbols - _ are allowed'**
  String get usernameAllowedCharacters;

  /// Create account button text in interests selection
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get createAccountButton;

  /// Switching to English loading message
  ///
  /// In en, this message translates to:
  /// **'Switching to English...'**
  String get switchingToEnglish;

  /// Switching to Arabic loading message
  ///
  /// In en, this message translates to:
  /// **'Switching to Arabic...'**
  String get switchingToArabic;

  /// Language change error message
  ///
  /// In en, this message translates to:
  /// **'Error changing language'**
  String get languageChangeError;

  /// Invalid login credentials error
  ///
  /// In en, this message translates to:
  /// **'Invalid login credentials, please check and try again'**
  String get invalidCredentials;

  /// Email already registered error
  ///
  /// In en, this message translates to:
  /// **'Email is already registered, please login or use another email'**
  String get emailAlreadyRegistered;

  /// Invalid email address error
  ///
  /// In en, this message translates to:
  /// **'Invalid email address, please enter a valid email'**
  String get invalidEmailAddress;

  /// Weak password error
  ///
  /// In en, this message translates to:
  /// **'Password is too weak, it must be at least 6 characters'**
  String get weakPassword;

  /// Account disabled error
  ///
  /// In en, this message translates to:
  /// **'Account has been disabled, please contact support'**
  String get accountDisabled;

  /// Too many attempts error
  ///
  /// In en, this message translates to:
  /// **'Too many attempts, please try again later'**
  String get tooManyAttempts;

  /// Unexpected error message
  ///
  /// In en, this message translates to:
  /// **'An unexpected error occurred, please try again'**
  String get unexpectedError;

  /// Please enter all required data error
  ///
  /// In en, this message translates to:
  /// **'Please enter all required data'**
  String get pleaseEnterAllData;

  /// Invalid login credentials short error
  ///
  /// In en, this message translates to:
  /// **'Invalid login credentials'**
  String get invalidLoginCredentials;

  /// Invalid credentials data error
  ///
  /// In en, this message translates to:
  /// **'Invalid credentials data'**
  String get invalidCredentialsData;

  /// Verification error message
  ///
  /// In en, this message translates to:
  /// **'An error occurred during data verification'**
  String get verificationError;

  /// Invalid email short error
  ///
  /// In en, this message translates to:
  /// **'Invalid email'**
  String get invalidEmail;

  /// Operation not allowed error
  ///
  /// In en, this message translates to:
  /// **'Operation not allowed'**
  String get operationNotAllowed;

  /// Unknown error message
  ///
  /// In en, this message translates to:
  /// **'Unknown error occurred'**
  String get unknownError;

  /// Account creation failed error
  ///
  /// In en, this message translates to:
  /// **'Account creation failed, please try again'**
  String get accountCreationFailed;

  /// Google sign in error
  ///
  /// In en, this message translates to:
  /// **'An unexpected error occurred while signing in with Google'**
  String get googleSignInError;

  /// Google account not registered error
  ///
  /// In en, this message translates to:
  /// **'Google account is not registered in the app, please create a new account first'**
  String get googleAccountNotRegistered;

  /// Password minimum 6 characters error
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters'**
  String get passwordMinLength6;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
