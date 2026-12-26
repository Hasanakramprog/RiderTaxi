// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'TarikNa';

  @override
  String get language => 'Language';

  @override
  String get languageFrenchMorocco => 'Français (Maroc)';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageEnglish => 'English';

  @override
  String get chooseLanguage => 'Choose Language';

  @override
  String get welcomeBack => 'Welcome Back';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get confirmPassword => 'Confirm Password';

  @override
  String get fullName => 'Full Name';

  @override
  String get signIn => 'SIGN IN';

  @override
  String get signInTitle => 'Sign In';

  @override
  String get signUp => 'Sign Up';

  @override
  String get createAccount => 'CREATE ACCOUNT';

  @override
  String get joinUsForBetterRide => 'Join us for a better ride';

  @override
  String get dontHaveAccount => 'Don\'t have an account? ';

  @override
  String get alreadyHaveAccount => 'Already have an account? ';

  @override
  String get enterYourEmail => 'Please enter your email';

  @override
  String get enterValidEmail => 'Please enter a valid email';

  @override
  String get enterYourPassword => 'Please enter your password';

  @override
  String get enterPassword => 'Please enter a password';

  @override
  String get confirmYourPassword => 'Please confirm your password';

  @override
  String get enterYourName => 'Please enter your name';

  @override
  String get passwordMinLength => 'Password must be at least 6 characters';

  @override
  String get passwordsDoNotMatch => 'Passwords do not match';

  @override
  String get errUserNotFound => 'No account found with this email';

  @override
  String get errWrongPassword => 'Incorrect password';

  @override
  String get errInvalidEmail => 'Invalid email address';

  @override
  String get errUserDisabled => 'This account has been disabled';

  @override
  String get errLoginFailed => 'Login failed. Please try again';

  @override
  String get errEmailInUse => 'An account already exists with this email';

  @override
  String get errWeakPassword => 'Password is too weak';

  @override
  String get errRegistrationFailed => 'Registration failed. Please try again';

  @override
  String get errGeneric => 'An error occurred. Please try again';

  @override
  String get resetPassword => 'Reset Password';

  @override
  String get forgotYourPassword => 'Forgot Your Password?';

  @override
  String get forgotPasswordSubtitle =>
      'Enter your email address and we\'ll send you a link to reset your password.';

  @override
  String get sendResetLink => 'Send Reset Link';

  @override
  String get resetEmailSent => 'Password Reset Email Sent';

  @override
  String get resetEmailSentSubtitle =>
      'Please check your email inbox and follow the instructions to reset your password.';

  @override
  String get backToLogin => 'Back to Login';

  @override
  String get checkingActiveTrips => 'Checking for active trips...';

  @override
  String get goodMorning => 'Good Morning';

  @override
  String get goodAfternoon => 'Good Afternoon';

  @override
  String get goodEvening => 'Good Evening';

  @override
  String get whereTo => 'Where to?';

  @override
  String get professionalRidesAtYourService =>
      'Professional rides at your service';

  @override
  String get statAvailable => 'Available';

  @override
  String get statRated => 'Rated';

  @override
  String get statFast => 'Fast';

  @override
  String get statService => 'Service';

  @override
  String get bookARide => 'BOOK A RIDE';

  @override
  String get tapToGetStarted => 'Tap to get started';

  @override
  String get quickActions => 'Quick Actions';

  @override
  String get hotels => 'Hotels';

  @override
  String get findStays => 'Find stays';

  @override
  String get restaurants => 'Restaurants';

  @override
  String get diningSpots => 'Dining spots';

  @override
  String get shopping => 'Shopping';

  @override
  String get mallsAndStores => 'Malls & stores';

  @override
  String get tourism => 'Tourism';

  @override
  String get placesToSee => 'Places to see';

  @override
  String comingSoon(String name) {
    return '$name is coming soon';
  }

  @override
  String get allRightsReservedVersion => 'All Rights Reserved • v1.0.0';

  @override
  String get guestUser => 'Guest User';

  @override
  String get premiumMember => 'PREMIUM MEMBER';

  @override
  String get tripHistoryUpper => 'TRIP HISTORY';

  @override
  String get settingsUpper => 'SETTINGS';

  @override
  String get signOutUpper => 'SIGN OUT';

  @override
  String get settings => 'Settings';

  @override
  String get accountInformation => 'Account Information';

  @override
  String emailLabel(String email) {
    return 'Email: $email';
  }

  @override
  String get notLoggedIn => 'Not logged in';

  @override
  String get notifications => 'Notifications';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get about => 'About';

  @override
  String get logout => 'Logout';

  @override
  String get logoutConfirm => 'Are you sure you want to logout?';

  @override
  String get cancel => 'Cancel';

  @override
  String get close => 'Close';

  @override
  String get aboutTarikNa => 'About TarikNa';

  @override
  String get aboutDescription =>
      'A modern taxi booking application built with Flutter and Firebase.';

  @override
  String get privacyDescription =>
      'This app collects and uses your location data to provide taxi services. Your personal information is protected and not shared with third parties without your consent. For more details, please visit our website.';

  @override
  String get noConnectionBanner =>
      'No connection. Check your internet settings.';

  @override
  String get backOnlineBanner => 'Back online';

  @override
  String get retryUpper => 'RETRY';

  @override
  String get hideUpper => 'HIDE';

  @override
  String get noInternetConnection => 'No internet connection';

  @override
  String get connectToInternetToUse => 'Connect to internet to use';

  @override
  String get setPickup => 'Set Pickup';

  @override
  String get setDestination => 'Set Destination';

  @override
  String setStopNumber(int number) {
    return 'Set Stop $number';
  }

  @override
  String get confirmRide => 'Confirm Ride';

  @override
  String get moving => 'Moving...';

  @override
  String get searchOrDragPickup => 'Search or drag map to set pickup';

  @override
  String get searchOrDragDestination => 'Search or drag to set destination';

  @override
  String get searchOrDragStop => 'Search or drag map to set stop';

  @override
  String get useCurrentLocation => 'Use current location';

  @override
  String get gpsLocation => 'GPS location';

  @override
  String get chooseOnMap => 'Choose on map';

  @override
  String get dragPinExactSpot => 'Drag the pin to any exact spot';

  @override
  String get confirmPickupUpper => 'CONFIRM PICKUP';

  @override
  String get confirmDestinationUpper => 'CONFIRM DESTINATION';

  @override
  String get confirmStopUpper => 'CONFIRM STOP';

  @override
  String get removeUpper => 'REMOVE';

  @override
  String get pickup => 'Pickup';

  @override
  String get destination => 'Destination';

  @override
  String stopNumber(int number) {
    return 'Stop $number';
  }

  @override
  String get addAStop => 'Add a stop';

  @override
  String get addStop => 'Add stop';

  @override
  String get selectRideClass => 'Select Ride Class';

  @override
  String get cashOnArrival => 'Cash on Arrival';

  @override
  String get requestRideUpper => 'REQUEST RIDE';

  @override
  String get setPickupAndDestinationUpper => 'SET PICKUP & DESTINATION';

  @override
  String get noInternetRequestRide =>
      'No internet connection. Please connect to internet to request a ride.';

  @override
  String get creatingTrip => 'Creating trip...';

  @override
  String get tripError => 'Trip Error';

  @override
  String failedToCreateTrip(String error) {
    return 'Failed to create trip: $error';
  }

  @override
  String get ok => 'OK';

  @override
  String get leaveBookingTitle => 'Leave Booking?';

  @override
  String get leaveBookingSubtitle =>
      'What would you like to do with your selected locations?';

  @override
  String get clearMapAndExit => 'Clear Map & Exit';

  @override
  String get keepLocationsAndExit => 'Keep Locations & Exit';

  @override
  String get continueBooking => 'Continue Booking';

  @override
  String get carBike => 'Bike';

  @override
  String get carStandard => 'Standard';

  @override
  String get carFemale => 'Female';

  @override
  String get carXl => 'XL';

  @override
  String get carVip => 'VIP';

  @override
  String get badgeFast => 'Fast';

  @override
  String get badgeWomen => 'Women';

  @override
  String get badgeVip => 'VIP';

  @override
  String get seatOne => '1 seat';

  @override
  String get seatsFour => '4 seats';

  @override
  String get seatsSix => '6 seats';

  @override
  String get searchPickupTitle => 'Search Pickup';

  @override
  String get searchPickupHint => 'Search street, area, or landmark...';

  @override
  String get searchDestinationTitle => 'Search Destination';

  @override
  String get searchDestinationHint => 'Where are you going?';

  @override
  String searchStopTitle(int number) {
    return 'Search Stop $number';
  }

  @override
  String get searchStopHint => 'Search stop location...';

  @override
  String get recentPlacesHeader => 'RECENT PLACES';

  @override
  String get googleResultsHeader => 'GOOGLE RESULTS';

  @override
  String get searchResultsHeader => 'SEARCH RESULTS';

  @override
  String get noMatchingPlaces =>
      'No matching places found. Try pinning on the map.';

  @override
  String get noMatchingDirectory =>
      'No matching places found in map directory.';

  @override
  String get dailySearchLimitReached =>
      'Daily search limit reached. Use recent places or choose on map.';

  @override
  String get dailyGoogleLimitHint =>
      'Daily Google search limit reached. Use \"Choose on map\" to pin any exact location.';

  @override
  String searchWithGoogleFallback(int remaining) {
    return 'Can\'t find it? Search with Google ($remaining left today)';
  }

  @override
  String get couldNotLoadCoords =>
      'Could not load coordinates for this place. Please try another or pin on map.';

  @override
  String get tripHistory => 'Trip History';

  @override
  String get tabActive => 'Active';

  @override
  String get tabCompleted => 'Completed';

  @override
  String get tabCancelled => 'Cancelled';

  @override
  String get loadingTrips => 'Loading trips...';

  @override
  String get errorLoadingTrips => 'Error loading trips';

  @override
  String get noActiveTrips => 'No Active Trips';

  @override
  String get noActiveTripsDesc => 'Book a ride to get started!';

  @override
  String get noCompletedTrips => 'No Completed Trips';

  @override
  String get noCompletedTripsDesc => 'Your trip history will appear here';

  @override
  String get noCancelledTrips => 'No Cancelled Trips';

  @override
  String get noCancelledTripsDesc => 'That\'s a good thing!';

  @override
  String get noTripsFound => 'No Trips Found';

  @override
  String get unknownDate => 'Unknown date';

  @override
  String get unknownPickup => 'Unknown pickup';

  @override
  String get unknownDestination => 'Unknown destination';

  @override
  String get statusSearching => 'Searching';

  @override
  String get statusAccepted => 'Accepted';

  @override
  String get statusArriving => 'Arriving';

  @override
  String get statusInProgress => 'In Progress';

  @override
  String get statusCompleted => 'Completed';

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String get trackingFindingDrivers => 'Finding Drivers';

  @override
  String get trackingDriverRequested => 'Driver Requested';

  @override
  String get trackingDriverOnWay => 'Driver on the Way';

  @override
  String get trackingDriverArrived => 'Driver Has Arrived';

  @override
  String get trackingTripInProgress => 'Trip in Progress';

  @override
  String get trackingTripCompleted => 'Trip Completed';

  @override
  String get trackingTripCancelled => 'Trip Cancelled';

  @override
  String get trackingNoDrivers => 'No Drivers Available';

  @override
  String get trackingTripStatus => 'Trip Status';

  @override
  String get loadingTripInfo => 'Loading trip information...';

  @override
  String get cancelTripTitle => 'Cancel Trip?';

  @override
  String get cancelTripRequestConfirm =>
      'Are you sure you want to cancel your trip request?';

  @override
  String get cancelTripFeeConfirm =>
      'Are you sure you want to cancel this trip? Cancellation may incur fees.';

  @override
  String get yesCancel => 'Yes, Cancel';

  @override
  String get keepTrip => 'Keep Trip';

  @override
  String get no => 'No';

  @override
  String get cannotCancelOffline =>
      'Cannot cancel trip while offline. Please check your connection.';

  @override
  String get cancellingTrip => 'Cancelling trip...';

  @override
  String get tripCancelledSuccess => 'Trip cancelled successfully';

  @override
  String errorCancellingTrip(String error) {
    return 'Error cancelling trip: $error';
  }

  @override
  String get driverArrivedBanner => 'Your driver has arrived! 🚗';

  @override
  String get driverInfoUnavailable => 'Driver information not available';

  @override
  String get driverConfirmedLoading => 'Driver confirmed! Loading details...';

  @override
  String get driverDetailsNotFound => 'Driver details not found';

  @override
  String get driverOnTheWayTitle => 'Driver is on the way!';

  @override
  String get driver => 'Driver';

  @override
  String get yourDriver => 'Your Driver';

  @override
  String get online => 'Online';

  @override
  String get vehicle => 'Vehicle';

  @override
  String get car => 'Car';

  @override
  String plateLabel(String plate) {
    return 'Plate: $plate';
  }

  @override
  String etaLabel(String eta) {
    return 'ETA: $eta';
  }

  @override
  String get etaShort => 'ETA';

  @override
  String get call => 'Call';

  @override
  String get driverPhoneUnavailable => 'Driver phone number not available';

  @override
  String get noDriversDialogBody =>
      'We couldn\'t find any available drivers in your area. Would you like to try again?';

  @override
  String get tryAgainUpper => 'TRY AGAIN';

  @override
  String get cancelUpper => 'CANCEL';

  @override
  String get findingYourDriver => 'Finding Your Driver';

  @override
  String get takingLongerThanUsual => 'Taking a bit longer than usual...';

  @override
  String get scanningNearbyDrivers => 'Scanning nearby drivers in your area';

  @override
  String get awaitingDriverConfirmation => 'Awaiting Driver Confirmation';

  @override
  String get requestSentWaiting =>
      'Your request has been sent. Waiting for a driver to accept...';

  @override
  String get yourRideIsConfirmed => 'Your ride is confirmed';

  @override
  String get yourDriverHasArrived => 'Your Driver Has Arrived!';

  @override
  String get headToPickupPoint => 'Please head to your pickup point';

  @override
  String get distance => 'Distance';

  @override
  String get time => 'Time';

  @override
  String get duration => 'Duration';

  @override
  String get fare => 'Fare';

  @override
  String get totalFare => 'Total Fare';

  @override
  String get rateYourTripUpper => 'RATE YOUR TRIP  ⭐';

  @override
  String get yourRatingPrefix => 'Your rating: ';

  @override
  String get backToHomeUpper => 'BACK TO HOME';

  @override
  String get backToHome => 'Back to Home';

  @override
  String get noReasonProvided => 'No reason provided';

  @override
  String get youCancelledTrip => 'You cancelled this trip';

  @override
  String get tripWasCancelled => 'Trip was cancelled';

  @override
  String get requestNewRideUpper => 'REQUEST NEW RIDE';

  @override
  String get noDriversInAreaNow =>
      'We couldn\'t find drivers in your area right now.';

  @override
  String get cancelRequestUpper => 'CANCEL REQUEST';

  @override
  String get rateYourTripTitle => 'Rate Your Trip';

  @override
  String get howWasYourRide => 'How was your ride experience?';

  @override
  String get skip => 'Skip';

  @override
  String get submit => 'Submit';

  @override
  String get submittingRating => 'Submitting your rating...';

  @override
  String get ratingSubmitted => 'Thank you for your rating!';

  @override
  String get ratingTimeout => 'Rating submission took too long';

  @override
  String get calculating => 'calculating...';

  @override
  String tripsCount(int count) {
    return '$count trips';
  }

  @override
  String get timeLeft => 'Time Left';

  @override
  String get cancelTripButton => 'Cancel Trip';

  @override
  String get trackDriver => 'Track Driver';

  @override
  String get trackingDriverActive => 'Tracking Live';

  @override
  String awayFromPickup(String distance) {
    return '$distance away';
  }

  @override
  String get arrivingSoon => '< 1 min';
}
