// @license
// Copyright (c) inlavigo
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import '../ui_tree/ui_text.dart';
import '../workflow/flow.dart';
import 'shell_action.dart';

// .............................................................................
/// The actions every shell has
final Map<String, ShellAction> coreActions = {
  'nav.up': ShellAction(
    icon: 'chevronLeft',
    label: text('Back', de: 'Zurück', fr: 'Retour'),
    run: (c) {
      final above = c.shell.navigation.above(c.place);
      if (above != null) {
        c.shell.navigation.open(above);
      }
    },
  ),
  'nav.close': ShellAction(
    icon: 'x',
    label: text('Close', de: 'Schließen', fr: 'Fermer'),
    run: (c) => c.shell.navigation.close(c.place),
  ),
  'workflow.back': ShellAction(
    icon: 'arrowLeft',
    label: text('One step back', de: 'Ein Schritt zurück', fr: 'Reculer'),
    run: (c) {
      final step = Flow(c.place).previous;
      if (step != null) {
        c.shell.navigation.open(step);
      }
    },
  ),
  'workflow.leave': ShellAction(
    icon: 'chevronLeft',
    label: text('Leave the workflow', de: 'Workflow verlassen', fr: 'Quitter'),
    run: (c) {
      final above = c.shell.navigation.above(c.place);
      if (above != null) {
        c.shell.navigation.open(above);
      }
    },
  ),
  'workflow.next': ShellAction(
    icon: 'arrowRight',
    label: text('One step on', de: 'Ein Schritt weiter', fr: 'Avancer'),
    blockedBy: _reasonOfStep,
    run: (c) {
      final step = Flow(c.place).next;
      if (step != null) {
        c.shell.navigation.open(step);
      }
    },
  ),
  'flow.cancel': ShellAction(
    icon: 'x',
    label: text('Cancel', de: 'Abbrechen', fr: 'Annuler'),
    help: text(
      'Leaves without keeping any change made here.',
      de: 'Verlässt den Dialog, ohne die Änderungen zu behalten.',
      fr: 'Quitte sans garder les modifications.',
    ),
    run: (c) => c.shell.cancelFlow(c.place),
  ),
  'flow.confirm': ShellAction(
    icon: 'check',
    label: text('OK'),
    blockedBy: _reasonOfFlow,
    run: (c) => c.shell.confirmFlow(c.place),
  ),
  'undo': ShellAction(
    icon: 'undo2',
    label: text('Undo', de: 'Rückgängig', fr: 'Annuler la modification'),
    blockedBy: (c) => c.shell.canUndo
        ? null
        : text(
            'There is nothing to undo here.',
            de: 'Hier gibt es nichts rückgängig zu machen.',
            fr: 'Rien à annuler ici.',
          ),
    run: (c) => c.shell.undo(),
  ),
  'redo': ShellAction(
    icon: 'redo2',
    label: text('Redo', de: 'Wiederholen', fr: 'Rétablir'),
    blockedBy: (c) => c.shell.canRedo
        ? null
        : text(
            'There is nothing to redo here.',
            de: 'Hier gibt es nichts zu wiederholen.',
            fr: 'Rien à rétablir ici.',
          ),
    run: (c) => c.shell.redo(),
  ),
  'prompt.yes': ShellAction(
    icon: 'check',
    label: text('Yes', de: 'Ja', fr: 'Oui'),
    run: (c) => c.shell.answer(yes: true),
  ),
  'prompt.no': ShellAction(
    icon: 'x',
    label: text('No', de: 'Nein', fr: 'Non'),
    run: (c) => c.shell.answer(yes: false),
  ),
  'search': ShellAction(
    icon: 'search',
    label: text('Search', de: 'Suchen', fr: 'Chercher'),
    isActive: (c) => c.shell.isSearching,
    run: (c) => c.shell.isSearching = !c.shell.isSearching,
  ),
};

// .............................................................................
/// Why the user cannot go on from the current step of a workflow
Object? _reasonOfStep(ActionContext context) {
  final step = Flow(context.place).current;
  return step == null ? null : context.shell.reportOf(step)?.blockedBy;
}

// .............................................................................
/// Why a workflow cannot be finished: the first of its steps that is not
/// complete, wherever the user is. A dialog has no steps and is never blocked.
Object? _reasonOfFlow(ActionContext context) =>
    Flow(context.place).steps
        .map((step) => context.shell.reportOf(step)?.blockedBy)
        .nonNulls
        .firstOrNull;
