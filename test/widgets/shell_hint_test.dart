// @license
// Copyright (c) inlavigo
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'package:app_shell_prototype/src/widgets/shell_hint.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late ShellHints hints;

  /// A screen of 400 x 300 with a small widget on it and the layer over it
  Future<Rect> showHintAt(WidgetTester tester, Offset position) async {
    tester.view
      ..physicalSize = const Size(400, 300)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final target = GlobalKey();
    hints = ShellHints();
    addTearDown(hints.dispose);

    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Stack(
          children: [
            Positioned(
              left: position.dx,
              top: position.dy,
              child: SizedBox(key: target, width: 40, height: 30),
            ),
            Positioned.fill(child: ShellHintLayer(hints: hints)),
          ],
        ),
      ),
    );

    hints.toggle(
      ShellHint(text: 'A hint with some words', target: target.currentContext!),
    );
    await tester.pump();
    return tester.getRect(find.byKey(target));
  }

  Rect arrowOf(WidgetTester tester) =>
      tester.getRect(find.byKey(ShellHintLayer.arrowKey));

  Rect textOf(WidgetTester tester) =>
      tester.getRect(find.text('A hint with some words'));

  group('ShellHintLayer', () {
    testWidgets('puts the bubble below a widget in the upper half', (
      tester,
    ) async {
      final target = await showHintAt(tester, const Offset(180, 20));
      expect(arrowOf(tester).top, target.bottom);
      expect(arrowOf(tester).center.dx, target.center.dx);
      expect(textOf(tester).top, greaterThan(arrowOf(tester).bottom));
    });

    testWidgets('puts the bubble above a widget in the lower half', (
      tester,
    ) async {
      final target = await showHintAt(tester, const Offset(180, 250));
      expect(arrowOf(tester).bottom, target.top);
      expect(arrowOf(tester).center.dx, target.center.dx);
      expect(textOf(tester).bottom, lessThan(arrowOf(tester).top));
    });

    testWidgets('keeps the bubble on the screen and the arrow at the widget', (
      tester,
    ) async {
      final target = await showHintAt(tester, const Offset(355, 20));
      expect(arrowOf(tester).center.dx, target.center.dx);
      expect(textOf(tester).right, lessThan(400 - 8));
    });

    testWidgets('closes with a tap beside the widget, but not on it', (
      tester,
    ) async {
      final target = await showHintAt(tester, const Offset(180, 20));
      await tester.tapAt(target.center);
      await tester.pump();
      expect(hints.hint, isNotNull);

      await tester.tapAt(const Offset(20, 280));
      await tester.pump();
      expect(hints.hint, isNull);
      expect(find.byKey(ShellHintLayer.arrowKey), findsNothing);
    });
  });

  group('ShellHints', () {
    testWidgets('shows one hint at a time and closes it on demand', (
      tester,
    ) async {
      await showHintAt(tester, const Offset(180, 20));
      final target = hints.hint!.target;

      // The widget that shows a hint takes it away with the next one
      hints.toggle(ShellHint(text: 'Again', target: target));
      expect(hints.hint, isNull);
      expect(hints.closeTopmost(), isFalse);

      hints.toggle(ShellHint(text: 'Again', target: target));
      expect(hints.closeTopmost(), isTrue);
      expect(hints.hint, isNull);
    });
  });
}
