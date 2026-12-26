import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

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
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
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
    Locale('en'),
    Locale('fr'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'TarikNa'**
  String get appName;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageFrenchMorocco.
  ///
  /// In en, this message translates to:
  /// **'Français (Maroc)'**
  String get languageFrenchMorocco;

  /// No description provided for @languageArabic.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get languageArabic;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @chooseLanguage.
  ///
  /// In en, this message translates to:
  /// **'Choose Language'**
  String get chooseLanguage;

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome Back'**
  String get welcomeBack;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get confirmPassword;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fullName;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'SIGN IN'**
  String get signIn;

  /// No description provided for @signInTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get signInTitle;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get signUp;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'CREATE ACCOUNT'**
  String get createAccount;

  /// No description provided for @joinUsForBetterRide.
  ///
  /// In en, this message translates to:
  /// **'Join us for a better ride'**
  String get joinUsForBetterRide;

  /// No description provided for @dontHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account? '**
  String get dontHaveAccount;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? '**
  String get alreadyHaveAccount;

  /// No description provided for @enterYourEmail.
  ///
  /// In en, this message translates to:
  /// **'Please enter your email'**
  String get enterYourEmail;

  /// No description provided for @enterValidEmail.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email'**
  String get enterValidEmail;

  /// No description provided for @enterYourPassword.
  ///
  /// In en, this message translates to:
  /// **'Please enter your password'**
  String get enterYourPassword;

  /// No description provided for @enterPassword.
  ///
  /// In en, this message translates to:
  /// **'Please enter a password'**
  String get enterPassword;

  /// No description provided for @confirmYourPassword.
  ///
  /// In en, this message translates to:
  /// **'Please confirm your password'**
  String get confirmYourPassword;

  /// No description provided for @enterYourName.
  ///
  /// In en, this message translates to:
  /// **'Please enter your name'**
  String get enterYourName;

  /// No description provided for @passwordMinLength.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters'**
  String get passwordMinLength;

  /// No description provided for @passwordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get passwordsDoNotMatch;

  /// No description provided for @errUserNotFound.
  ///
  /// In en, this message translates to:
  /// **'No account found with this email'**
  String get errUserNotFound;

  /// No description provided for @errWrongPassword.
  ///
  /// In en, this message translates to:
  /// **'Incorrect password'**
  String get errWrongPassword;

  /// No description provided for @errInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Invalid email address'**
  String get errInvalidEmail;

  /// No description provided for @errUserDisabled.
  ///
  /// In en, this message translates to:
  /// **'This account has been disabled'**
  String get errUserDisabled;

  /// No description provided for @errLoginFailed.
  ///
  /// In en, this message translates to:
  /// **'Login failed. Please try again'**
  String get errLoginFailed;

  /// No description provided for @errEmailInUse.
  ///
  /// In en, this message translates to:
  /// **'An account already exists with this email'**
  String get errEmailInUse;

  /// No description provided for @errWeakPassword.
  ///
  /// In en, this message translates to:
  /// **'Password is too weak'**
  String get errWeakPassword;

  /// No description provided for @errRegistrationFailed.
  ///
  /// In en, this message translates to:
  /// **'Registration failed. Please try again'**
  String get errRegistrationFailed;

  /// No description provided for @errGeneric.
  ///
  /// In en, this message translates to:
  /// **'An error occurred. Please try again'**
  String get errGeneric;

  /// No description provided for @resetPassword.
  ///
  /// In en, this message translates to:
  /// **'Reset Password'**
  String get resetPassword;

  /// No description provided for @forgotYourPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot Your Password?'**
  String get forgotYourPassword;

  /// No description provided for @forgotPasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your email address and we\'ll send you a link to reset your password.'**
  String get forgotPasswordSubtitle;

  /// No description provided for @sendResetLink.
  ///
  /// In en, this message translates to:
  /// **'Send Reset Link'**
  String get sendResetLink;

  /// No description provided for @resetEmailSent.
  ///
  /// In en, this message translates to:
  /// **'Password Reset Email Sent'**
  String get resetEmailSent;

  /// No description provided for @resetEmailSentSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Please check your email inbox and follow the instructions to reset your password.'**
  String get resetEmailSentSubtitle;

  /// No description provided for @backToLogin.
  ///
  /// In en, this message translates to:
  /// **'Back to Login'**
  String get backToLogin;

  /// No description provided for @checkingActiveTrips.
  ///
  /// In en, this message translates to:
  /// **'Checking for active trips...'**
  String get checkingActiveTrips;

  /// No description provided for @goodMorning.
  ///
  /// In en, this message translates to:
  /// **'Good Morning'**
  String get goodMorning;

  /// No description provided for @goodAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good Afternoon'**
  String get goodAfternoon;

  /// No description provided for @goodEvening.
  ///
  /// In en, this message translates to:
  /// **'Good Evening'**
  String get goodEvening;

  /// No description provided for @whereTo.
  ///
  /// In en, this message translates to:
  /// **'Where to?'**
  String get whereTo;

  /// No description provided for @professionalRidesAtYourService.
  ///
  /// In en, this message translates to:
  /// **'Professional rides at your service'**
  String get professionalRidesAtYourService;

  /// No description provided for @statAvailable.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get statAvailable;

  /// No description provided for @statRated.
  ///
  /// In en, this message translates to:
  /// **'Rated'**
  String get statRated;

  /// No description provided for @statFast.
  ///
  /// In en, this message translates to:
  /// **'Fast'**
  String get statFast;

  /// No description provided for @statService.
  ///
  /// In en, this message translates to:
  /// **'Service'**
  String get statService;

  /// No description provided for @bookARide.
  ///
  /// In en, this message translates to:
  /// **'BOOK A RIDE'**
  String get bookARide;

  /// No description provided for @tapToGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Tap to get started'**
  String get tapToGetStarted;

  /// No description provided for @quickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick Actions'**
  String get quickActions;

  /// No description provided for @hotels.
  ///
  /// In en, this message translates to:
  /// **'Hotels'**
  String get hotels;

  /// No description provided for @findStays.
  ///
  /// In en, this message translates to:
  /// **'Find stays'**
  String get findStays;

  /// No description provided for @restaurants.
  ///
  /// In en, this message translates to:
  /// **'Restaurants'**
  String get restaurants;

  /// No description provided for @diningSpots.
  ///
  /// In en, this message translates to:
  /// **'Dining spots'**
  String get diningSpots;

  /// No description provided for @shopping.
  ///
  /// In en, this message translates to:
  /// **'Shopping'**
  String get shopping;

  /// No description provided for @mallsAndStores.
  ///
  /// In en, this message translates to:
  /// **'Malls & stores'**
  String get mallsAndStores;

  /// No description provided for @tourism.
  ///
  /// In en, this message translates to:
  /// **'Tourism'**
  String get tourism;

  /// No description provided for @placesToSee.
  ///
  /// In en, this message translates to:
  /// **'Places to see'**
  String get placesToSee;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'{name} is coming soon'**
  String comingSoon(String name);

  /// No description provided for @allRightsReservedVersion.
  ///
  /// In en, this message translates to:
  /// **'All Rights Reserved • v1.0.0'**
  String get allRightsReservedVersion;

  /// No description provided for @guestUser.
  ///
  /// In en, this message translates to:
  /// **'Guest User'**
  String get guestUser;

  /// No description provided for @premiumMember.
  ///
  /// In en, this message translates to:
  /// **'PREMIUM MEMBER'**
  String get premiumMember;

  /// No description provided for @tripHistoryUpper.
  ///
  /// In en, this message translates to:
  /// **'TRIP HISTORY'**
  String get tripHistoryUpper;

  /// No description provided for @settingsUpper.
  ///
  /// In en, this message translates to:
  /// **'SETTINGS'**
  String get settingsUpper;

  /// No description provided for @signOutUpper.
  ///
  /// In en, this message translates to:
  /// **'SIGN OUT'**
  String get signOutUpper;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @accountInformation.
  ///
  /// In en, this message translates to:
  /// **'Account Information'**
  String get accountInformation;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email: {email}'**
  String emailLabel(String email);

  /// No description provided for @notLoggedIn.
  ///
  /// In en, this message translates to:
  /// **'Not logged in'**
  String get notLoggedIn;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// No description provided for @logoutConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to logout?'**
  String get logoutConfirm;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @aboutTarikNa.
  ///
  /// In en, this message translates to:
  /// **'About TarikNa'**
  String get aboutTarikNa;

  /// No description provided for @aboutDescription.
  ///
  /// In en, this message translates to:
  /// **'A modern taxi booking application built with Flutter and Firebase.'**
  String get aboutDescription;

  /// No description provided for @privacyDescription.
  ///
  /// In en, this message translates to:
  /// **'This app collects and uses your location data to provide taxi services. Your personal information is protected and not shared with third parties without your consent. For more details, please visit our website.'**
  String get privacyDescription;

  /// No description provided for @noConnectionBanner.
  ///
  /// In en, this message translates to:
  /// **'No connection. Check your internet settings.'**
  String get noConnectionBanner;

  /// No description provided for @backOnlineBanner.
  ///
  /// In en, this message translates to:
  /// **'Back online'**
  String get backOnlineBanner;

  /// No description provided for @retryUpper.
  ///
  /// In en, this message translates to:
  /// **'RETRY'**
  String get retryUpper;

  /// No description provided for @hideUpper.
  ///
  /// In en, this message translates to:
  /// **'HIDE'**
  String get hideUpper;

  /// No description provided for @noInternetConnection.
  ///
  /// In en, this message translates to:
  /// **'No internet connection'**
  String get noInternetConnection;

  /// No description provided for @connectToInternetToUse.
  ///
  /// In en, this message translates to:
  /// **'Connect to internet to use'**
  String get connectToInternetToUse;

  /// No description provided for @setPickup.
  ///
  /// In en, this message translates to:
  /// **'Set Pickup'**
  String get setPickup;

  /// No description provided for @setDestination.
  ///
  /// In en, this message translates to:
  /// **'Set Destination'**
  String get setDestination;

  /// No description provided for @setStopNumber.
  ///
  /// In en, this message translates to:
  /// **'Set Stop {number}'**
  String setStopNumber(int number);

  /// No description provided for @confirmRide.
  ///
  /// In en, this message translates to:
  /// **'Confirm Ride'**
  String get confirmRide;

  /// No description provided for @moving.
  ///
  /// In en, this message translates to:
  /// **'Moving...'**
  String get moving;

  /// No description provided for @searchOrDragPickup.
  ///
  /// In en, this message translates to:
  /// **'Search or drag map to set pickup'**
  String get searchOrDragPickup;

  /// No description provided for @searchOrDragDestination.
  ///
  /// In en, this message translates to:
  /// **'Search or drag to set destination'**
  String get searchOrDragDestination;

  /// No description provided for @searchOrDragStop.
  ///
  /// In en, this message translates to:
  /// **'Search or drag map to set stop'**
  String get searchOrDragStop;

  /// No description provided for @useCurrentLocation.
  ///
  /// In en, this message translates to:
  /// **'Use current location'**
  String get useCurrentLocation;

  /// No description provided for @gpsLocation.
  ///
  /// In en, this message translates to:
  /// **'GPS location'**
  String get gpsLocation;

  /// No description provided for @chooseOnMap.
  ///
  /// In en, this message translates to:
  /// **'Choose on map'**
  String get chooseOnMap;

  /// No description provided for @dragPinExactSpot.
  ///
  /// In en, this message translates to:
  /// **'Drag the pin to any exact spot'**
  String get dragPinExactSpot;

  /// No description provided for @confirmPickupUpper.
  ///
  /// In en, this message translates to:
  /// **'CONFIRM PICKUP'**
  String get confirmPickupUpper;

  /// No description provided for @confirmDestinationUpper.
  ///
  /// In en, this message translates to:
  /// **'CONFIRM DESTINATION'**
  String get confirmDestinationUpper;

  /// No description provided for @confirmStopUpper.
  ///
  /// In en, this message translates to:
  /// **'CONFIRM STOP'**
  String get confirmStopUpper;

  /// No description provided for @removeUpper.
  ///
  /// In en, this message translates to:
  /// **'REMOVE'**
  String get removeUpper;

  /// No description provided for @pickup.
  ///
  /// In en, this message translates to:
  /// **'Pickup'**
  String get pickup;

  /// No description provided for @destination.
  ///
  /// In en, this message translates to:
  /// **'Destination'**
  String get destination;

  /// No description provided for @stopNumber.
  ///
  /// In en, this message translates to:
  /// **'Stop {number}'**
  String stopNumber(int number);

  /// No description provided for @addAStop.
  ///
  /// In en, this message translates to:
  /// **'Add a stop'**
  String get addAStop;

  /// No description provided for @addStop.
  ///
  /// In en, this message translates to:
  /// **'Add stop'**
  String get addStop;

  /// No description provided for @selectRideClass.
  ///
  /// In en, this message translates to:
  /// **'Select Ride Class'**
  String get selectRideClass;

  /// No description provided for @cashOnArrival.
  ///
  /// In en, this message translates to:
  /// **'Cash on Arrival'**
  String get cashOnArrival;

  /// No description provided for @requestRideUpper.
  ///
  /// In en, this message translates to:
  /// **'REQUEST RIDE'**
  String get requestRideUpper;

  /// No description provided for @setPickupAndDestinationUpper.
  ///
  /// In en, this message translates to:
  /// **'SET PICKUP & DESTINATION'**
  String get setPickupAndDestinationUpper;

  /// No description provided for @noInternetRequestRide.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Please connect to internet to request a ride.'**
  String get noInternetRequestRide;

  /// No description provided for @creatingTrip.
  ///
  /// In en, this message translates to:
  /// **'Creating trip...'**
  String get creatingTrip;

  /// No description provided for @tripError.
  ///
  /// In en, this message translates to:
  /// **'Trip Error'**
  String get tripError;

  /// No description provided for @failedToCreateTrip.
  ///
  /// In en, this message translates to:
  /// **'Failed to create trip: {error}'**
  String failedToCreateTrip(String error);

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @leaveBookingTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave Booking?'**
  String get leaveBookingTitle;

  /// No description provided for @leaveBookingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'What would you like to do with your selected locations?'**
  String get leaveBookingSubtitle;

  /// No description provided for @clearMapAndExit.
  ///
  /// In en, this message translates to:
  /// **'Clear Map & Exit'**
  String get clearMapAndExit;

  /// No description provided for @keepLocationsAndExit.
  ///
  /// In en, this message translates to:
  /// **'Keep Locations & Exit'**
  String get keepLocationsAndExit;

  /// No description provided for @continueBooking.
  ///
  /// In en, this message translates to:
  /// **'Continue Booking'**
  String get continueBooking;

  /// No description provided for @carBike.
  ///
  /// In en, this message translates to:
  /// **'Bike'**
  String get carBike;

  /// No description provided for @carStandard.
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get carStandard;

  /// No description provided for @carFemale.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get carFemale;

  /// No description provided for @carXl.
  ///
  /// In en, this message translates to:
  /// **'XL'**
  String get carXl;

  /// No description provided for @carVip.
  ///
  /// In en, this message translates to:
  /// **'VIP'**
  String get carVip;

  /// No description provided for @badgeFast.
  ///
  /// In en, this message translates to:
  /// **'Fast'**
  String get badgeFast;

  /// No description provided for @badgeWomen.
  ///
  /// In en, this message translates to:
  /// **'Women'**
  String get badgeWomen;

  /// No description provided for @badgeVip.
  ///
  /// In en, this message translates to:
  /// **'VIP'**
  String get badgeVip;

  /// No description provided for @seatOne.
  ///
  /// In en, this message translates to:
  /// **'1 seat'**
  String get seatOne;

  /// No description provided for @seatsFour.
  ///
  /// In en, this message translates to:
  /// **'4 seats'**
  String get seatsFour;

  /// No description provided for @seatsSix.
  ///
  /// In en, this message translates to:
  /// **'6 seats'**
  String get seatsSix;

  /// No description provided for @searchPickupTitle.
  ///
  /// In en, this message translates to:
  /// **'Search Pickup'**
  String get searchPickupTitle;

  /// No description provided for @searchPickupHint.
  ///
  /// In en, this message translates to:
  /// **'Search street, area, or landmark...'**
  String get searchPickupHint;

  /// No description provided for @searchDestinationTitle.
  ///
  /// In en, this message translates to:
  /// **'Search Destination'**
  String get searchDestinationTitle;

  /// No description provided for @searchDestinationHint.
  ///
  /// In en, this message translates to:
  /// **'Where are you going?'**
  String get searchDestinationHint;

  /// No description provided for @searchStopTitle.
  ///
  /// In en, this message translates to:
  /// **'Search Stop {number}'**
  String searchStopTitle(int number);

  /// No description provided for @searchStopHint.
  ///
  /// In en, this message translates to:
  /// **'Search stop location...'**
  String get searchStopHint;

  /// No description provided for @recentPlacesHeader.
  ///
  /// In en, this message translates to:
  /// **'RECENT PLACES'**
  String get recentPlacesHeader;

  /// No description provided for @googleResultsHeader.
  ///
  /// In en, this message translates to:
  /// **'GOOGLE RESULTS'**
  String get googleResultsHeader;

  /// No description provided for @searchResultsHeader.
  ///
  /// In en, this message translates to:
  /// **'SEARCH RESULTS'**
  String get searchResultsHeader;

  /// No description provided for @noMatchingPlaces.
  ///
  /// In en, this message translates to:
  /// **'No matching places found. Try pinning on the map.'**
  String get noMatchingPlaces;

  /// No description provided for @noMatchingDirectory.
  ///
  /// In en, this message translates to:
  /// **'No matching places found in map directory.'**
  String get noMatchingDirectory;

  /// No description provided for @dailySearchLimitReached.
  ///
  /// In en, this message translates to:
  /// **'Daily search limit reached. Use recent places or choose on map.'**
  String get dailySearchLimitReached;

  /// No description provided for @dailyGoogleLimitHint.
  ///
  /// In en, this message translates to:
  /// **'Daily Google search limit reached. Use \"Choose on map\" to pin any exact location.'**
  String get dailyGoogleLimitHint;

  /// No description provided for @searchWithGoogleFallback.
  ///
  /// In en, this message translates to:
  /// **'Can\'t find it? Search with Google ({remaining} left today)'**
  String searchWithGoogleFallback(int remaining);

  /// No description provided for @couldNotLoadCoords.
  ///
  /// In en, this message translates to:
  /// **'Could not load coordinates for this place. Please try another or pin on map.'**
  String get couldNotLoadCoords;

  /// No description provided for @tripHistory.
  ///
  /// In en, this message translates to:
  /// **'Trip History'**
  String get tripHistory;

  /// No description provided for @tabActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get tabActive;

  /// No description provided for @tabCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get tabCompleted;

  /// No description provided for @tabCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get tabCancelled;

  /// No description provided for @loadingTrips.
  ///
  /// In en, this message translates to:
  /// **'Loading trips...'**
  String get loadingTrips;

  /// No description provided for @errorLoadingTrips.
  ///
  /// In en, this message translates to:
  /// **'Error loading trips'**
  String get errorLoadingTrips;

  /// No description provided for @noActiveTrips.
  ///
  /// In en, this message translates to:
  /// **'No Active Trips'**
  String get noActiveTrips;

  /// No description provided for @noActiveTripsDesc.
  ///
  /// In en, this message translates to:
  /// **'Book a ride to get started!'**
  String get noActiveTripsDesc;

  /// No description provided for @noCompletedTrips.
  ///
  /// In en, this message translates to:
  /// **'No Completed Trips'**
  String get noCompletedTrips;

  /// No description provided for @noCompletedTripsDesc.
  ///
  /// In en, this message translates to:
  /// **'Your trip history will appear here'**
  String get noCompletedTripsDesc;

  /// No description provided for @noCancelledTrips.
  ///
  /// In en, this message translates to:
  /// **'No Cancelled Trips'**
  String get noCancelledTrips;

  /// No description provided for @noCancelledTripsDesc.
  ///
  /// In en, this message translates to:
  /// **'That\'s a good thing!'**
  String get noCancelledTripsDesc;

  /// No description provided for @noTripsFound.
  ///
  /// In en, this message translates to:
  /// **'No Trips Found'**
  String get noTripsFound;

  /// No description provided for @unknownDate.
  ///
  /// In en, this message translates to:
  /// **'Unknown date'**
  String get unknownDate;

  /// No description provided for @unknownPickup.
  ///
  /// In en, this message translates to:
  /// **'Unknown pickup'**
  String get unknownPickup;

  /// No description provided for @unknownDestination.
  ///
  /// In en, this message translates to:
  /// **'Unknown destination'**
  String get unknownDestination;

  /// No description provided for @statusSearching.
  ///
  /// In en, this message translates to:
  /// **'Searching'**
  String get statusSearching;

  /// No description provided for @statusAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get statusAccepted;

  /// No description provided for @statusArriving.
  ///
  /// In en, this message translates to:
  /// **'Arriving'**
  String get statusArriving;

  /// No description provided for @statusInProgress.
  ///
  /// In en, this message translates to:
  /// **'In Progress'**
  String get statusInProgress;

  /// No description provided for @statusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get statusCompleted;

  /// No description provided for @statusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get statusCancelled;

  /// No description provided for @trackingFindingDrivers.
  ///
  /// In en, this message translates to:
  /// **'Finding Drivers'**
  String get trackingFindingDrivers;

  /// No description provided for @trackingDriverRequested.
  ///
  /// In en, this message translates to:
  /// **'Driver Requested'**
  String get trackingDriverRequested;

  /// No description provided for @trackingDriverOnWay.
  ///
  /// In en, this message translates to:
  /// **'Driver on the Way'**
  String get trackingDriverOnWay;

  /// No description provided for @trackingDriverArrived.
  ///
  /// In en, this message translates to:
  /// **'Driver Has Arrived'**
  String get trackingDriverArrived;

  /// No description provided for @trackingTripInProgress.
  ///
  /// In en, this message translates to:
  /// **'Trip in Progress'**
  String get trackingTripInProgress;

  /// No description provided for @trackingTripCompleted.
  ///
  /// In en, this message translates to:
  /// **'Trip Completed'**
  String get trackingTripCompleted;

  /// No description provided for @trackingTripCancelled.
  ///
  /// In en, this message translates to:
  /// **'Trip Cancelled'**
  String get trackingTripCancelled;

  /// No description provided for @trackingNoDrivers.
  ///
  /// In en, this message translates to:
  /// **'No Drivers Available'**
  String get trackingNoDrivers;

  /// No description provided for @trackingTripStatus.
  ///
  /// In en, this message translates to:
  /// **'Trip Status'**
  String get trackingTripStatus;

  /// No description provided for @loadingTripInfo.
  ///
  /// In en, this message translates to:
  /// **'Loading trip information...'**
  String get loadingTripInfo;

  /// No description provided for @cancelTripTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel Trip?'**
  String get cancelTripTitle;

  /// No description provided for @cancelTripRequestConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to cancel your trip request?'**
  String get cancelTripRequestConfirm;

  /// No description provided for @cancelTripFeeConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to cancel this trip? Cancellation may incur fees.'**
  String get cancelTripFeeConfirm;

  /// No description provided for @yesCancel.
  ///
  /// In en, this message translates to:
  /// **'Yes, Cancel'**
  String get yesCancel;

  /// No description provided for @keepTrip.
  ///
  /// In en, this message translates to:
  /// **'Keep Trip'**
  String get keepTrip;

  /// No description provided for @no.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get no;

  /// No description provided for @cannotCancelOffline.
  ///
  /// In en, this message translates to:
  /// **'Cannot cancel trip while offline. Please check your connection.'**
  String get cannotCancelOffline;

  /// No description provided for @cancellingTrip.
  ///
  /// In en, this message translates to:
  /// **'Cancelling trip...'**
  String get cancellingTrip;

  /// No description provided for @tripCancelledSuccess.
  ///
  /// In en, this message translates to:
  /// **'Trip cancelled successfully'**
  String get tripCancelledSuccess;

  /// No description provided for @errorCancellingTrip.
  ///
  /// In en, this message translates to:
  /// **'Error cancelling trip: {error}'**
  String errorCancellingTrip(String error);

  /// No description provided for @driverArrivedBanner.
  ///
  /// In en, this message translates to:
  /// **'Your driver has arrived! 🚗'**
  String get driverArrivedBanner;

  /// No description provided for @driverInfoUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Driver information not available'**
  String get driverInfoUnavailable;

  /// No description provided for @driverConfirmedLoading.
  ///
  /// In en, this message translates to:
  /// **'Driver confirmed! Loading details...'**
  String get driverConfirmedLoading;

  /// No description provided for @driverDetailsNotFound.
  ///
  /// In en, this message translates to:
  /// **'Driver details not found'**
  String get driverDetailsNotFound;

  /// No description provided for @driverOnTheWayTitle.
  ///
  /// In en, this message translates to:
  /// **'Driver is on the way!'**
  String get driverOnTheWayTitle;

  /// No description provided for @driver.
  ///
  /// In en, this message translates to:
  /// **'Driver'**
  String get driver;

  /// No description provided for @yourDriver.
  ///
  /// In en, this message translates to:
  /// **'Your Driver'**
  String get yourDriver;

  /// No description provided for @online.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get online;

  /// No description provided for @vehicle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle'**
  String get vehicle;

  /// No description provided for @car.
  ///
  /// In en, this message translates to:
  /// **'Car'**
  String get car;

  /// No description provided for @plateLabel.
  ///
  /// In en, this message translates to:
  /// **'Plate: {plate}'**
  String plateLabel(String plate);

  /// No description provided for @etaLabel.
  ///
  /// In en, this message translates to:
  /// **'ETA: {eta}'**
  String etaLabel(String eta);

  /// No description provided for @etaShort.
  ///
  /// In en, this message translates to:
  /// **'ETA'**
  String get etaShort;

  /// No description provided for @call.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get call;

  /// No description provided for @driverPhoneUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Driver phone number not available'**
  String get driverPhoneUnavailable;

  /// No description provided for @noDriversDialogBody.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find any available drivers in your area. Would you like to try again?'**
  String get noDriversDialogBody;

  /// No description provided for @tryAgainUpper.
  ///
  /// In en, this message translates to:
  /// **'TRY AGAIN'**
  String get tryAgainUpper;

  /// No description provided for @cancelUpper.
  ///
  /// In en, this message translates to:
  /// **'CANCEL'**
  String get cancelUpper;

  /// No description provided for @findingYourDriver.
  ///
  /// In en, this message translates to:
  /// **'Finding Your Driver'**
  String get findingYourDriver;

  /// No description provided for @takingLongerThanUsual.
  ///
  /// In en, this message translates to:
  /// **'Taking a bit longer than usual...'**
  String get takingLongerThanUsual;

  /// No description provided for @scanningNearbyDrivers.
  ///
  /// In en, this message translates to:
  /// **'Scanning nearby drivers in your area'**
  String get scanningNearbyDrivers;

  /// No description provided for @awaitingDriverConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Awaiting Driver Confirmation'**
  String get awaitingDriverConfirmation;

  /// No description provided for @requestSentWaiting.
  ///
  /// In en, this message translates to:
  /// **'Your request has been sent. Waiting for a driver to accept...'**
  String get requestSentWaiting;

  /// No description provided for @yourRideIsConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Your ride is confirmed'**
  String get yourRideIsConfirmed;

  /// No description provided for @yourDriverHasArrived.
  ///
  /// In en, this message translates to:
  /// **'Your Driver Has Arrived!'**
  String get yourDriverHasArrived;

  /// No description provided for @headToPickupPoint.
  ///
  /// In en, this message translates to:
  /// **'Please head to your pickup point'**
  String get headToPickupPoint;

  /// No description provided for @distance.
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get distance;

  /// No description provided for @time.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get time;

  /// No description provided for @duration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get duration;

  /// No description provided for @fare.
  ///
  /// In en, this message translates to:
  /// **'Fare'**
  String get fare;

  /// No description provided for @totalFare.
  ///
  /// In en, this message translates to:
  /// **'Total Fare'**
  String get totalFare;

  /// No description provided for @rateYourTripUpper.
  ///
  /// In en, this message translates to:
  /// **'RATE YOUR TRIP  ⭐'**
  String get rateYourTripUpper;

  /// No description provided for @yourRatingPrefix.
  ///
  /// In en, this message translates to:
  /// **'Your rating: '**
  String get yourRatingPrefix;

  /// No description provided for @backToHomeUpper.
  ///
  /// In en, this message translates to:
  /// **'BACK TO HOME'**
  String get backToHomeUpper;

  /// No description provided for @backToHome.
  ///
  /// In en, this message translates to:
  /// **'Back to Home'**
  String get backToHome;

  /// No description provided for @noReasonProvided.
  ///
  /// In en, this message translates to:
  /// **'No reason provided'**
  String get noReasonProvided;

  /// No description provided for @youCancelledTrip.
  ///
  /// In en, this message translates to:
  /// **'You cancelled this trip'**
  String get youCancelledTrip;

  /// No description provided for @tripWasCancelled.
  ///
  /// In en, this message translates to:
  /// **'Trip was cancelled'**
  String get tripWasCancelled;

  /// No description provided for @requestNewRideUpper.
  ///
  /// In en, this message translates to:
  /// **'REQUEST NEW RIDE'**
  String get requestNewRideUpper;

  /// No description provided for @noDriversInAreaNow.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find drivers in your area right now.'**
  String get noDriversInAreaNow;

  /// No description provided for @cancelRequestUpper.
  ///
  /// In en, this message translates to:
  /// **'CANCEL REQUEST'**
  String get cancelRequestUpper;

  /// No description provided for @rateYourTripTitle.
  ///
  /// In en, this message translates to:
  /// **'Rate Your Trip'**
  String get rateYourTripTitle;

  /// No description provided for @howWasYourRide.
  ///
  /// In en, this message translates to:
  /// **'How was your ride experience?'**
  String get howWasYourRide;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @submit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submit;

  /// No description provided for @submittingRating.
  ///
  /// In en, this message translates to:
  /// **'Submitting your rating...'**
  String get submittingRating;

  /// No description provided for @ratingSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Thank you for your rating!'**
  String get ratingSubmitted;

  /// No description provided for @ratingTimeout.
  ///
  /// In en, this message translates to:
  /// **'Rating submission took too long'**
  String get ratingTimeout;

  /// No description provided for @calculating.
  ///
  /// In en, this message translates to:
  /// **'calculating...'**
  String get calculating;

  /// No description provided for @tripsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} trips'**
  String tripsCount(int count);

  /// No description provided for @timeLeft.
  ///
  /// In en, this message translates to:
  /// **'Time Left'**
  String get timeLeft;

  /// No description provided for @cancelTripButton.
  ///
  /// In en, this message translates to:
  /// **'Cancel Trip'**
  String get cancelTripButton;

  /// No description provided for @trackDriver.
  ///
  /// In en, this message translates to:
  /// **'Track Driver'**
  String get trackDriver;

  /// No description provided for @trackingDriverActive.
  ///
  /// In en, this message translates to:
  /// **'Tracking Live'**
  String get trackingDriverActive;

  /// No description provided for @awayFromPickup.
  ///
  /// In en, this message translates to:
  /// **'{distance} away'**
  String awayFromPickup(String distance);

  /// No description provided for @arrivingSoon.
  ///
  /// In en, this message translates to:
  /// **'< 1 min'**
  String get arrivingSoon;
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
      <String>['ar', 'en', 'fr'].contains(locale.languageCode);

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
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
