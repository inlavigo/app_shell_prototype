// @license
// Copyright (c) inlavigo
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:gg_json/gg_json.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../ui_tree/ui_node.dart';
import 'controls.dart';
import 'place_page.dart';
import 'shell_header.dart';
import 'shell_icons.dart';
import 'shell_hint.dart';
import 'shell_scope.dart';
import 'shell_theme.dart';

// #############################################################################
/// The whole screen: corner buttons, header, content and footer.
///
/// It knows no place and no app. It shows what the scope `shell` of the
/// supply chain says.
class ShellScreen extends StatefulWidget {
  /// Constructor
  const ShellScreen({super.key});

  @override
  State<ShellScreen> createState() => _ShellScreenState();
}

// #############################################################################
class _ShellScreenState extends State<ShellScreen> {
  // ...........................................................................
  /// Takes away what lies on top: a hint first, then what the shell knows
  void _escape() {
    if (!context.hints.closeTopmost()) {
      context.runtime.shell.escape();
    }
  }

  // ...........................................................................
  /// The escape key is an intent like in every Flutter app. So a text field
  /// or a popover that has the focus gets it first, and it is handled once.
  @override
  Widget build(BuildContext context) => Shortcuts(
    shortcuts: const {
      SingleActivator(LogicalKeyboardKey.escape): DismissIntent(),
    },
    child: Actions(
      actions: {
        DismissIntent: CallbackAction<DismissIntent>(
          onInvoke: (_) => _escape(),
        ),
      },
      child: FocusScope(autofocus: true, child: _buildScreen(context)),
    ),
  );

  // ...........................................................................
  Widget _buildScreen(BuildContext context) {
    final edge = EdgeInsets.symmetric(horizontal: edgeOf(context));

    // The keyboard of a phone covers the lower half of the screen. The pages
    // get what is left, so that a text field can scroll into view.
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;

    return ColoredBox(
      color: ShellColors.background,
      child: Stack(
        children: [
          Padding(
            padding: EdgeInsets.only(bottom: keyboard),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const ShellHeader(),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 68),
                  child: ShellLine(color: ShellColors.line),
                ),
                Expanded(
                  child: Padding(padding: edge, child: const _Content()),
                ),
                if (keyboard == 0) ...[
                  Padding(
                    padding: edge,
                    child: const ShellLine(color: ShellColors.line),
                  ),
                  Padding(padding: edge, child: const _Footer()),
                ],
              ],
            ),
          ),
          const Positioned(
            top: 0,
            left: 0,
            child: ShellEar(slot: UiSlot.navLeft),
          ),
          const Positioned(
            top: 0,
            right: 0,
            child: ShellEar(slot: UiSlot.navRight, isRight: true),
          ),
          Positioned.fill(child: ShellHintLayer(hints: context.hints)),
          const Positioned.fill(child: _Prompt()),
        ],
      ),
    );
  }

  // ...........................................................................
  /// The space at the left and right. It keeps the content away from the
  /// camera of a phone, at both sides alike.
  static double edgeOf(BuildContext context) {
    final padding = MediaQuery.paddingOf(context);
    return [16.0, padding.left, padding.right].reduce(math.max);
  }
}

// #############################################################################
/// The pages: the main region, the overlays over it, and what was found
class _Content extends StatelessWidget {
  const _Content();

  // ...........................................................................
  @override
  Widget build(BuildContext context) {
    final route = context.runtime.route;
    return Stack(
      fit: StackFit.expand,
      children: [
        ShellNodeBuilder<Object?>(
          path: 'navigation/positions',
          builder: (context, positions) => _Covered(
            isCovered: route.regions.any(
              (e) =>
                  UiNode(e.tree).isOverlay &&
                  (positions! as Map).containsKey(e.regionName),
            ),
            child: ShellOutlet(node: route),
          ),
        ),
        for (final region in route.regions)
          if (UiNode(region.tree).isOverlay)
            ShellOutlet(key: ValueKey(region.regionName), node: region),
        const _SearchResults(),
      ],
    );
  }
}

// #############################################################################
/// Takes what lies below an overlay out of use. It remains visible while the
/// overlay moves, but is neither read out nor reached by the keyboard.
class _Covered extends StatelessWidget {
  const _Covered({required this.isCovered, required this.child});

  final bool isCovered;
  final Widget child;

  // ...........................................................................
  @override
  Widget build(BuildContext context) => IgnorePointer(
    ignoring: isCovered,
    child: ExcludeSemantics(
      excluding: isCovered,
      child: ExcludeFocus(excluding: isCovered, child: child),
    ),
  );
}

// #############################################################################
/// What was found, if the place renting the search has it shown by the shell
class _SearchResults extends StatelessWidget {
  const _SearchResults();

  // ...........................................................................
  @override
  Widget build(BuildContext context) => ShellNodeBuilder<Object?>(
    path: 'slots/search',
    builder: (context, search) {
      if (search is! Json || search['isOpen'] != true) {
        return const SizedBox();
      }

      final runtime = context.runtime;
      final results = runtime.searches[search['tenant']]?.results;
      final place = runtime.tree.childByPathOrNull(search['place'] as String);
      if (results == null || place == null) {
        return const SizedBox();
      }

      return StreamBuilder<String>(
        stream: runtime.query.stream,
        builder: (context, _) => runtime.query.value.trim().isEmpty
            ? const SizedBox()
            // What the hits cover must not be read out either
            : BlockSemantics(
                child: ColoredBox(
                  color: ShellColors.background,
                  child: results(context, place, runtime.query.value),
                ),
              ),
      );
    },
  );
}

// #############################################################################
/// The help text of the place or of the element the user has touched
class _Footer extends StatelessWidget {
  const _Footer();

  // ...........................................................................
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 53,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Expanded(child: _Help()),
          ShellNodeBuilder<List<Json>>(
            path: 'log',
            builder: (context, log) =>
                _OutsideSign(lastCommand: log.lastOrNull),
          ),
        ],
      ),
    ),
  );
}

// #############################################################################
class _Help extends StatelessWidget {
  const _Help();

  // ...........................................................................
  @override
  Widget build(BuildContext context) => ShellNodeBuilder<Object?>(
    path: 'slots/help',
    builder: (context, help) => AnimatedSwitcher(
      duration: const Duration(milliseconds: 160),
      layoutBuilder: (current, previous) => Stack(
        alignment: Alignment.topLeft,
        children: [...previous, ?current],
      ),
      child: help is Json
          ? Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: help['label'] as String,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  TextSpan(text: ' · ${help['text']}'),
                ],
              ),
              key: ValueKey(help['path']),
              style: ShellTexts.small.copyWith(fontSize: 11.5),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            )
          : const SizedBox(),
    ),
  );
}

// #############################################################################
/// Shows for a moment that somebody controls the app from outside
class _OutsideSign extends StatefulWidget {
  const _OutsideSign({required this.lastCommand});

  final Json? lastCommand;

  @override
  State<_OutsideSign> createState() => _OutsideSignState();
}

class _OutsideSignState extends State<_OutsideSign> {
  Timer? _timer;

  // ...........................................................................
  @override
  void didUpdateWidget(_OutsideSign oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(widget.lastCommand, oldWidget.lastCommand)) {
      _timer?.cancel();
      _timer = Timer(const Duration(seconds: 2), () {
        setState(() => _timer = null);
      });
    }
  }

  // ...........................................................................
  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  // ...........................................................................
  @override
  Widget build(BuildContext context) => AnimatedOpacity(
    duration: const Duration(milliseconds: 200),
    opacity: _timer == null ? 0 : 1,
    child: const ShellIcon('bot', size: 18, color: ShellColors.accent),
  );
}

// #############################################################################
/// A question that has to be answered before something is destroyed
class _Prompt extends StatelessWidget {
  const _Prompt();

  // ...........................................................................
  @override
  Widget build(BuildContext context) => ShellNodeBuilder<Object?>(
    path: 'prompt',
    builder: (context, prompt) {
      if (prompt is! Json) {
        return const SizedBox();
      }

      final shell = context.runtime.shell;

      // The question covers everything, also for a screen reader
      return BlockSemantics(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => shell.run('prompt.no'),
          child: ColoredBox(
            color: const Color(0x99000000),
            child: Center(child: _buildCard(context, prompt)),
          ),
        ),
      );
    },
  );

  // ...........................................................................
  Widget _buildCard(BuildContext context, Json prompt) {
    final shell = context.runtime.shell;

    // A tap on the card itself is no answer
    return GestureDetector(
      onTap: () {},
      child: Container(
        width: 320,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: ShellColors.card,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: ShellColors.border),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(prompt['question'] as String, style: ShellTexts.question),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                ShadButton.secondary(
                  onPressed: () => shell.run('prompt.no'),
                  child: Text(context.text(shell.actions['prompt.no']!.label)),
                ),
                const SizedBox(width: 8),
                ShadButton.destructive(
                  onPressed: () => shell.run('prompt.yes'),
                  child: Text(context.text(shell.actions['prompt.yes']!.label)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
