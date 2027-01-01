import 'dart:io';

import 'package:esimnew/core/network/api_exception.dart';
import 'package:esimnew/data/country_catalog.dart';
import 'package:esimnew/data/region_catalog.dart';
import 'package:esimnew/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

final _codes = {for (final language in AppLanguage.values) language.code};

/// Every `{'en': ..., 'ru': ...}` map in [source], with its line number.
Iterable<(int, String)> _translationMaps(String source) sync* {
  for (final match in RegExp(r"\{\s*'(?:en|ru|tj|es|de|fr|ar)':").allMatches(source)) {
    var depth = 0;
    var end = match.start;
    String? quote;
    for (; end < source.length; end++) {
      final char = source[end];
      if (quote != null) {
        if (char == r'\') {
          end++;
        } else if (char == quote) {
          quote = null;
        }
        continue;
      }
      if (char == "'" || char == '"') quote = char;
      if (char == '{') depth++;
      if (char == '}' && --depth == 0) break;
    }
    yield (
      '\n'.allMatches(source.substring(0, match.start)).length + 1,
      source.substring(match.start, end + 1),
    );
  }
}

void main() {
  test('every text is translated into every language', () {
    for (final path in [
      'lib/l10n/app_localizations.dart',
      'lib/l10n/country_names.dart',
    ]) {
      final maps = _translationMaps(File(path).readAsStringSync()).toList();
      expect(maps, isNotEmpty);
      for (final (line, map) in maps) {
        final found = {
          for (final m in RegExp(r"'(\w\w)':\s*(?!'')").allMatches(map))
            m.group(1)!,
        };
        expect(
          _codes.difference(found),
          isEmpty,
          reason: 'Missing translation at $path:$line\n$map',
        );
      }
    }
  });

  test('every language of the picker is a supported locale', () {
    expect(
      {for (final l in AppLocalizations.supportedLocales) l.languageCode},
      _codes,
    );
    for (final language in AppLanguage.values) {
      expect(AppLocalizations.delegate.isSupported(language.locale), isTrue);
    }
  });

  test('catalog countries and regions have names', () {
    final l10n = AppLocalizations(AppLanguage.ru);
    for (final code in catalogCountryCodes) {
      final id = code.toLowerCase();
      expect(l10n.countryName(id), isNot(code), reason: code);
      expect(l10n.placeName(catalogCountryNames[id]!), l10n.countryName(id));
    }
    for (final region in regionalDestinations) {
      expect(l10n.regionName(region.id), isNot(region.id));
      expect(l10n.placeName(region.name), l10n.regionName(region.id));
    }
  });

  test('widgets have no hardcoded text', () {
    // Brands, and codes that are the same in every language.
    const allowed = {'USD', 'Apple Pay', 'f'};
    final literal = RegExp(
      r'''(?:\bText\(|\b(?:label|title|subtitle|hintText|labelText|helperText|tooltip|semanticLabel|message|text):)\s*(?:const )?(?:Text\(\s*)?(?:'([^'\n]*)'|"([^"\n]*)")''',
    );
    final problems = <String>[];
    for (final root in ['lib/features', 'lib/core/widgets']) {
      for (final file in Directory(root).listSync(recursive: true)) {
        if (file is! File || !file.path.endsWith('.dart')) continue;
        final source = file
            .readAsStringSync()
            // Only the fixed part of an interpolated text matters.
            .replaceAll(RegExp(r'\$\{[^\n{}]*\}'), '');
        for (final match in literal.allMatches(source)) {
          final text = match.group(1) ?? match.group(2)!;
          final words = text
              .replaceAll(RegExp(r'\$\w+'), '')
              .replaceAll('/GB', '');
          if (allowed.contains(text) || !words.contains(RegExp('[A-Za-z]'))) {
            continue;
          }
          final line =
              '\n'.allMatches(source.substring(0, match.start)).length + 1;
          problems.add('${file.path}:$line "$text"');
        }
      }
    }
    expect(problems, isEmpty, reason: 'Move these to AppLocalizations');
  });

  test('plural forms', () {
    final ru = AppLocalizations(AppLanguage.ru);
    expect(
      [1, 2, 5, 11, 21, 22, 30].map(ru.days),
      ['1 день', '2 дня', '5 дней', '11 дней', '21 день', '22 дня', '30 дней'],
    );
    final ar = AppLocalizations(AppLanguage.ar);
    expect(
      [1, 2, 7, 30].map(ar.days),
      ['يوم واحد', 'يومان', '7 أيام', '30 يومًا'],
    );
  });

  test('errors raised in the app are translated, server text is kept', () {
    final de = AppLocalizations(AppLanguage.de);
    expect(
      ApiException(
        'Unable to reach the server.',
        localized: (l10n) => l10n.errorNoConnection,
      ).messageFor(de),
      de.errorNoConnection,
    );
    expect(const ApiException('Ungültig').messageFor(de), 'Ungültig');
    expect(
      const ApiException('x', errors: {'email': ['Feld fehlt']}).messageFor(de),
      'Feld fehlt',
    );
    expect(const ApiException('').messageFor(de), de.somethingWentWrong);
  });
}
