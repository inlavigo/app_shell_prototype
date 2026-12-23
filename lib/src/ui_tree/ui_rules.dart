// @license
// Copyright (c) inlavigo
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'package:gg_json/gg_json.dart';
import 'package:gg_tree/gg_tree.dart';
import 'package:gg_tree_expressions/gg_tree_expressions.dart';

// #############################################################################
/// What a place rents without saying so, depending on its kind.
///
/// The rules are data as well, see the `gg_tree_expressions` package. More
/// specific rules win over general ones.
class UiRules {
  /// Constructor
  /// - [rules] Replaces the default rules
  UiRules({Json? rules}) : _book = RuleBook.fromJson(rules ?? defaultRules);

  // ...........................................................................
  /// Returns what [place] rents by its kind.
  /// - [facts] What the place alone cannot know, see [UiFact]
  Json rentsOf(Tree<Json> place, Set<UiFact> facts) => {
    for (final annotation in _resolverFor(facts).annotateNode(place))
      annotation.ruleKey: annotation.value,
  };

  // ...........................................................................
  /// The default rules
  static final Json defaultRules = {
    'navLeft': [
      _rule('page', {'action': 'nav.up'}, when: 'hasAbove'),
      _rule('app', {'action': 'nav.up'}, when: 'hasAbove'),
      _rule('page', {'action': 'nav.close'}, when: 'isOverlayStart'),
      _rule('app', {'action': 'nav.close'}, when: 'isOverlayStart'),
      _rule('workflow', {'action': 'workflow.back'}),
      _rule('workflow', {'action': 'workflow.leave'}, when: 'isAtFirst'),
      {
        'selector': {'./#kind': 'workflow', './#presentation': 'modal'},
        ..._when('isAtFirst'),
        'value': {'action': 'flow.cancel'},
      },
      _rule('dialog', {'action': 'flow.cancel'}),
    ],
    'navRight': [
      _rule('workflow', {'action': 'workflow.next'}),
      _rule('workflow', {'action': 'flow.confirm'}, when: 'isAtLast'),
      _rule('dialog', {'action': 'flow.confirm'}),
    ],
    'title': [_rule('page', '{self}'), _rule('app', '{self}')],
    'subtitle': [
      _rule('workflow', {'progress': true, 'text': '{self}'}, when: 'hasSteps'),
    ],
  };

  // ######################
  // Private
  // ######################

  final RuleBook _book;

  /// The facts are fixed for a resolver, so there is one for each combination
  final Map<String, Resolver> _resolvers = {};
  final Map<String, CompiledExpression> _expressions = {};

  // ...........................................................................
  Resolver _resolverFor(Set<UiFact> facts) {
    final key = [for (final fact in UiFact.values) facts.contains(fact)];
    return _resolvers['$key'] ??= Resolver(
      ruleBook: _book,
      expressionCache: _expressions,
      context: {
        for (final fact in UiFact.values) fact.name: facts.contains(fact),
      },
    );
  }

  // ...........................................................................
  static Json _rule(String kind, Object value, {String? when}) => {
    'selector': {'./#kind': kind},
    if (when != null) ..._when(when),
    'value': value,
  };

  // ...........................................................................
  static Json _when(String fact) => {
    'when': fact,
    'inputs': {
      fact: {'context': fact},
    },
  };
}

// #############################################################################
/// What the rules need to know about a place besides its data
enum UiFact {
  /// There is a page above the user can go back to
  hasAbove,

  /// The place is the first one of a region that can be closed
  isOverlayStart,

  /// A workflow shows its first step
  isAtFirst,

  /// A workflow shows its last step
  isAtLast,

  /// A workflow has more than one step
  hasSteps,
}
