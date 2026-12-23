// @license
// Copyright (c) inlavigo
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Keeps the rules of the app shell guide. When one of these tests fails, the
/// code has to change, or the guide.
void main() {
  /// What each folder of `lib/src` may use. A folder is a package to be, so
  /// the arrows must point in one direction.
  const allowed = {
    'ui_tree': <String>{},
    'search': {'ui_tree'},
    'workflow': {'ui_tree'},
    'undo': <String>{},
    'tree_supply': {'ui_tree'},
    'shell': {'ui_tree', 'workflow', 'undo'},
    'navigation': {'ui_tree', 'workflow', 'shell'},
    'supply': {'ui_tree', 'shell', 'tree_supply'},
    'automation': {'supply', 'tree_supply'},
    'app': {'ui_tree', 'shell', 'navigation', 'supply', 'tree_supply'},
    'widgets': {'ui_tree', 'search', 'shell', 'supply', 'app'},
  };

  /// These run without Flutter
  const pureDart = {
    'ui_tree',
    'search',
    'workflow',
    'undo',
    'tree_supply',
    'shell',
    'supply',
    'automation',
  };

  final files = Directory('lib/src')
      .listSync(recursive: true)
      .whereType<File>()
      .where((e) => e.path.endsWith('.dart'))
      .toList();

  String folderOf(String path) =>
      Uri.file(path).pathSegments.skipWhile((e) => e != 'src').elementAt(1);

  /// The files a file imports from this package, relative or by its name
  Iterable<String> importsOf(File file) => [
    for (final match in RegExp(
      "^import '([^':]+)'",
      multiLine: true,
    ).allMatches(file.readAsStringSync()))
      file.uri.resolve(match.group(1)!).toFilePath(),
    for (final match in RegExp(
      "^import 'package:app_shell_prototype/([^']+)'",
      multiLine: true,
    ).allMatches(file.readAsStringSync()))
      File('lib/${match.group(1)}').absolute.path,
  ];

  /// The app a file of the demo belongs to. Files directly in `apps` belong
  /// to none: they start the apps or are shared by them.
  String? appOf(String path) {
    final segments = Uri.file(path).pathSegments;
    final index = segments.indexOf('apps');
    return index >= 0 && segments.length - index > 2
        ? segments[index + 1]
        : null;
  }

  test('folders only use what they may use', () {
    final wrong = <String>[];
    for (final file in files) {
      // The demo apps and the files next to the folders are no packages to be
      final folder = folderOf(file.path);
      if (folder == 'apps' || folder.endsWith('.dart')) {
        continue;
      }
      expect(allowed, contains(folder), reason: 'A folder without rules');

      for (final import in importsOf(file)) {
        final other = folderOf(import);
        if (other != folder && !allowed[folder]!.contains(other)) {
          wrong.add('${file.path} uses $other');
        }
      }
    }
    expect(wrong, isEmpty);
  });

  test('the core runs without Flutter', () {
    final flutter = RegExp(
      r"'package:(flutter|flutter_web_plugins|gg_router|material_ui|"
      'shadcn_ui|shared_preferences|supply_chain_flutter)/',
    );
    final wrong = [
      for (final file in files)
        if (pureDart.contains(folderOf(file.path)) &&
            flutter.hasMatch(file.readAsStringSync()))
          file.path,
    ];
    expect(wrong, isEmpty);
  });

  test('apps do not know each other, unless one mounts the other', () {
    final wrong = <String>[];
    for (final file in files.where((e) => appOf(e.path) != null)) {
      final app = appOf(file.path)!;
      final ownCode = files
          .where((e) => appOf(e.path) == app)
          .map((e) => e.readAsStringSync())
          .join();

      for (final import in importsOf(file)) {
        final other = appOf(import);
        if (other == null || other == app) {
          continue;
        }

        final module = RegExp(r'class (\w+) extends AppModule')
            .firstMatch(File(import).readAsStringSync())
            ?.group(1);
        final isMounted =
            module != null &&
            RegExp('Mount\\(\\s*(const\\s+)?$module\\(').hasMatch(ownCode);
        if (!isMounted) {
          wrong.add('${file.path} uses ${Uri.file(import).pathSegments.last}');
        }
      }
    }
    expect(wrong, isEmpty);
  });

  /// Views are the widgets of the shell and the files of the apps that
  /// show their places
  final views = files.where(
    (e) => folderOf(e.path) == 'widgets' || e.path.endsWith('_views.dart'),
  );

  test('views have no state of their own', () {
    // The moisture meter shows what only flows. See the app shell guide.
    const allowed = {'planting_views.dart: _MoistureMeterState'};
    final states = RegExp(r'class (\w+) extends State<');
    final wrong = [
      for (final file in views.where((e) => appOf(e.path) != null))
        for (final match in states.allMatches(file.readAsStringSync()))
          '${file.uri.pathSegments.last}: ${match.group(1)}',
    ].where((e) => !allowed.contains(e));
    expect(wrong, isEmpty);
  });

  test('views have no texts of their own', () {
    // A word in a Text widget, a call of text(), or a map of languages.
    // Placeholders and what comes from the tree are fine.
    final ownText = RegExp(
      r'''\bText\(\s*['"][^'"$]*[A-Za-z]{2}|(?<![.\w])text\(\s*['"]|['"]en['"]\s*:''',
    );
    final wrong = [
      for (final file in views)
        if (ownText.hasMatch(file.readAsStringSync())) file.path,
    ];
    expect(wrong, isEmpty);
  });
}
