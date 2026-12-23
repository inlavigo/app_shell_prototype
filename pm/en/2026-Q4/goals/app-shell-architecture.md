# App shell architecture

## Status

active since 2026-Q4

## Outcome

There is one app shell that many independent apps plug into. The developers
know how such an app is built: where navigation, the shell chrome, help
texts, translations, undo and state live, and which packages provide them.
They can try every principle in a running Flutter app before the real shell
is built.

## Measure

- A runnable Flutter prototype shows every requirement of the areas below
- An architecture guideline says what is implemented where, and which
  Flutter packages a following app shell needs
- The screens that carry the shell concept can be clicked through in the
  prototype, with a neutral example as their content

## Requirements

- [shell](../requirements/shell.md)
- [navigation](../requirements/navigation.md)
- [workflow](../requirements/workflow.md)
- [ui-tree](../requirements/ui-tree.md)
- [integration](../requirements/integration.md)
- [automation](../requirements/automation.md)
- [packages](../requirements/packages.md)
