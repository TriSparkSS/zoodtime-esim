import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

const _materialLocales = {'ru', 'en', 'es', 'de', 'fr', 'ar'};

Locale _fallbackLocale(Locale locale) {
  final code = locale.languageCode == 'tj' ? 'ru' : locale.languageCode;
  final resolved = _materialLocales.contains(code) ? code : 'en';
  return Locale(resolved);
}

/// Material/Cupertino don't ship Tajik — fall back to Russian for system UI.
class FallbackMaterialLocalizationsDelegate
    extends LocalizationsDelegate<MaterialLocalizations> {
  const FallbackMaterialLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<MaterialLocalizations> load(Locale locale) {
    return GlobalMaterialLocalizations.delegate.load(_fallbackLocale(locale));
  }

  @override
  bool shouldReload(covariant LocalizationsDelegate old) => false;
}

class FallbackCupertinoLocalizationsDelegate
    extends LocalizationsDelegate<CupertinoLocalizations> {
  const FallbackCupertinoLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<CupertinoLocalizations> load(Locale locale) {
    return GlobalCupertinoLocalizations.delegate.load(_fallbackLocale(locale));
  }

  @override
  bool shouldReload(covariant LocalizationsDelegate old) => false;
}

class FallbackWidgetsLocalizationsDelegate
    extends LocalizationsDelegate<WidgetsLocalizations> {
  const FallbackWidgetsLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<WidgetsLocalizations> load(Locale locale) {
    // Use global delegate so Arabic gets RTL correctly.
    return GlobalWidgetsLocalizations.delegate.load(_fallbackLocale(locale));
  }

  @override
  bool shouldReload(covariant LocalizationsDelegate old) => false;
}
