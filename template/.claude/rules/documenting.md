# Documenting

`docs/` keeps what outlives one change:
the terms and actors of the app, in `docs/domain.md`,
how the app is built, run, tested, debugged and released,
the conventions,
and the decisions that cut across changes, each with its reason.
A spec holds behavior, and nothing else does:
a page links to it rather than retelling it,
and a page that says what the app must, never or at most does is wrong;
a sentence whose change would change a scenario's verdict belongs in a spec.
`design.md` holds how one change is made and goes to the archive with it;
`docs/` holds what stays true across many changes.

A page says what and why, in the domain's words.
It names what a developer runs, opens or edits -
a mise task, a command, a config file,
a folder the toolchain fills, a setting on the device -
and nothing deeper in the code:
no line number, no type or function name of the app's own.
A sentence stays only if a refactoring that keeps the behavior leaves it true;
any other is rewritten or deleted.
A term is defined once, in `docs/domain.md`,
and every other page links to it.
A definition says what a thing is, never what the app does with it,
and stays true whatever requirement changes.
