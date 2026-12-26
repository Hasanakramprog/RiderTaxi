// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'طريقنا';

  @override
  String get language => 'اللغة';

  @override
  String get languageFrenchMorocco => 'Français (Maroc)';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageEnglish => 'English';

  @override
  String get chooseLanguage => 'اختر اللغة';

  @override
  String get welcomeBack => 'مرحباً بعودتك';

  @override
  String get email => 'البريد الإلكتروني';

  @override
  String get password => 'كلمة المرور';

  @override
  String get confirmPassword => 'تأكيد كلمة المرور';

  @override
  String get fullName => 'الاسم الكامل';

  @override
  String get signIn => 'تسجيل الدخول';

  @override
  String get signInTitle => 'تسجيل الدخول';

  @override
  String get signUp => 'إنشاء حساب';

  @override
  String get createAccount => 'إنشاء حساب جديد';

  @override
  String get joinUsForBetterRide => 'انضم إلينا لرحلات مريحة وآمنة';

  @override
  String get dontHaveAccount => 'ليس لديك حساب؟ ';

  @override
  String get alreadyHaveAccount => 'لديك حساب بالفعل؟ ';

  @override
  String get enterYourEmail => 'يرجى إدخال البريد الإلكتروني';

  @override
  String get enterValidEmail => 'يرجى إدخال بريد إلكتروني صحيح';

  @override
  String get enterYourPassword => 'يرجى إدخال كلمة المرور';

  @override
  String get enterPassword => 'يرجى اختيار كلمة مرور';

  @override
  String get confirmYourPassword => 'يرجى تأكيد كلمة المرور';

  @override
  String get enterYourName => 'يرجى إدخال الاسم الكامل';

  @override
  String get passwordMinLength =>
      'يجب أن تتكون كلمة المرور من 6 أحرف على الأقل';

  @override
  String get passwordsDoNotMatch => 'كلمتا المرور غير متطابقتين';

  @override
  String get errUserNotFound => 'لا يوجد حساب مسجل بهذا البريد الإلكتروني';

  @override
  String get errWrongPassword => 'كلمة المرور غير صحيحة';

  @override
  String get errInvalidEmail => 'البريد الإلكتروني غير صالح';

  @override
  String get errUserDisabled => 'تم تعطيل هذا الحساب';

  @override
  String get errLoginFailed => 'فشل تسجيل الدخول. يرجى المحاولة مجدداً';

  @override
  String get errEmailInUse => 'يوجد حساب مسجل مسبقاً بهذا البريد الإلكتروني';

  @override
  String get errWeakPassword => 'كلمة المرور ضعيفة جداً';

  @override
  String get errRegistrationFailed => 'فشل إنشاء الحساب. يرجى المحاولة مجدداً';

  @override
  String get errGeneric => 'حدث خطأ ما. يرجى المحاولة مجدداً';

  @override
  String get resetPassword => 'استعادة كلمة المرور';

  @override
  String get forgotYourPassword => 'نسيت كلمة المرور؟';

  @override
  String get forgotPasswordSubtitle =>
      'أدخل بريدك الإلكتروني وسنرسل لك رابطاً لإعادة تعيين كلمة المرور.';

  @override
  String get sendResetLink => 'إرسال الرابط';

  @override
  String get resetEmailSent => 'تم إرسال رابط الاستعادة';

  @override
  String get resetEmailSentSubtitle =>
      'يرجى التحقق من بريدك الإلكتروني واتباع التعليمات لإعادة تعيين كلمة المرور.';

  @override
  String get backToLogin => 'العودة لتسجيل الدخول';

  @override
  String get checkingActiveTrips => 'جاري التحقق من الرحلات الجارية...';

  @override
  String get goodMorning => 'صباح الخير';

  @override
  String get goodAfternoon => 'مساء الخير';

  @override
  String get goodEvening => 'مساء الخير';

  @override
  String get whereTo => 'إلى أين؟';

  @override
  String get professionalRidesAtYourService => 'سائقون محترفون في خدمتك';

  @override
  String get statAvailable => 'متاح';

  @override
  String get statRated => 'التقييم';

  @override
  String get statFast => 'سريع';

  @override
  String get statService => 'الخدمة';

  @override
  String get bookARide => 'اطلب رحلة الآن';

  @override
  String get tapToGetStarted => 'اضغط للبدء';

  @override
  String get quickActions => 'خدمات سريعة';

  @override
  String get hotels => 'فنادق';

  @override
  String get findStays => 'أماكن إقامة';

  @override
  String get restaurants => 'مطاعم';

  @override
  String get diningSpots => 'أفضل المطاعم';

  @override
  String get shopping => 'تسوق';

  @override
  String get mallsAndStores => 'متاجر ومولات';

  @override
  String get tourism => 'سياحة';

  @override
  String get placesToSee => 'أماكن للزيارة';

  @override
  String comingSoon(String name) {
    return 'خدمة $name ستتوفر قريباً';
  }

  @override
  String get allRightsReservedVersion => 'جميع الحقوق محفوظة • v1.0.0';

  @override
  String get guestUser => 'زائر';

  @override
  String get premiumMember => 'عضو مميز';

  @override
  String get tripHistoryUpper => 'سجل الرحلات';

  @override
  String get settingsUpper => 'الإعدادات';

  @override
  String get signOutUpper => 'تسجيل الخروج';

  @override
  String get settings => 'الإعدادات';

  @override
  String get accountInformation => 'معلومات الحساب';

  @override
  String emailLabel(String email) {
    return 'البريد الإلكتروني: $email';
  }

  @override
  String get notLoggedIn => 'غير مسجل الدخول';

  @override
  String get notifications => 'الإشعارات';

  @override
  String get privacyPolicy => 'سياسة الخصوصية';

  @override
  String get about => 'حول التطبيق';

  @override
  String get logout => 'تسجيل الخروج';

  @override
  String get logoutConfirm => 'هل أنت متأكد من رغبتك في تسجيل الخروج؟';

  @override
  String get cancel => 'إلغاء';

  @override
  String get close => 'إغلاق';

  @override
  String get aboutTarikNa => 'حول طريقنا';

  @override
  String get aboutDescription =>
      'طريقنا هو تطبيقك الموثوق لطلب سيارات الأجرة والرحلات السريعة في المغرب.';

  @override
  String get privacyDescription =>
      'يستخدم هذا التطبيق موقعك الجغرافي فقط لربطك بالسائقين القريبين وتتبع رحلاتك. تبقى بياناتك الشخصية محمية ولا تتم مشاركتها مع أي طرف ثالث دون موافقتك.';

  @override
  String get noConnectionBanner => 'لا يوجد اتصال. تحقق من إعدادات الإنترنت.';

  @override
  String get backOnlineBanner => 'تم استعادة الاتصال بالإنترنت';

  @override
  String get retryUpper => 'إعادة المحاولة';

  @override
  String get hideUpper => 'إخفاء';

  @override
  String get noInternetConnection => 'لا يوجد اتصال بالإنترنت';

  @override
  String get connectToInternetToUse => 'اتصل بالإنترنت للمتابعة';

  @override
  String get setPickup => 'نقطة الانطلاق';

  @override
  String get setDestination => 'الوجهة';

  @override
  String setStopNumber(int number) {
    return 'توقف $number';
  }

  @override
  String get confirmRide => 'تأكيد الرحلة';

  @override
  String get moving => 'جاري التحريك...';

  @override
  String get searchOrDragPickup => 'ابحث أو حرك الخريطة لنقطة الانطلاق';

  @override
  String get searchOrDragDestination => 'ابحث أو اختر الوجهة';

  @override
  String get searchOrDragStop => 'ابحث أو اختر نقطة التوقف';

  @override
  String get useCurrentLocation => 'موقعي الحالي';

  @override
  String get gpsLocation => 'موقع GPS';

  @override
  String get chooseOnMap => 'اختر على الخريطة';

  @override
  String get dragPinExactSpot => 'ضع العلامة في المكان الدقيق';

  @override
  String get confirmPickupUpper => 'تأكيد نقطة الانطلاق';

  @override
  String get confirmDestinationUpper => 'تأكيد الوجهة';

  @override
  String get confirmStopUpper => 'تأكيد التوقف';

  @override
  String get removeUpper => 'حذف';

  @override
  String get pickup => 'الانطلاق';

  @override
  String get destination => 'الوجهة';

  @override
  String stopNumber(int number) {
    return 'توقف $number';
  }

  @override
  String get addAStop => 'إضافة توقف';

  @override
  String get addStop => 'إضافة توقف';

  @override
  String get selectRideClass => 'اختر فئة الرحلة';

  @override
  String get cashOnArrival => 'الدفع نقداً عند الوصول';

  @override
  String get requestRideUpper => 'طلب الرحلة';

  @override
  String get setPickupAndDestinationUpper => 'حدد الانطلاق والوجهة';

  @override
  String get noInternetRequestRide =>
      'لا يوجد اتصال بالإنترنت. يرجى الاتصال لطلب رحلة.';

  @override
  String get creatingTrip => 'جاري إنشاء الرحلة...';

  @override
  String get tripError => 'خطأ في الرحلة';

  @override
  String failedToCreateTrip(String error) {
    return 'تعذر إنشاء الرحلة: $error';
  }

  @override
  String get ok => 'حسناً';

  @override
  String get leaveBookingTitle => 'مغادرة الحجز؟';

  @override
  String get leaveBookingSubtitle =>
      'ماذا تريد أن تفعل بالعناوين التي اخترتها؟';

  @override
  String get clearMapAndExit => 'مسح الخريطة والخروج';

  @override
  String get keepLocationsAndExit => 'الاحتفاظ بالعناوين والخروج';

  @override
  String get continueBooking => 'متابعة الحجز';

  @override
  String get carBike => 'دراجة';

  @override
  String get carStandard => 'عادي';

  @override
  String get carFemale => 'للنساء';

  @override
  String get carXl => 'XL';

  @override
  String get carVip => 'VIP';

  @override
  String get badgeFast => 'سريع';

  @override
  String get badgeWomen => 'نساء';

  @override
  String get badgeVip => 'VIP';

  @override
  String get seatOne => 'مقعد واحد';

  @override
  String get seatsFour => '4 مقاعد';

  @override
  String get seatsSix => '6 مقاعد';

  @override
  String get searchPickupTitle => 'البحث عن نقطة الانطلاق';

  @override
  String get searchPickupHint => 'ابحث عن حي، شارع، مقهى أو معلم...';

  @override
  String get searchDestinationTitle => 'البحث عن الوجهة';

  @override
  String get searchDestinationHint => 'إلى أين تريد الذهاب؟';

  @override
  String searchStopTitle(int number) {
    return 'البحث عن توقف $number';
  }

  @override
  String get searchStopHint => 'ابحث عن موقع التوقف...';

  @override
  String get recentPlacesHeader => 'الأماكن الأخيرة';

  @override
  String get googleResultsHeader => 'نتائج جوجل';

  @override
  String get searchResultsHeader => 'نتائج البحث';

  @override
  String get noMatchingPlaces =>
      'لم يتم العثور على أماكن مطابقة. جرب التحديد على الخريطة.';

  @override
  String get noMatchingDirectory => 'لم يتم العثور على نتائج مطابقة.';

  @override
  String get dailySearchLimitReached =>
      'تم بلوغ الحد اليومي للبحث. استخدم الأماكن الأخيرة أو الخريطة.';

  @override
  String get dailyGoogleLimitHint =>
      'تم بلوغ الحد اليومي. استخدم «اختر على الخريطة» لتحديد الموقع بدقة.';

  @override
  String searchWithGoogleFallback(int remaining) {
    return 'لم تجده؟ ابحث عبر جوجل (متبقي $remaining اليوم)';
  }

  @override
  String get couldNotLoadCoords =>
      'تعذر تحميل موقع هذا المكان. جرب مكاناً آخر أو اختر على الخريطة.';

  @override
  String get tripHistory => 'سجل الرحلات';

  @override
  String get tabActive => 'الجارية';

  @override
  String get tabCompleted => 'المكتملة';

  @override
  String get tabCancelled => 'الملغاة';

  @override
  String get loadingTrips => 'جاري تحميل الرحلات...';

  @override
  String get errorLoadingTrips => 'خطأ في تحميل الرحلات';

  @override
  String get noActiveTrips => 'لا توجد رحلات جارية';

  @override
  String get noActiveTripsDesc => 'اطلب رحلة الآن للبدء!';

  @override
  String get noCompletedTrips => 'لا توجد رحلات مكتملة';

  @override
  String get noCompletedTripsDesc => 'سيظهر سجل رحلاتك المكتملة هنا';

  @override
  String get noCancelledTrips => 'لا توجد رحلات ملغاة';

  @override
  String get noCancelledTripsDesc => 'هذا أمر رائع!';

  @override
  String get noTripsFound => 'لا توجد رحلات';

  @override
  String get unknownDate => 'تاريخ غير معروف';

  @override
  String get unknownPickup => 'نقطة انطلاق غير معروفة';

  @override
  String get unknownDestination => 'وجهة غير معروفة';

  @override
  String get statusSearching => 'جاري البحث';

  @override
  String get statusAccepted => 'تم القبول';

  @override
  String get statusArriving => 'في الطريق';

  @override
  String get statusInProgress => 'جارية';

  @override
  String get statusCompleted => 'مكتملة';

  @override
  String get statusCancelled => 'ملغاة';

  @override
  String get trackingFindingDrivers => 'البحث عن سائق';

  @override
  String get trackingDriverRequested => 'تم إرسال الطلب';

  @override
  String get trackingDriverOnWay => 'السائق في الطريق';

  @override
  String get trackingDriverArrived => 'وصل السائق';

  @override
  String get trackingTripInProgress => 'الرحلة جارية';

  @override
  String get trackingTripCompleted => 'اكتملت الرحلة';

  @override
  String get trackingTripCancelled => 'تم إلغاء الرحلة';

  @override
  String get trackingNoDrivers => 'لا يوجد سائقون متاحون';

  @override
  String get trackingTripStatus => 'حالة الرحلة';

  @override
  String get loadingTripInfo => 'جاري تحميل معلومات الرحلة...';

  @override
  String get cancelTripTitle => 'إلغاء الرحلة؟';

  @override
  String get cancelTripRequestConfirm =>
      'هل أنت متأكد من رغبتك في إلغاء طلب الرحلة؟';

  @override
  String get cancelTripFeeConfirm =>
      'هل أنت متأكد من إلغاء هذه الرحلة؟ قد تطبق رسوم إلغاء.';

  @override
  String get yesCancel => 'نعم، إلغاء';

  @override
  String get keepTrip => 'الاحتفاظ بالرحلة';

  @override
  String get no => 'لا';

  @override
  String get cannotCancelOffline =>
      'لا يمكن الإلغاء دون إنترنت. يرجى التحقق من الاتصال.';

  @override
  String get cancellingTrip => 'جاري إلغاء الرحلة...';

  @override
  String get tripCancelledSuccess => 'تم إلغاء الرحلة بنجاح';

  @override
  String errorCancellingTrip(String error) {
    return 'خطأ أثناء إلغاء الرحلة: $error';
  }

  @override
  String get driverArrivedBanner => 'وصل السائق إلى نقطة الانطلاق! 🚗';

  @override
  String get driverInfoUnavailable => 'معلومات السائق غير متوفرة';

  @override
  String get driverConfirmedLoading =>
      'تم العثور على سائق! جاري تحميل التفاصيل...';

  @override
  String get driverDetailsNotFound => 'لم يتم العثور على تفاصيل السائق';

  @override
  String get driverOnTheWayTitle => 'السائق في الطريق إليك!';

  @override
  String get driver => 'السائق';

  @override
  String get yourDriver => 'سائقك';

  @override
  String get online => 'متصل';

  @override
  String get vehicle => 'المركبة';

  @override
  String get car => 'سيارة';

  @override
  String plateLabel(String plate) {
    return 'اللوحة: $plate';
  }

  @override
  String etaLabel(String eta) {
    return 'الوصول خلال: $eta';
  }

  @override
  String get etaShort => 'الوصول';

  @override
  String get call => 'اتصال';

  @override
  String get driverPhoneUnavailable => 'رقم هاتف السائق غير متوفر';

  @override
  String get noDriversDialogBody =>
      'لم نتمكن من العثور على سائقين متاحين بالقرب منك حالياً. هل تريد المحاولة مجدداً؟';

  @override
  String get tryAgainUpper => 'حاول مجدداً';

  @override
  String get cancelUpper => 'إلغاء';

  @override
  String get findingYourDriver => 'جاري البحث عن سائق';

  @override
  String get takingLongerThanUsual => 'يستغرق الأمر وقتاً أطول من المعتاد...';

  @override
  String get scanningNearbyDrivers => 'نبحث عن أقرب السائقين في منطقتك';

  @override
  String get awaitingDriverConfirmation => 'بانتظار تأكيد السائق';

  @override
  String get requestSentWaiting =>
      'تم إرسال طلبك. بانتظار قبول أحد السائقين...';

  @override
  String get yourRideIsConfirmed => 'تم تأكيد رحلتك';

  @override
  String get yourDriverHasArrived => 'وصل السائق!';

  @override
  String get headToPickupPoint => 'يرجى التوجه إلى نقطة الانطلاق';

  @override
  String get distance => 'المسافة';

  @override
  String get time => 'الوقت';

  @override
  String get duration => 'المدة';

  @override
  String get fare => 'التعريفة';

  @override
  String get totalFare => 'المجموع';

  @override
  String get rateYourTripUpper => 'قيّم رحلتك  ⭐';

  @override
  String get yourRatingPrefix => 'تقييمك: ';

  @override
  String get backToHomeUpper => 'العودة للرئيسية';

  @override
  String get backToHome => 'العودة للرئيسية';

  @override
  String get noReasonProvided => 'لم يتم ذكر سبب';

  @override
  String get youCancelledTrip => 'قمت بإلغاء هذه الرحلة';

  @override
  String get tripWasCancelled => 'تم إلغاء الرحلة';

  @override
  String get requestNewRideUpper => 'اطلب رحلة جديدة';

  @override
  String get noDriversInAreaNow => 'لا يوجد سائقون متاحون في منطقتك حالياً.';

  @override
  String get cancelRequestUpper => 'إلغاء الطلب';

  @override
  String get rateYourTripTitle => 'قيّم رحلتك';

  @override
  String get howWasYourRide => 'كيف كانت تجربتك في هذه الرحلة؟';

  @override
  String get skip => 'تخطي';

  @override
  String get submit => 'إرسال';

  @override
  String get submittingRating => 'جاري إرسال التقييم...';

  @override
  String get ratingSubmitted => 'شكراً لتقييمك!';

  @override
  String get ratingTimeout => 'استغرق إرسال التقييم وقتاً طويلاً';

  @override
  String get calculating => 'جاري الحساب...';

  @override
  String tripsCount(int count) {
    return '$count رحلات';
  }

  @override
  String get timeLeft => 'الوقت المتبقي';

  @override
  String get cancelTripButton => 'إلغاء الرحلة';

  @override
  String get trackDriver => 'تتبع السائق';

  @override
  String get trackingDriverActive => 'التتبع مباشر';

  @override
  String awayFromPickup(String distance) {
    return 'على بُعد $distance';
  }

  @override
  String get arrivingSoon => 'أقل من دقيقة';
}
