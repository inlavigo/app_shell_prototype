// @license
// Copyright (c) inlavigo
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'package:gg_json/gg_json.dart';

import '../ui_tree/ui_node.dart';
import '../ui_tree/ui_rules.dart';
import 'place.dart';

// #############################################################################
/// A slot together with the place that rents it
class SlotRent {
  /// Constructor
  const SlotRent({required this.value, required this.place, required this.by});

  /// What the place put into the slot. False leaves it empty.
  final Object value;

  /// The place renting the slot
  final Place place;

  /// How the place rents it
  final RentKind by;

  /// Has the place emptied the slot?
  bool get isEmpty => value == false;
}

// #############################################################################
/// How a place rents a slot
enum RentKind {
  /// A mounted view rents it while it is shown
  live,

  /// The data of the place say so
  data,

  /// The rules say so for all places of its kind
  rule,
}

// #############################################################################
/// Decides who rents which slot.
///
/// The places are asked one after the other, the most specific first. The
/// first one that has something for a slot gets it as a whole. Within a place
/// live rents come first, then its data, then the rules for its kind.
class SlotResolver {
  /// Constructor
  SlotResolver(this.rules);

  /// What places rent by their kind
  final UiRules rules;

  // ...........................................................................
  /// Returns the rent of each slot. Slots nobody rents are missing.
  Map<String, SlotRent> resolve(List<Place> places) {
    final result = <String, SlotRent>{};

    for (final place in places) {
      final missing = UiSlot.all.where((e) => !result.containsKey(e)).toList();
      if (missing.isEmpty) {
        break;
      }

      final live = (UiNode(place.node).live['rents'] as Json?) ?? const {};
      final data = place.node.data;
      final byRule = rules.rentsOf(place.node, place.facts);

      for (final slot in missing) {
        final rent =
            _rent(live[slot], place, RentKind.live) ??
            _rent(data[slot], place, RentKind.data) ??
            _rent(byRule[slot], place, RentKind.rule);
        if (rent != null) {
          result[slot] = rent;
        }
      }
    }

    return result;
  }

  // ...........................................................................
  static SlotRent? _rent(Object? value, Place place, RentKind by) =>
      value == null ? null : SlotRent(value: value, place: place, by: by);
}
