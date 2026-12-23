// @license
// Copyright (c) inlavigo
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'package:flutter/widgets.dart';
import 'package:gg_json/gg_json.dart';
import 'package:gg_tree/gg_tree.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../shell/shell_reader.dart';
import '../shell/shell_texts.dart';
import '../ui_tree/ui_node.dart';
import '../ui_tree/ui_text.dart';
import '../ui_tree/ui_value.dart';
import 'help_target.dart';
import 'shell_header.dart';
import 'shell_icons.dart';
import 'shell_scope.dart';
import 'shell_theme.dart';

// #############################################################################
/// The controls of a place, one below the other on a card.
///
/// Which ones there are, what they are called and what they accept comes from
/// the UI tree. A place only decides where they are.
class ElementList extends StatelessWidget {
  /// Constructor
  /// - [place] The place whose elements are shown
  /// - [only] The keys of the elements to be shown. By default all.
  const ElementList({super.key, required this.place, this.only});

  /// The place whose elements are shown
  final Tree<Json> place;

  /// The keys of the elements to be shown
  final Set<String>? only;

  // ...........................................................................
  @override
  Widget build(BuildContext context) => TreeBuilder<int>(
    read: () => Object.hashAll(_elements),
    builder: (context, _) => ShellCard(
      children: [
        for (final element in _elements)
          ElementControl(element, key: ValueKey(element.path)),
      ],
    ),
  );

  // ...........................................................................
  Iterable<Tree<Json>> get _elements =>
      ShellReader.elementsOf(place).where((e) => only?.contains(e.key) ?? true);
}

// #############################################################################
/// Rows on a card, divided by lines
class ShellCard extends StatelessWidget {
  /// Constructor
  const ShellCard({super.key, required this.children});

  /// The rows
  final List<Widget> children;

  // ...........................................................................
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: ShellColors.card,
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: ShellColors.border),
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, child) in children.indexed) ...[
          if (index > 0) const ShellLine(),
          child,
        ],
      ],
    ),
  );
}

// #############################################################################
/// A thin line
class ShellLine extends StatelessWidget {
  /// Constructor
  const ShellLine({super.key, this.color = ShellColors.border});

  /// The color of the line
  final Color color;

  @override
  Widget build(BuildContext context) =>
      SizedBox(height: 1, child: ColoredBox(color: color));
}

// #############################################################################
/// A control that is completely described by its element in the UI tree
class ElementControl extends StatelessWidget {
  /// Constructor
  const ElementControl(this.element, {super.key});

  /// The element
  final Tree<Json> element;

  // ...........................................................................
  @override
  Widget build(BuildContext context) {
    final value = UiValue(element);

    return HelpTarget(
      node: element,
      child: TreeBuilder<(Object?, Tree<Json>?, bool)>(
        read: () => (value.value, value.inheritedFrom, value.isOwn),
        builder: (context, _) => switch (value.control) {
          'toggle' => _Row(value: value, control: _Toggle(value)),
          'choice' => _ChoiceRow(value),
          'number' => _Row(value: value, control: _Number(value)),
          'text' => _Row(value: value, control: _TextField(value)),
          'trigger' => _Trigger(element),
          _ => _Row(value: value, control: const SizedBox()),
        },
      ),
    );
  }
}

// #############################################################################
/// The name of a control, where its value comes from, and the control
class _Row extends StatelessWidget {
  const _Row({required this.value, required this.control});

  final UiValue value;
  final Widget control;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    child: Row(
      children: [
        Expanded(flex: 2, child: _Label(value)),
        const SizedBox(width: 12),
        // Long options become smaller instead of being cut off
        Expanded(
          flex: 3,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: control,
          ),
        ),
      ],
    ),
  );
}

// #############################################################################
class _Label extends StatelessWidget {
  const _Label(this.value);

  final UiValue value;

  @override
  Widget build(BuildContext context) {
    final inheritedFrom = value.inheritedFrom;
    final owner = value.owner;
    final overrides =
        value.isOwn &&
        owner?.parent?.getOrNull<Object>('#${UiKey.values}/${value.path}') !=
            null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          context.text(UiNode(value.element).label),
          style: ShellTexts.row,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        if (inheritedFrom != null)
          Text(
            fillText(
              context.text(ShellText.inheritedFrom),
              (_) => context.text(UiNode(inheritedFrom).label),
            ),
            style: ShellTexts.small,
          ),
        if (overrides)
          Semantics(
            button: true,
            child: GestureDetector(
              onTap: () => context.runtime.shell.setValue(value.element, null),
              child: Text(
                context.text(ShellText.ownValue),
                style: ShellTexts.small.copyWith(color: ShellColors.accent),
              ),
            ),
          ),
      ],
    );
  }
}

// #############################################################################
class _Toggle extends StatelessWidget {
  const _Toggle(this.value);

  final UiValue value;

  @override
  Widget build(BuildContext context) => ShadSwitch(
    value: value.value == true,
    onChanged: (isOn) => context.runtime.shell.setValue(value.element, isOn),
  );
}

// #############################################################################
/// A choice. How it is shown depends on its options.
class _ChoiceRow extends StatelessWidget {
  const _ChoiceRow(this.value);

  final UiValue value;

  // ...........................................................................
  @override
  Widget build(BuildContext context) {
    final options = value.options;

    return switch (value.element.data['style']) {
      'list' => Column(
        children: [
          for (final (index, option) in options.indexed) ...[
            if (index > 0) const ShellLine(),
            _listOption(context, option),
          ],
        ],
      ),
      'grid' => Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Label(value),
            const SizedBox(height: 6),
            _grid(context, options),
          ],
        ),
      ),
      _ => _Row(value: value, control: _segments(context, options)),
    };
  }

  // ...........................................................................
  bool _isChosen(Json option) => option['value'] == value.value;

  String _textOf(BuildContext context, Json option) =>
      context.text(option['label'] ?? option['value']);

  void _choose(BuildContext context, Json option) =>
      context.runtime.shell.setValue(value.element, option['value']);

  // ...........................................................................
  /// An option that can be tapped. A screen reader hears that it is one of
  /// several and whether it is the chosen one.
  Widget _option(BuildContext context, Json option, {required Widget child}) =>
      Semantics(
        button: true,
        inMutuallyExclusiveGroup: true,
        selected: _isChosen(option),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => _choose(context, option),
          child: child,
        ),
      );

  // ...........................................................................
  Widget _listOption(BuildContext context, Json option) => _option(
    context,
    option,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          Container(
            width: 16,
            height: 16,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                width: _isChosen(option) ? 5 : 1.5,
                color: _isChosen(option)
                    ? ShellColors.accent
                    : ShellColors.pending,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(_textOf(context, option), style: ShellTexts.row),
          ),
        ],
      ),
    ),
  );

  // ...........................................................................
  Widget _grid(BuildContext context, List<Json> options) => LayoutBuilder(
    builder: (context, constraints) {
      const perRow = 8;
      const gap = 4.0;
      final width = (constraints.maxWidth - gap * (perRow - 1)) / perRow;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          for (final option in options)
            _option(
              context,
              option,
              child: Container(
                width: width.floorToDouble(),
                height: 28,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: _isChosen(option) ? ShellColors.text : null,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: ShellColors.border),
                ),
                child: Text(
                  _textOf(context, option),
                  style: ShellTexts.small.copyWith(
                    color: _isChosen(option)
                        ? ShellColors.background
                        : ShellColors.text,
                  ),
                ),
              ),
            ),
        ],
      );
    },
  );

  // ...........................................................................
  Widget _segments(BuildContext context, List<Json> options) => Container(
    padding: const EdgeInsets.all(2),
    decoration: BoxDecoration(
      color: ShellColors.background,
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: ShellColors.border),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final option in options)
          _option(
            context,
            option,
            child: Container(
              constraints: const BoxConstraints(minWidth: 32),
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: _isChosen(option) ? ShellColors.raised : null,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                _textOf(context, option),
                style: ShellTexts.small.copyWith(
                  color: _isChosen(option)
                      ? ShellColors.text
                      : ShellColors.muted,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

// #############################################################################
/// A number to be dragged. All changes of one drag are undone together.
class _Number extends StatefulWidget {
  const _Number(this.value);

  final UiValue value;

  @override
  State<_Number> createState() => _NumberState();
}

class _NumberState extends State<_Number> {
  Object _gesture = Object();
  late final ShadSliderController _controller = ShadSliderController(
    initialValue: _current,
  );

  double get _current => ((widget.value.value as num?) ?? _min).toDouble();
  num get _min => widget.value.element.data['min'] as num;
  num get _max => widget.value.element.data['max'] as num;
  num get _step => widget.value.element.data['step'] as num;

  // ...........................................................................
  @override
  void didUpdateWidget(_Number oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_controller.value != _current) {
      _controller.value = _current;
    }
  }

  // ...........................................................................
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // ...........................................................................
  void _set(double position) {
    final steps = ((position - _min) / _step).round();
    final value = _min + steps * _step;
    context.runtime.shell.setValue(
      widget.value.element,
      value,
      gesture: _gesture,
    );
  }

  // ...........................................................................
  @override
  Widget build(BuildContext context) {
    final unit = widget.value.element.data['unit'] as String?;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 170,
          child: ShadSlider(
            controller: _controller,
            min: _min.toDouble(),
            max: _max.toDouble(),
            onChangeStart: (_) => _gesture = Object(),
            onChanged: _set,
          ),
        ),
        SizedBox(
          width: 58,
          child: Text(
            [_textOf(widget.value.value), ?unit].join(' '),
            textAlign: TextAlign.right,
            style: ShellTexts.row,
          ),
        ),
      ],
    );
  }

  static String _textOf(Object? value) => switch (value) {
    null => '',
    double() => value.toStringAsFixed(value == value.roundToDouble() ? 0 : 2),
    _ => '$value',
  };
}

// #############################################################################
/// A text to be typed. What is typed in one go is undone together.
class _TextField extends StatefulWidget {
  const _TextField(this.value);

  final UiValue value;

  @override
  State<_TextField> createState() => _TextFieldState();
}

class _TextFieldState extends State<_TextField> {
  late final _controller = TextEditingController(text: _current);
  late final _focusNode = FocusNode()..addListener(_onFocus);
  Object _gesture = Object();
  Tree<Json>? _owner;

  String get _current => (widget.value.value as String?) ?? '';

  // ...........................................................................
  void _onFocus() => _gesture = Object();

  // ...........................................................................
  /// What is typed in one go is one step, as long as it goes to the same
  /// node. The field may stay focused while another node is chosen.
  void _set(String text) {
    final owner = widget.value.owner;
    if (!identical(owner, _owner)) {
      _owner = owner;
      _gesture = Object();
    }
    context.runtime.shell.setValue(
      widget.value.element,
      text,
      gesture: _gesture,
    );
  }

  // ...........................................................................
  @override
  void didUpdateWidget(_TextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_controller.text != _current) {
      _controller.text = _current;
    }
  }

  // ...........................................................................
  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  // ...........................................................................
  @override
  Widget build(BuildContext context) => SizedBox(
    width: 260,
    child: ShadInput(
      controller: _controller,
      focusNode: _focusNode,
      maxLength: widget.value.element.data['maxLength'] as int,
      onChanged: _set,
    ),
  );
}

// #############################################################################
/// Builds a button from the action of a trigger, as the shell describes it:
/// whether it can be used right now, and why not.
class _ActionOf extends StatelessWidget {
  const _ActionOf(this.element, {required this.builder});

  final Tree<Json> element;
  final Widget Function(BuildContext context, Json action) builder;

  @override
  Widget build(BuildContext context) => ShellNodeBuilder<Object?>(
    // Whether an action is possible can change with anything
    path: 'screen',
    builder: (context, _) {
      final shell = context.runtime.shell;
      final action = {
        ...ShellReader(shell).describeElement(element),
        // A button may call an action by another name
        'label': context.text(UiNode(element).label),
      };
      return ShellActionTarget(action: action, child: builder(context, action));
    },
  );
}

// #############################################################################
/// A button running an action
class _Trigger extends StatelessWidget {
  const _Trigger(this.element);

  final Tree<Json> element;

  @override
  Widget build(BuildContext context) => _ActionOf(
    element,
    builder: (context, action) {
      final color = action['isDestructive'] == true
          ? ShellColors.danger
          : ShellColors.text;

      return Opacity(
        opacity: action['isEnabled'] == true ? 1 : 0.35,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          child: Row(
            children: [
              ShellIcon(action['icon'] as String, size: 16, color: color),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  action['label'] as String,
                  style: ShellTexts.row.copyWith(color: color),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

// #############################################################################
/// A trigger shown as a small button with an icon only
class ElementButton extends StatelessWidget {
  /// Constructor
  const ElementButton(this.element, {super.key});

  /// The element
  final Tree<Json> element;

  // ...........................................................................
  @override
  Widget build(BuildContext context) => HelpTarget(
    node: element,
    child: _ActionOf(
      element,
      builder: (context, action) => Container(
        width: 30,
        height: 30,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: ShellColors.card,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: ShellColors.border),
        ),
        child: Opacity(
          opacity: action['isEnabled'] == true ? 1 : 0.35,
          child: ShellIcon(
            action['icon'] as String,
            size: 16,
            color: ShellColors.text,
          ),
        ),
      ),
    ),
  );
}
