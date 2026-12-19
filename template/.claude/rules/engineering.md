# Engineering

The deterministic core includes no Flipper SDK header and is tested on the host;
`view` above it only renders the state it is handed.
Platform-specific code carries only what genuinely cannot be shared,
and each such entry is a decision worth naming in the design.
The host tests compile with the system `cc`, unpinned,
and run on `assert` and `test/test.h`, with no framework.

Canonical TDD, and it binds the business logic:
write the failing test,
watch it fail for the right reason,
write the minimum code that passes,
then refactor with the suite green.
A task is never marked complete while a test is failing or skipped;
report the failure instead.
A test never swaps the value it expects for the value it checks:
an `assert` puts the value it checks on the left
and the value it expects on the right
(`assert(counter_count(counter) == 3)`).
Tests go where the risk is, not one per scenario.

Code is never coaxed into working by trying one fix after another:
it is understood first, and works by design.

The code is idiomatic C at the level of nginx as Igor Sysoev wrote it:
strict, tidy and uniform, read left to right and top to bottom.
The style rules are Flipper's:
`CODING_STYLE.md` for names, its `.clang-format` for the look,
and `.editorconfig` holds what an editor can enforce.

A `switch` over an enum names every enumerator and has no `default:`:
both builds run `-Wall -Werror`,
so `-Wswitch` stops them at an enumerator a switch leaves out.
What a function returns for a value no case names follows the switch.

A table indexed by an enum takes its length from the enum's `…MAX`,
never from its rows.
An enum a `switch` is over has no `…MAX`,
which every such switch would have to name, and indexes no table:
a row left out reads as zero with no warning,
where a case left out stops the build.

A named constant is a `static const` of its type,
since a `#define` is text with no type of its own.
A `#define` names a constant only where C requires an integer constant expression,
which a `const` object is not, as an array's length.

One file, one screen of code, one task,
stated in one sentence with no "and".
Outgrowing a screen is a signal to look for the seam,
never a license to split by moving code to a second file.
Linters and numeric limits are chosen as the project grows.

Sources live in `src/`, one folder per layer -
`src/core/`, `src/ui/` and `src/platform/` - and tests in `test/`.
There is no `include/`: a header sits in its layer's folder.
An include crosses a layer downward only and relative to its file,
as `"../core/keymap.h"`.

The app's pictures live in `asset/`, one folder per purpose:
`asset/icon/` for the Apps menu's icon,
`asset/image/` for what the screens draw
and `asset/screenshot/` for the screenshots.
Folder names are in the singular,
but for `docs/` with the folders under it,
and for a name a tool fixes, as `.github/workflows/`.

A header is the interface:
a `.h` holds only the public contract,
and everything internal stays in the `.c`, raw data behind functions.
A dependency points at a header rather than at whatever fulfills it:
the core names what it needs,
and platform-specific code supplies it, never the reverse.
A header is written for one consumer -
a second consumer that needs half of it is asking for a second header.

The structure follows
[Clean Architecture](https://blog.cleancoder.com/uncle-bob/2012/08/13/the-clean-architecture.html)
and the
[Hexagonal Architecture](https://alistair.cockburn.us/hexagonal-architecture/)
it builds on:
the core reaches the world through ports,
and adapters fulfill them.
In C a port is a header and a table of functions,
and platform-specific code is the adapter behind it.

Types are `PascalCase` and in the singular,
functions and variables `snake_case`.
A file's name prefixes its content:
`keymap.h` holds `Keymap` and `keymap_*`,
and `alloc` and `free` open and close an instance's life.
An implementation puts what it rests on after its header's name
(`transport_bluetooth.c`), a test's double `fake` (`transport_fake.c`).
A role the platform names keeps its word -
`View`, `ViewDispatcher`, `ViewHolder`,
a scene's `on_enter`, `on_event` and `on_exit` -
and the word wins over any other.
Which role a type plays is read where the platform defines it, never guessed:
first the SDK's documentation
(https://developer.flipper.net/flipperzero/doxygen/) -
a `ViewDispatcher` connects several views to the `Gui` and switches between them,
a `ViewHolder` connects a single one -
then the pattern's canonical author.
Identifiers are spelled in full.
A short form survives only where it is the domain's own name (`id`, `url`, `hid`)
or C's own idiom (`i` for a loop counter),
and a name is never shortened to fit a line.

A name the public has already received -
on the wire, in a file the app stores, in a released build -
moves only by a change of its own,
which keeps the old name working beside the new one
while an older reader remains,
and migrates what is stored rather than dropping it.

A comment is written only where it is needed,
and it says what the code cannot:
why it is written this way -
the constraint it obeys, the trap it avoids, the source it follows.
Clear code carries none,
and a comment that restates what the code does is deleted,
doc comments and docstrings included.
Code that cannot be read without one is renamed or split at its seam first,
and commented only if it still cannot.
A directive to a tool - a shebang, a linter's suppression - is code,
not a comment, and stays.
A file a tool reads as its configuration or runs as its task, `.gitignore` included,
opens with a comment that links its format's documentation,
right after a shebang if it has one,
and a blank line follows it;
a format that allows no such comment or no blank line there is the exception,
and so is a file its tool writes or its vendor ships, kept as it comes.
