// @license
// Copyright (c) inlavigo
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'package:gg_json/gg_json.dart';
import 'package:gg_tree/gg_tree.dart';

import 'ui_node.dart';
import 'ui_text.dart';

// .............................................................................
/// The controls of a place: its own ones, and those of the data it shows
Iterable<Tree<Json>> elementsOf(Tree<Json> place) sync* {
  yield* UiNode(place).childrenOf(UiKind.element);

  final references = (place.data['elementsFrom'] as List?) ?? const [];
  for (final reference in references.cast<String>()) {
    final source = UiValue.ownerOf(place, reference);
    if (source != null) {
      yield* UiNode(source).childrenOf(UiKind.element);
    }
  }
}

// .............................................................................
/// Follows the position in a region down to the active node
Tree<Json> activeNodeOf(Tree<Json> region) {
  var node = region;
  while (true) {
    final route = node.data[UiKey.route] as Json?;
    final key = route?['active'] as String?;
    final child = key == null ? null : node.childByKey(key);
    if (child == null) {
      return node;
    }
    node = child;
  }
}

// #############################################################################
/// The value of an element: a piece of app data within the UI tree.
///
/// The element names it with a reference `owner#path`. The owner is
///
/// - empty: the next node above that has values of its own,
/// - `@region`: the active node of the region with this key,
/// - `>input`: what the host has connected to this input of the app.
///
/// A value the owner does not have is inherited from the nodes above it.
class UiValue {
  /// Constructor
  UiValue(this.element) : _reference = element.data['value'] as String? ?? '#';

  /// The element the value belongs to
  final Tree<Json> element;

  // ...........................................................................
  /// The kind of control, e.g. `toggle` or `choice`
  String? get control => element.data['control'] as String?;

  // ...........................................................................
  /// The path of the value within the values of the owner
  String get path => _reference.split('#').last;

  // ...........................................................................
  /// The node the value is written to. Null while nothing is chosen in the
  /// region the value belongs to.
  Tree<Json>? get owner => ownerOf(element, _reference.split('#').first);

  // ...........................................................................
  /// Does the reference lead somewhere? A region counts, whether something
  /// is chosen in it or not.
  bool get canHaveOwner {
    final reference = _reference.split('#').first;
    return reference.startsWith('@')
        ? _regionOf(element, reference.substring(1)) != null
        : owner != null;
  }

  // ...........................................................................
  /// The effective value, which may be inherited
  Object? get value => _found?.value ?? element.data['initial'];

  // ...........................................................................
  /// The node a value is inherited from. Null for own and initial values.
  Tree<Json>? get inheritedFrom {
    final origin = _found?.origin;
    return identical(origin, owner) ? null : origin;
  }

  // ...........................................................................
  /// Returns true if the owner has a value of its own
  bool get isOwn => owner != null && identical(_found?.origin, owner);

  // ...........................................................................
  /// The options of a choice, each with `value` and `label`. An element
  /// with `optionsFrom` offers the nodes below the node it refers to.
  List<Json> get options {
    final reference = element.data['optionsFrom'] as String?;
    if (reference == null) {
      return ((element.data['options'] as List?) ?? const []).cast<Json>();
    }

    final source = ownerOf(element, reference);
    return [
      for (final option in source?.children ?? const <Tree<Json>>[])
        {'value': option.key, 'label': ?UiNode(option).label},
    ];
  }

  // ...........................................................................
  /// Returns why [value] is not allowed, or null if it is. Null is allowed
  /// wherever there is a value: it brings the inherited one back.
  Json? check(Object? value) {
    if (!_hasValue) {
      return _notAllowed;
    }
    if (owner == null) {
      return text(
        'Nothing is chosen the value could belong to.',
        de: 'Es ist nichts gewählt, zu dem der Wert gehören könnte.',
        fr: 'Rien n’est choisi à quoi la valeur pourrait appartenir.',
      );
    }

    final data = element.data;
    final isAllowed = switch (control) {
      _ when value == null => true,
      'toggle' => value is bool,
      'choice' => options.any((e) => e['value'] == value),
      'number' =>
        value is num &&
            value >= (data['min'] as num) &&
            value <= (data['max'] as num) &&
            _isOnStep(value),
      _ => value is String && value.length <= (data['maxLength'] as int),
    };

    return isAllowed ? null : _notAllowed;
  }

  // ...........................................................................
  /// Writes a value into the owner. It is stored the way the element gives
  /// it: `5.0` becomes the `5` of the option or of a whole number.
  void set(Object value) => owner?.set<Object>(
    './#${UiKey.values}/$path',
    _normalized(value),
    extend: true,
  );

  // ...........................................................................
  /// Removes the own value. The inherited one comes back.
  void reset() => owner?.remove('./#${UiKey.values}/$path');

  // ...........................................................................
  /// Returns the node an owner reference stands for, seen from [node]
  static Tree<Json>? ownerOf(Tree<Json> node, String reference) {
    final above = UiNode(node).upwards;

    if (reference.startsWith('@')) {
      // While nothing is chosen, there is nobody a value belongs to
      final region = _regionOf(node, reference.substring(1));
      final active = region == null ? null : activeNodeOf(region);
      return identical(active, region) ? null : active;
    }

    if (reference.startsWith('>')) {
      // A host may hand an input of its own on to an app within it
      var name = reference;
      for (final place in above) {
        final inputs = place.data['inputs'] as Json?;
        name = (inputs?[name.substring(1)] as String?) ?? name;
        if (!name.startsWith('>')) {
          return node.root.childByPathOrNull(name);
        }
      }
      return null;
    }

    return above.where((e) => UiNode(e).ownsValues).firstOrNull;
  }

  // ######################
  // Private
  // ######################

  final String _reference;

  static const _controlsWithValue = {'toggle', 'choice', 'number', 'text'};

  // ...........................................................................
  /// The region with [key] that is nearest to [node]
  static Tree<Json>? _regionOf(Tree<Json> node, String key) =>
      UiNode(node).upwards
          .map((place) => place.childByKey(key))
          .nonNulls
          .where((region) => UiNode(region).kind == UiKind.region)
          .firstOrNull;

  static final Json _notAllowed = text(
    'This value is not allowed here.',
    de: 'Dieser Wert ist hier nicht erlaubt.',
    fr: 'Cette valeur n’est pas autorisée ici.',
  );

  // ...........................................................................
  /// Has the element a value at all? A button or a label has none.
  bool get _hasValue => _controlsWithValue.contains(control) && path.isNotEmpty;

  // ...........................................................................
  bool _isOnStep(num value) {
    final step = (element.data['step'] as num?) ?? 1;
    final steps = (value - (element.data['min'] as num)) / step;
    return (steps - steps.round()).abs() < 1e-9;
  }

  // ...........................................................................
  Object _normalized(Object value) {
    if (control == 'choice') {
      return options.firstWhere((e) => e['value'] == value)['value'] as Object;
    }

    final isWholeNumber =
        value is double &&
        element.data['min'] is int &&
        element.data['step'] is int;
    return isWholeNumber ? value.round() : value;
  }

  ({Object value, Tree<Json> origin})? get _found =>
      owner?.getWithOriginOrNull<Object>('#${UiKey.values}/$path');
}
