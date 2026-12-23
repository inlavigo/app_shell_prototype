// @license
// Copyright (c) inlavigo
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'package:gg_json/gg_json.dart';

import '../ui_tree/ui_text.dart';

// #############################################################################
/// The texts of the shell itself: what it answers to commands, and what its
/// widgets say that no place of the UI tree says.
///
/// They are kept here and not in the widgets, so that they are translated in
/// one place and the outside reads the same words the user sees.
abstract final class ShellText {
  // ######################
  // Answers to commands
  // ######################

  /// A link or path leads nowhere
  static final Json noSuchPlace = text(
    'There is no such place.',
    de: 'Diesen Ort gibt es nicht.',
    fr: 'Cet endroit n’existe pas.',
  );

  /// An id names no action
  static Json noSuchAction(String id) => text(
    'There is no action "$id".',
    de: 'Die Aktion „$id“ gibt es nicht.',
    fr: 'L’action « $id » n’existe pas.',
  );

  /// A path names no element
  static Json noSuchElement(String path) => text(
    'There is no element "$path".',
    de: 'Das Element „$path“ gibt es nicht.',
    fr: 'L’élément « $path » n’existe pas.',
  );

  /// No place that is shown has a button for the action
  static final Json notOffered = text(
    'This is not offered here.',
    de: 'Das wird hier nicht angeboten.',
    fr: 'Ce n’est pas proposé ici.',
  );

  /// An action that destroys something has asked first
  static final Json waitsForAnswer = text(
    'Waits for an answer to the question that is shown.',
    de: 'Wartet auf die Antwort auf die angezeigte Frage.',
    fr: 'Attend la réponse à la question affichée.',
  );

  /// The outside is limited, see `ShellAccess`
  static final Json notAllowedFromOutside = text(
    'Control from outside is not allowed to do this.',
    de: 'Die Steuerung von außen darf das nicht.',
    fr: 'Le contrôle de l’extérieur n’y est pas autorisé.',
  );

  // ######################
  // Said by the widgets
  // ######################

  /// The hint of a search field whose tenant gives none
  static final Json search = text('Search', de: 'Suchen', fr: 'Chercher');

  /// Nothing matches what is searched for
  static final Json nothingFound = text(
    'Nothing found',
    de: 'Nichts gefunden',
    fr: 'Aucun résultat',
  );

  /// A value is set at the node itself. A tap brings the inherited one back.
  static final Json ownValue = text(
    'Own value · inherit again',
    de: 'Eigener Wert · wieder erben',
    fr: 'Valeur propre · hériter à nouveau',
  );

  /// A value comes from a node above. `{name}` is the name of that node.
  static final Json inheritedFrom = text(
    'Inherited from {name}',
    de: 'Geerbt von {name}',
    fr: 'Hérité de {name}',
  );

  /// The status of a step, as a screen reader says it
  static final Map<String, Json> stepStatus = {
    'current': text(
      'current step',
      de: 'aktueller Schritt',
      fr: 'étape en cours',
    ),
    'done': text('done', de: 'erledigt', fr: 'terminée'),
    'problem': text('incomplete', de: 'unvollständig', fr: 'incomplète'),
    'pending': text(
      'not visited yet',
      de: 'noch nicht besucht',
      fr: 'pas encore visitée',
    ),
  };
}
