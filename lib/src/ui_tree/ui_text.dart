// @license
// Copyright (c) inlavigo
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'package:gg_json/gg_json.dart';

/// The language every text must have
const fallbackLanguage = 'en';

// .............................................................................
/// Creates a text in several languages. English is mandatory.
Json text(String en, {String? de, String? fr}) => {
  'en': en,
  'de': ?de,
  'fr': ?fr,
};

// .............................................................................
/// Returns [value] in the first of the [languages] it has.
///
/// - A map holds a translation per language. English is the last resort.
/// - A plain string is a name given by a user. It is the same in all
///   languages.
String pickText(Object? value, List<String> languages) {
  if (value is! Map) {
    return value?.toString() ?? '';
  }

  for (final language in [...languages, fallbackLanguage]) {
    final result = value[language];
    if (result is String) {
      return result;
    }
  }
  return '';
}

// .............................................................................
/// Replaces the placeholders `{name}` in [template] by what [valueOf]
/// returns. Placeholders it returns null for remain.
String fillText(String template, String? Function(String name) valueOf) =>
    template.replaceAllMapped(
      _placeholder,
      (match) => valueOf(match.group(1)!) ?? match.group(0)!,
    );

final _placeholder = RegExp(r'\{([\w/]+)\}');
