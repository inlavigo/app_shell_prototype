// @license
// Copyright (c) inlavigo
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:gg_json/gg_json.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../shell/shell_texts.dart';
import 'shell_hint.dart';
import 'shell_icons.dart';
import 'shell_scope.dart';
import 'shell_theme.dart';

// #############################################################################
/// The header: icon, title and subtitle or the search field, and the toolbar
class ShellHeader extends StatelessWidget {
  /// Constructor
  const ShellHeader({super.key});

  /// The height of the header without the line below
  static const height = 49.0;

  // ...........................................................................
  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    child: Padding(
      padding: const EdgeInsets.only(left: 68, right: 80),
      child: Row(
        children: [
          ShellNodeBuilder<Object?>(
            path: 'slots/icon',
            builder: (context, icon) => icon == null
                ? const SizedBox()
                : Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: ShellIcon(
                      icon as String,
                      size: 22,
                      color: ShellColors.accent,
                    ),
                  ),
          ),
          Expanded(
            child: ShellNodeBuilder<Object?>(
              path: 'slots/search',
              builder: (context, search) {
                final isOpen = search is Json && search['isOpen'] == true;
                return isOpen
                    ? _SearchField(hint: search['hint'] as String)
                    : const _Titles();
              },
            ),
          ),
          const _Toolbar(path: 'slots/toolbar'),
          const _Toolbar(path: 'slots/toolbarGlobal', isGlobal: true),
        ],
      ),
    ),
  );
}

// #############################################################################
class _Titles extends StatelessWidget {
  const _Titles();

  @override
  Widget build(BuildContext context) => Column(
    mainAxisAlignment: MainAxisAlignment.center,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      ShellNodeBuilder<Object?>(
        path: 'slots/title',
        builder: (context, title) => Text(
          title as String? ?? '',
          style: ShellTexts.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      ShellNodeBuilder<Object?>(
        path: 'slots/subtitle',
        builder: (context, subtitle) =>
            subtitle is Json ? _Subtitle(subtitle: subtitle) : const SizedBox(),
      ),
    ],
  );
}

// #############################################################################
/// The subtitle, with a dot for each step when it is the one of a workflow
class _Subtitle extends StatelessWidget {
  const _Subtitle({required this.subtitle});

  final Json subtitle;

  // ...........................................................................
  @override
  Widget build(BuildContext context) {
    final steps = (subtitle['steps'] as List?)?.cast<Json>() ?? const [];
    return Row(
      children: [
        for (final step in steps) _Dot(step: step, key: ValueKey(step['path'])),
        if (steps.isNotEmpty) const SizedBox(width: 3),
        Flexible(
          child: Text(
            subtitle['text'] as String,
            style: ShellTexts.small,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

// #############################################################################
/// A step of a workflow. A tap opens it, if the user has been there before.
class _Dot extends StatelessWidget {
  const _Dot({super.key, required this.step});

  final Json step;

  // ...........................................................................
  @override
  Widget build(BuildContext context) {
    final status = step['status'] as String;
    final color = switch (status) {
      'current' => ShellColors.text,
      'done' => ShellColors.done,
      'problem' => ShellColors.danger,
      _ => ShellColors.pending,
    };
    final canOpen = status == 'done' || status == 'problem';

    return Semantics(
      label: '${step['label']}, ${context.text(ShellText.stepStatus[status])}',
      button: canOpen,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: canOpen
            ? () => context.runtime.shell.navigate(step['path'] as String)
            : null,
        // The dot is small, what can be tapped is not
        child: SizedBox(
          width: 16,
          height: 24,
          child: Align(
            alignment: Alignment.centerLeft,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 9,
              height: 9,
              decoration: BoxDecoration(shape: BoxShape.circle, color: color),
            ),
          ),
        ),
      ),
    );
  }
}

// #############################################################################
/// The search field. What is typed belongs to the place renting the search.
class _SearchField extends StatefulWidget {
  const _SearchField({required this.hint});

  final String hint;

  @override
  State<_SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<_SearchField> {
  TextEditingController? _controller;
  StreamSubscription<String>? _query;

  // ...........................................................................
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final query = context.runtime.query;
    _controller ??= TextEditingController(text: query.value);

    // The text may also come from a link or from outside
    _query ??= query.stream.listen((text) {
      if (_controller!.text != text) {
        _controller!.text = text;
      }
    });
  }

  // ...........................................................................
  @override
  void dispose() {
    _query?.cancel();
    _controller?.dispose();
    super.dispose();
  }

  // ...........................................................................
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(right: 12),
    child: ShadInput(
      controller: _controller,
      autofocus: true,
      placeholder: Text(widget.hint),
      onChanged: (text) => context.runtime.query.value = text,
      leading: const ShellIcon('search', size: 16, color: ShellColors.muted),
    ),
  );
}

// #############################################################################
/// A section of the toolbar
class _Toolbar extends StatelessWidget {
  const _Toolbar({required this.path, this.isGlobal = false});

  final String path;
  final bool isGlobal;

  // ...........................................................................
  @override
  Widget build(BuildContext context) => ShellNodeBuilder<Object?>(
    path: path,
    builder: (context, actions) {
      final buttons = (actions as List?)?.cast<Json>() ?? const [];
      return Row(
        children: [
          if (isGlobal && buttons.isNotEmpty)
            Container(
              width: 1,
              height: 24,
              margin: const EdgeInsets.only(left: 2, right: 8),
              color: ShellColors.line,
            ),
          for (final button in buttons)
            _ToolbarButton(button, key: ValueKey(button['action'])),
        ],
      );
    },
  );
}

// #############################################################################
class _ToolbarButton extends StatelessWidget {
  const _ToolbarButton(this.action, {super.key});

  final Json action;

  // ...........................................................................
  @override
  Widget build(BuildContext context) {
    final isEnabled = action['isEnabled'] == true;
    final isActive = action['isActive'] == true;

    return ShellActionTarget(
      action: action,
      child: Container(
        width: 28,
        height: 28,
        margin: const EdgeInsets.only(right: 6),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isActive ? ShellColors.accent : ShellColors.card,
          borderRadius: BorderRadius.circular(7),
          border: Border.all(color: ShellColors.border),
        ),
        child: Opacity(
          opacity: isEnabled ? 1 : 0.3,
          child: ShellIcon(
            action['icon'] as String,
            size: 16,
            color: isActive ? ShellColors.background : ShellColors.text,
          ),
        ),
      ),
    );
  }
}

// #############################################################################
/// Runs an action when it is tapped. When the action is not possible right
/// now, it says why.
class ShellActionTarget extends StatefulWidget {
  /// Constructor
  /// - [action] The action as the shell describes it
  /// - [hintInset] How much of the widget is empty at its edges. The reason
  ///   points at what is left.
  const ShellActionTarget({
    super.key,
    required this.action,
    required this.child,
    this.hintInset = EdgeInsets.zero,
  });

  /// The action as the shell describes it
  final Json action;

  /// How much of the widget is empty at its edges
  final EdgeInsets hintInset;

  /// What is shown
  final Widget child;

  @override
  State<ShellActionTarget> createState() => _ShellActionTargetState();
}

class _ShellActionTargetState extends State<ShellActionTarget> {
  ShellHints? _hints;

  // ...........................................................................
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _hints = context.hints;
  }

  // ...........................................................................
  @override
  void didUpdateWidget(ShellActionTarget oldWidget) {
    super.didUpdateWidget(oldWidget);

    // A reason that does not hold anymore must not stay
    if (widget.action['reason'] != oldWidget.action['reason']) {
      _closeReason();
    }
  }

  // ...........................................................................
  @override
  void dispose() {
    _closeReason();
    super.dispose();
  }

  // ...........................................................................
  /// Listeners must not be told while widgets are being built or removed
  void _closeReason() {
    final hints = _hints;
    final target = context;
    if (identical(hints?.hint?.target, target)) {
      scheduleMicrotask(() => hints?.close(of: target));
    }
  }

  // ...........................................................................
  void _run() {
    final shell = context.runtime.shell;
    final place = shell.tree.childByPathOrNull(
      widget.action['place'] as String,
    );
    if (widget.action['isEnabled'] == true) {
      shell.run(widget.action['action'] as String, place: place);
    } else {
      _hints?.toggle(
        ShellHint(
          text: widget.action['reason'] as String? ?? '',
          target: context,
          inset: widget.hintInset,
        ),
      );
    }
  }

  // ...........................................................................
  @override
  Widget build(BuildContext context) => Semantics(
    label: widget.action['label'] as String,
    button: true,
    enabled: widget.action['isEnabled'] == true,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _run,
      child: widget.child,
    ),
  );
}

// #############################################################################
/// A corner button in the shape of an ear
class ShellEar extends StatelessWidget {
  /// Constructor
  /// - [slot] `navLeft` or `navRight`
  const ShellEar({super.key, required this.slot, this.isRight = false});

  /// The slot of the button
  final String slot;

  /// Is it the one at the right?
  final bool isRight;

  /// The size of the button
  static const size = Size(72, 66);

  // ...........................................................................
  @override
  Widget build(BuildContext context) => ShellNodeBuilder<Object?>(
    path: 'slots/$slot',
    builder: (context, button) => AnimatedSwitcher(
      duration: const Duration(milliseconds: 180),
      child: button is Json
          ? _buildButton(button)
          : const SizedBox.shrink(key: ValueKey('empty')),
    ),
  );

  // ...........................................................................
  Widget _buildButton(Json button) => SizedBox.fromSize(
    size: size,
    child: ShellActionTarget(
      action: button,
      // The ear is cut out at its lower inner corner
      hintInset: EdgeInsets.only(
        bottom: 16,
        left: isRight ? 16 : 0,
        right: isRight ? 0 : 16,
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: Transform.flip(
              flipX: isRight,
              child: const CustomPaint(painter: _EarPainter()),
            ),
          ),
          Positioned(
            top: 13,
            left: isRight ? null : 17,
            right: isRight ? 17 : null,
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 180),
              opacity: button['isEnabled'] == true ? 1 : 0.25,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 180),
                child: ShellIcon(
                  button['icon'] as String,
                  key: ValueKey(button['icon']),
                  size: 23,
                  color: ShellColors.background,
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

// #############################################################################
/// Draws the ear at the left
class _EarPainter extends CustomPainter {
  const _EarPainter();

  // ...........................................................................
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(72, 0)
      ..cubicTo(61, 0, 56, 5, 56, 16)
      ..lineTo(56, 30)
      ..cubicTo(56, 42, 48, 50, 36, 50)
      ..lineTo(16, 50)
      ..cubicTo(5, 50, 0, 55, 0, 66)
      ..close();
    canvas.drawPath(path, Paint()..color = ShellColors.ear);
  }

  @override
  bool shouldRepaint(_EarPainter oldDelegate) => false;
}
