// @license
// Copyright (c) inlavigo
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'package:app_shell_prototype/src/ui_tree/ui_text.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('pickText(value, languages)', () {
    final hello = text('Hello', de: 'Hallo');

    for (final (languages, expected) in [
      (['de', 'en'], 'Hallo'),
      (['fr', 'de'], 'Hallo'),
      (['fr'], 'Hello'),
      (<String>[], 'Hello'),
    ]) {
      test('returns $expected for $languages', () {
        expect(pickText(hello, languages), expected);
      });
    }

    test('returns names as they are and nothing for null', () {
      expect(pickText('South Terrace', ['de']), 'South Terrace');
      expect(pickText(7, ['de']), '7');
      expect(pickText(null, ['de']), '');
      expect(pickText(const {'fr': 'Salut'}, ['de']), '');
    });
  });

  group('fillText(template, valueOf)', () {
    test('replaces what is known and leaves the rest', () {
      final values = {'a': '1', 'b/c': '2'};
      expect(fillText('{a} {b/c} {d}', (name) => values[name]), '1 2 {d}');
    });
  });
}
