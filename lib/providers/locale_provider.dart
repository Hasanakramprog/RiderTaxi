import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Manages the active app locale (default: Moroccan French `fr`, with `en`
/// selectable) and syncs the preference to both SharedPreferences and the
/// rider's Firestore profile so Cloud Functions send localized notifications.
class LocaleProvider with ChangeNotifier {
  static const String _localePrefKey = 'tarikna_app_locale';
  static const Locale defaultLocale = Locale('fr');
  static const List<Locale> supportedLocales = [
    Locale('fr'),
    Locale('ar'),
    Locale('en'),
  ];

  Locale _locale = defaultLocale;
  bool _initialized = false;

  Locale get locale => _locale;
  String get languageCode => _locale.languageCode;
  bool get isFrench => _locale.languageCode == 'fr';
  bool get isArabic => _locale.languageCode == 'ar';
  bool get isEnglish => _locale.languageCode == 'en';
  bool get isInitialized => _initialized;

  LocaleProvider() {
    _loadSavedLocale();
  }

  Future<void> _loadSavedLocale() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(_localePrefKey);
      if (saved == 'en' || saved == 'fr' || saved == 'ar') {
        _locale = Locale(saved!);
      } else {
        _locale = defaultLocale;
      }
    } catch (_) {
      _locale = defaultLocale;
    } finally {
      _initialized = true;
      notifyListeners();
    }
  }

  Future<void> setLocale(Locale newLocale) async {
    if (!supportedLocales.any((l) => l.languageCode == newLocale.languageCode)) {
      return;
    }
    if (_locale.languageCode == newLocale.languageCode) return;

    _locale = Locale(newLocale.languageCode);
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_localePrefKey, _locale.languageCode);
    } catch (_) {}

    await syncLocaleToUserProfile();
  }

  Future<void> toggleLanguage() async {
    if (isFrench) {
      await setLocale(const Locale('ar'));
    } else if (isArabic) {
      await setLocale(const Locale('en'));
    } else {
      await setLocale(const Locale('fr'));
    }
  }

  /// Persists the active language to `users/{uid}.language` so Cloud Functions
  /// (`onTripStatusChanged`) deliver push notifications in the rider's language.
  Future<void> syncLocaleToUserProfile() async {
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) return;
      await FirebaseFirestore.instance.collection('users').doc(uid).set(
        {'language': _locale.languageCode},
        SetOptions(merge: true),
      );
    } catch (_) {
      // Non-fatal: offline or user doc not created yet
    }
  }
}
