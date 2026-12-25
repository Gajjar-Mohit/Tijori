import 'package:material_ui/material_ui.dart';

/// Metadata for every language supported natively offline via ARB localization.
class SupportedLanguage {
  const SupportedLanguage({
    required this.code,
    required this.nativeName,
    required this.englishName,
  });

  final String code;
  final String nativeName;
  final String englishName;

  Locale get locale => Locale(code);
}

const List<SupportedLanguage> kSupportedLanguages = [
  SupportedLanguage(code: 'en', nativeName: 'English', englishName: 'English'),
  SupportedLanguage(code: 'hi', nativeName: 'हिन्दी', englishName: 'Hindi'),
  SupportedLanguage(code: 'gu', nativeName: 'ગુજરાતી', englishName: 'Gujarati'),
  SupportedLanguage(code: 'mr', nativeName: 'मराठी', englishName: 'Marathi'),
  SupportedLanguage(code: 'bn', nativeName: 'বাংলা', englishName: 'Bengali'),
  SupportedLanguage(code: 'ta', nativeName: 'தமிழ்', englishName: 'Tamil'),
  SupportedLanguage(code: 'te', nativeName: 'తెలుగు', englishName: 'Telugu'),
  SupportedLanguage(code: 'kn', nativeName: 'ಕನ್ನಡ', englishName: 'Kannada'),
  SupportedLanguage(code: 'ml', nativeName: 'മലയാളം', englishName: 'Malayalam'),
  SupportedLanguage(code: 'pa', nativeName: 'ਪੰਜਾਬੀ', englishName: 'Punjabi'),
  SupportedLanguage(code: 'or', nativeName: 'ଓଡ଼ିଆ', englishName: 'Odia'),
  SupportedLanguage(code: 'as', nativeName: 'অসমীয়া', englishName: 'Assamese'),
  SupportedLanguage(code: 'ur', nativeName: 'اردو', englishName: 'Urdu'),
];

const List<Locale> kSupportedLocales = [
  Locale('en'),
  Locale('hi'),
  Locale('gu'),
  Locale('mr'),
  Locale('bn'),
  Locale('ta'),
  Locale('te'),
  Locale('kn'),
  Locale('ml'),
  Locale('pa'),
  Locale('or'),
  Locale('as'),
  Locale('ur'),
];

SupportedLanguage languageForCode(String code) {
  return kSupportedLanguages.firstWhere(
    (l) => l.code == code,
    orElse: () => kSupportedLanguages.first,
  );
}
