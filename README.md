# Skulk

```
  /\_/\
 ( o.o )
  >   <
```

**Skulk is the front door to the Vixen toolchain.** One command, one
namespace: Vixen, Excubitor, foxfetch, Vulpix and the `vix*` tools are the
ecosystem — `skulk` is how you reach them, from anywhere, without remembering
where any of them live.

It is a multicall dispatcher, in the busybox/git/cargo tradition: parse the
subcommand, look it up in a registry, `exec` the tool. Skulk dispatches; it
never reimplements.

## Install

```sh
git clone https://github.com/pixelvulp/Skulk
cd Skulk
./install.sh        # clones the repos into ~/.skulk, links skulk into ~/.local/bin
```

`install.sh` builds the `vixen` binary too if it is not already on your PATH
(one `cc` command — Vixen has no dependencies).

## The map

`skulk --help` is generated from the registry, so it never drifts:

```
skulk run script.vix          run a Vixen script (no script: the vixen shell)
skulk exec 'print(1 + 2)'     evaluate a one-liner
skulk test [args]             run a test suite            (vixtest)
skulk fmt [args]              format Vixen source         (vixfmt)
skulk build src.vix out       compile to a native binary  (compile.vix)
skulk new                     scaffold a Vixen project    (vixinit)
skulk install                 install packages            (vulpix install)
skulk watch cmd               re-run when sources change  (vixwatch)
skulk fetch                   a system report             (foxfetch)
skulk supervise start         manage services             (Excubitor)
```

`skulk list` adds each tool's repo; `skulk version` prints the interpreter
version and which tools are installed — the "is my ecosystem consistent?"
check.

The tool files work as aliases too — with or without the `.vix`, full
passthrough:

```sh
skulk excubitor.vix init      # → vixen excubitor.vix init
skulk vulpix search foo       # any vulpix subcommand, not just install
```

## How it finds things

Tool files are resolved in order:

1. next to `skulk.vix` itself,
2. `$SKULK_HOME` (default `~/.skulk`) and its per-repo subfolders — the
   layout `install.sh` creates.

Everything hands off with `exec`, not `run`: signals, stdio and exit codes
belong to the tool you called, not to a wrapper waiting on it. Vixen's
`exec` goes through `/bin/sh -c`, and every path and argument skulk puts on
the command line is single-quoted (`sh_quote`), so spaces and shell
metacharacters in paths are safe. The args after the subcommand are the
user's own — a shell would treat them the same way.

## Adding a tool

The registry is data, in `skulk.vix` — one line per command:

```vix
fetch: {file: "foxfetch.vix", fix: [], help: "a system report, the pretty way",
        repo: "https://github.com/pixelvulp/foxfetch"},
```

`file` is the tool's `.vix` file, `fix` are arguments fixed ahead of the
user's (e.g. `install` runs `vulpix.vix install`), and `help`/`repo` feed
`--help` and `list`. Add the line, and the command exists.

## Importing the registry

`import "skulk.vix"` gives another script the `TOOLS` registry as data — but
the dispatcher also runs on import. Set `SKULK_LIB=1` to suppress that when
you want the registry without the dispatch.

## The ecosystem

| Tool | What it is | Repo |
|---|---|---|
| Vixen | the language, interpreter and compiler | [pixelvulp/Vixen](https://github.com/pixelvulp/Vixen) |
| Excubitor | the service supervisor | [pixelvulp/Excubitor](https://github.com/pixelvulp/Excubitor) |
| foxfetch | the system report | [pixelvulp/foxfetch](https://github.com/pixelvulp/foxfetch) |
| Vulpix | the package manager (in the Vixen repo) | [pixelvulp/Vixen](https://github.com/pixelvulp/Vixen) |

Skulk is a single-file Vixen script — the same pitch as everything it
dispatches to: one file, no dependencies beyond the Vixen interpreter.
