// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appName => 'TarikNa';

  @override
  String get language => 'Langue';

  @override
  String get languageFrenchMorocco => 'Français (Maroc)';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageEnglish => 'English';

  @override
  String get chooseLanguage => 'Choisir la langue';

  @override
  String get welcomeBack => 'Bon retour parmi nous';

  @override
  String get email => 'Adresse e-mail';

  @override
  String get password => 'Mot de passe';

  @override
  String get confirmPassword => 'Confirmer le mot de passe';

  @override
  String get fullName => 'Nom complet';

  @override
  String get signIn => 'SE CONNECTER';

  @override
  String get signInTitle => 'Se connecter';

  @override
  String get signUp => 'S\'inscrire';

  @override
  String get createAccount => 'CRÉER UN COMPTE';

  @override
  String get joinUsForBetterRide =>
      'Rejoignez-nous pour des courses en toute sérénité';

  @override
  String get dontHaveAccount => 'Pas encore de compte ? ';

  @override
  String get alreadyHaveAccount => 'Vous avez déjà un compte ? ';

  @override
  String get enterYourEmail => 'Veuillez saisir votre adresse e-mail';

  @override
  String get enterValidEmail => 'Veuillez saisir une adresse e-mail valide';

  @override
  String get enterYourPassword => 'Veuillez saisir votre mot de passe';

  @override
  String get enterPassword => 'Veuillez choisir un mot de passe';

  @override
  String get confirmYourPassword => 'Veuillez confirmer votre mot de passe';

  @override
  String get enterYourName => 'Veuillez saisir votre nom complet';

  @override
  String get passwordMinLength =>
      'Le mot de passe doit contenir au moins 6 caractères';

  @override
  String get passwordsDoNotMatch => 'Les mots de passe ne correspondent pas';

  @override
  String get errUserNotFound => 'Aucun compte trouvé avec cette adresse e-mail';

  @override
  String get errWrongPassword => 'Mot de passe incorrect';

  @override
  String get errInvalidEmail => 'Adresse e-mail invalide';

  @override
  String get errUserDisabled => 'Ce compte a été désactivé';

  @override
  String get errLoginFailed => 'Échec de la connexion. Veuillez réessayer';

  @override
  String get errEmailInUse => 'Un compte existe déjà avec cette adresse e-mail';

  @override
  String get errWeakPassword => 'Le mot de passe est trop faible';

  @override
  String get errRegistrationFailed =>
      'Échec de l\'inscription. Veuillez réessayer';

  @override
  String get errGeneric => 'Une erreur est survenue. Veuillez réessayer';

  @override
  String get resetPassword => 'Mot de passe oublié';

  @override
  String get forgotYourPassword => 'Mot de passe oublié ?';

  @override
  String get forgotPasswordSubtitle =>
      'Saisissez votre adresse e-mail et nous vous enverrons un lien pour réinitialiser votre mot de passe.';

  @override
  String get sendResetLink => 'Envoyer le lien';

  @override
  String get resetEmailSent => 'E-mail envoyé';

  @override
  String get resetEmailSentSubtitle =>
      'Veuillez vérifier votre boîte de réception et suivre les instructions pour réinitialiser votre mot de passe.';

  @override
  String get backToLogin => 'Retour à la connexion';

  @override
  String get checkingActiveTrips => 'Vérification des courses en cours...';

  @override
  String get goodMorning => 'Bonjour';

  @override
  String get goodAfternoon => 'Bon après-midi';

  @override
  String get goodEvening => 'Bonsoir';

  @override
  String get whereTo => 'Où allez-vous ?';

  @override
  String get professionalRidesAtYourService =>
      'Des chauffeurs professionnels à votre service';

  @override
  String get statAvailable => 'Disponible';

  @override
  String get statRated => 'Noté';

  @override
  String get statFast => 'Rapide';

  @override
  String get statService => 'Service';

  @override
  String get bookARide => 'COMMANDER UNE COURSE';

  @override
  String get tapToGetStarted => 'Appuyez pour commencer';

  @override
  String get quickActions => 'Accès rapides';

  @override
  String get hotels => 'Hôtels';

  @override
  String get findStays => 'Hébergements';

  @override
  String get restaurants => 'Restaurants';

  @override
  String get diningSpots => 'Bonnes tables';

  @override
  String get shopping => 'Shopping';

  @override
  String get mallsAndStores => 'Malls & boutiques';

  @override
  String get tourism => 'Tourisme';

  @override
  String get placesToSee => 'Lieux à découvrir';

  @override
  String comingSoon(String name) {
    return '$name sera bientôt disponible';
  }

  @override
  String get allRightsReservedVersion => 'Tous droits réservés • v1.0.0';

  @override
  String get guestUser => 'Invité';

  @override
  String get premiumMember => 'MEMBRE PREMIUM';

  @override
  String get tripHistoryUpper => 'MES COURSES';

  @override
  String get settingsUpper => 'PARAMÈTRES';

  @override
  String get signOutUpper => 'SE DÉCONNECTER';

  @override
  String get settings => 'Paramètres';

  @override
  String get accountInformation => 'Informations du compte';

  @override
  String emailLabel(String email) {
    return 'E-mail : $email';
  }

  @override
  String get notLoggedIn => 'Non connecté';

  @override
  String get notifications => 'Notifications';

  @override
  String get privacyPolicy => 'Politique de confidentialité';

  @override
  String get about => 'À propos';

  @override
  String get logout => 'Déconnexion';

  @override
  String get logoutConfirm => 'Voulez-vous vraiment vous déconnecter ?';

  @override
  String get cancel => 'Annuler';

  @override
  String get close => 'Fermer';

  @override
  String get aboutTarikNa => 'À propos de TarikNa';

  @override
  String get aboutDescription =>
      'TarikNa est votre application de transport rapide et fiable au Maroc.';

  @override
  String get privacyDescription =>
      'Cette application utilise votre position GPS uniquement pour vous mettre en relation avec des chauffeurs à proximité et assurer le suivi de vos courses. Vos données personnelles restent protégées et ne sont jamais partagées sans votre accord.';

  @override
  String get noConnectionBanner =>
      'Pas de connexion. Vérifiez votre accès Internet.';

  @override
  String get backOnlineBanner => 'Connexion rétablie';

  @override
  String get retryUpper => 'RÉESSAYER';

  @override
  String get hideUpper => 'MASQUER';

  @override
  String get noInternetConnection => 'Aucune connexion Internet';

  @override
  String get connectToInternetToUse =>
      'Connectez-vous à Internet pour continuer';

  @override
  String get setPickup => 'Point de départ';

  @override
  String get setDestination => 'Destination';

  @override
  String setStopNumber(int number) {
    return 'Arrêt $number';
  }

  @override
  String get confirmRide => 'Confirmer la course';

  @override
  String get moving => 'Déplacement...';

  @override
  String get searchOrDragPickup => 'Rechercher ou déplacer la carte (départ)';

  @override
  String get searchOrDragDestination => 'Rechercher ou choisir la destination';

  @override
  String get searchOrDragStop => 'Rechercher ou choisir l\'arrêt';

  @override
  String get useCurrentLocation => 'Ma position actuelle';

  @override
  String get gpsLocation => 'Position GPS';

  @override
  String get chooseOnMap => 'Choisir sur la carte';

  @override
  String get dragPinExactSpot => 'Placez le repère à l\'endroit exact';

  @override
  String get confirmPickupUpper => 'CONFIRMER LE DÉPART';

  @override
  String get confirmDestinationUpper => 'CONFIRMER LA DESTINATION';

  @override
  String get confirmStopUpper => 'CONFIRMER L\'ARRÊT';

  @override
  String get removeUpper => 'SUPPRIMER';

  @override
  String get pickup => 'Départ';

  @override
  String get destination => 'Destination';

  @override
  String stopNumber(int number) {
    return 'Arrêt $number';
  }

  @override
  String get addAStop => 'Ajouter un arrêt';

  @override
  String get addStop => 'Ajouter arrêt';

  @override
  String get selectRideClass => 'Choisir la catégorie';

  @override
  String get cashOnArrival => 'Paiement en espèces';

  @override
  String get requestRideUpper => 'COMMANDER LA COURSE';

  @override
  String get setPickupAndDestinationUpper => 'CHOISIR DÉPART & DESTINATION';

  @override
  String get noInternetRequestRide =>
      'Pas de connexion Internet. Connectez-vous pour commander une course.';

  @override
  String get creatingTrip => 'Création de la course...';

  @override
  String get tripError => 'Erreur de course';

  @override
  String failedToCreateTrip(String error) {
    return 'Impossible de créer la course : $error';
  }

  @override
  String get ok => 'OK';

  @override
  String get leaveBookingTitle => 'Quitter la réservation ?';

  @override
  String get leaveBookingSubtitle =>
      'Que souhaitez-vous faire avec les adresses sélectionnées ?';

  @override
  String get clearMapAndExit => 'Effacer la carte et quitter';

  @override
  String get keepLocationsAndExit => 'Garder les adresses et quitter';

  @override
  String get continueBooking => 'Continuer la réservation';

  @override
  String get carBike => 'Moto';

  @override
  String get carStandard => 'Standard';

  @override
  String get carFemale => 'Femmes';

  @override
  String get carXl => 'XL';

  @override
  String get carVip => 'VIP';

  @override
  String get badgeFast => 'Rapide';

  @override
  String get badgeWomen => 'Femmes';

  @override
  String get badgeVip => 'VIP';

  @override
  String get seatOne => '1 place';

  @override
  String get seatsFour => '4 places';

  @override
  String get seatsSix => '6 places';

  @override
  String get searchPickupTitle => 'Point de départ';

  @override
  String get searchPickupHint => 'Quartier, rue, café ou repère...';

  @override
  String get searchDestinationTitle => 'Destination';

  @override
  String get searchDestinationHint => 'Où allez-vous ?';

  @override
  String searchStopTitle(int number) {
    return 'Arrêt $number';
  }

  @override
  String get searchStopHint => 'Rechercher un arrêt...';

  @override
  String get recentPlacesHeader => 'LIEUX RÉCENTS';

  @override
  String get googleResultsHeader => 'RÉSULTATS GOOGLE';

  @override
  String get searchResultsHeader => 'RÉSULTATS DE RECHERCHE';

  @override
  String get noMatchingPlaces =>
      'Aucun lieu trouvé. Essayez de placer le repère sur la carte.';

  @override
  String get noMatchingDirectory => 'Aucun lieu trouvé dans l\'annuaire.';

  @override
  String get dailySearchLimitReached =>
      'Limite quotidienne de recherche atteinte. Utilisez vos lieux récents ou la carte.';

  @override
  String get dailyGoogleLimitHint =>
      'Limite quotidienne atteinte. Utilisez « Choisir sur la carte » pour placer le repère.';

  @override
  String searchWithGoogleFallback(int remaining) {
    return 'Introuvable ? Chercher sur Google ($remaining restantes aujourd\'hui)';
  }

  @override
  String get couldNotLoadCoords =>
      'Impossible de charger ce lieu. Essayez un autre ou placez le repère sur la carte.';

  @override
  String get tripHistory => 'Mes courses';

  @override
  String get tabActive => 'En cours';

  @override
  String get tabCompleted => 'Terminées';

  @override
  String get tabCancelled => 'Annulées';

  @override
  String get loadingTrips => 'Chargement des courses...';

  @override
  String get errorLoadingTrips => 'Erreur lors du chargement';

  @override
  String get noActiveTrips => 'Aucune course en cours';

  @override
  String get noActiveTripsDesc => 'Commandez une course pour commencer !';

  @override
  String get noCompletedTrips => 'Aucune course terminée';

  @override
  String get noCompletedTripsDesc =>
      'Votre historique de courses apparaîtra ici';

  @override
  String get noCancelledTrips => 'Aucune course annulée';

  @override
  String get noCancelledTripsDesc => 'C\'est une bonne nouvelle !';

  @override
  String get noTripsFound => 'Aucune course trouvée';

  @override
  String get unknownDate => 'Date inconnue';

  @override
  String get unknownPickup => 'Départ inconnu';

  @override
  String get unknownDestination => 'Destination inconnue';

  @override
  String get statusSearching => 'Recherche';

  @override
  String get statusAccepted => 'Acceptée';

  @override
  String get statusArriving => 'En approche';

  @override
  String get statusInProgress => 'En cours';

  @override
  String get statusCompleted => 'Terminée';

  @override
  String get statusCancelled => 'Annulée';

  @override
  String get trackingFindingDrivers => 'Recherche d\'un chauffeur';

  @override
  String get trackingDriverRequested => 'Demande envoyée';

  @override
  String get trackingDriverOnWay => 'Chauffeur en route';

  @override
  String get trackingDriverArrived => 'Chauffeur arrivé';

  @override
  String get trackingTripInProgress => 'Course en cours';

  @override
  String get trackingTripCompleted => 'Course terminée';

  @override
  String get trackingTripCancelled => 'Course annulée';

  @override
  String get trackingNoDrivers => 'Aucun chauffeur disponible';

  @override
  String get trackingTripStatus => 'Suivi de la course';

  @override
  String get loadingTripInfo => 'Chargement des détails de la course...';

  @override
  String get cancelTripTitle => 'Annuler la course ?';

  @override
  String get cancelTripRequestConfirm =>
      'Voulez-vous vraiment annuler votre demande de course ?';

  @override
  String get cancelTripFeeConfirm =>
      'Voulez-vous vraiment annuler cette course ? Des frais d\'annulation peuvent s\'appliquer.';

  @override
  String get yesCancel => 'Oui, annuler';

  @override
  String get keepTrip => 'Garder la course';

  @override
  String get no => 'Non';

  @override
  String get cannotCancelOffline =>
      'Impossible d\'annuler hors ligne. Vérifiez votre connexion.';

  @override
  String get cancellingTrip => 'Annulation en cours...';

  @override
  String get tripCancelledSuccess => 'Course annulée avec succès';

  @override
  String errorCancellingTrip(String error) {
    return 'Erreur lors de l\'annulation : $error';
  }

  @override
  String get driverArrivedBanner => 'Votre chauffeur est arrivé ! 🚗';

  @override
  String get driverInfoUnavailable => 'Informations du chauffeur indisponibles';

  @override
  String get driverConfirmedLoading =>
      'Chauffeur trouvé ! Chargement des détails...';

  @override
  String get driverDetailsNotFound => 'Détails du chauffeur introuvables';

  @override
  String get driverOnTheWayTitle => 'Votre chauffeur est en route !';

  @override
  String get driver => 'Chauffeur';

  @override
  String get yourDriver => 'Votre chauffeur';

  @override
  String get online => 'En ligne';

  @override
  String get vehicle => 'Véhicule';

  @override
  String get car => 'Voiture';

  @override
  String plateLabel(String plate) {
    return 'Matricule : $plate';
  }

  @override
  String etaLabel(String eta) {
    return 'Arrivée estimée : $eta';
  }

  @override
  String get etaShort => 'Arrivée';

  @override
  String get call => 'Appeler';

  @override
  String get driverPhoneUnavailable => 'Numéro du chauffeur indisponible';

  @override
  String get noDriversDialogBody =>
      'Aucun chauffeur disponible à proximité pour le moment. Voulez-vous réessayer ?';

  @override
  String get tryAgainUpper => 'RÉESSAYER';

  @override
  String get cancelUpper => 'ANNULER';

  @override
  String get findingYourDriver => 'Recherche de votre chauffeur';

  @override
  String get takingLongerThanUsual =>
      'Cela prend un peu plus de temps que prévu...';

  @override
  String get scanningNearbyDrivers => 'Recherche des chauffeurs à proximité';

  @override
  String get awaitingDriverConfirmation => 'En attente du chauffeur';

  @override
  String get requestSentWaiting =>
      'Votre demande a été envoyée. En attente de confirmation...';

  @override
  String get yourRideIsConfirmed => 'Votre course est confirmée';

  @override
  String get yourDriverHasArrived => 'Votre chauffeur est arrivé !';

  @override
  String get headToPickupPoint => 'Veuillez rejoindre votre point de départ';

  @override
  String get distance => 'Distance';

  @override
  String get time => 'Temps';

  @override
  String get duration => 'Durée';

  @override
  String get fare => 'Tarif';

  @override
  String get totalFare => 'Tarif total';

  @override
  String get rateYourTripUpper => 'ÉVALUER LA COURSE  ⭐';

  @override
  String get yourRatingPrefix => 'Votre note : ';

  @override
  String get backToHomeUpper => 'RETOUR À L\'ACCUEIL';

  @override
  String get backToHome => 'Retour à l\'accueil';

  @override
  String get noReasonProvided => 'Aucun motif précisé';

  @override
  String get youCancelledTrip => 'Vous avez annulé cette course';

  @override
  String get tripWasCancelled => 'La course a été annulée';

  @override
  String get requestNewRideUpper => 'COMMANDER UNE NOUVELLE COURSE';

  @override
  String get noDriversInAreaNow =>
      'Aucun chauffeur disponible dans votre zone pour le moment.';

  @override
  String get cancelRequestUpper => 'ANNULER LA DEMANDE';

  @override
  String get rateYourTripTitle => 'Évaluez votre course';

  @override
  String get howWasYourRide => 'Comment s\'est passée votre course ?';

  @override
  String get skip => 'Passer';

  @override
  String get submit => 'Envoyer';

  @override
  String get submittingRating => 'Envoi de votre note...';

  @override
  String get ratingSubmitted => 'Merci pour votre évaluation !';

  @override
  String get ratingTimeout => 'L\'envoi de la note a pris trop de temps';

  @override
  String get calculating => 'calcul en cours...';

  @override
  String tripsCount(int count) {
    return '$count courses';
  }

  @override
  String get timeLeft => 'Temps restant';

  @override
  String get cancelTripButton => 'Annuler la course';

  @override
  String get trackDriver => 'Suivre le chauffeur';

  @override
  String get trackingDriverActive => 'Suivi en direct';

  @override
  String awayFromPickup(String distance) {
    return 'À $distance';
  }

  @override
  String get arrivingSoon => '< 1 min';
}
