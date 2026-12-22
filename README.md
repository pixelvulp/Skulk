# Skulk

```
  /\_/\     /\_/\     /\_/\
 ( o.o )   ( -.- )   ( >.< )
  > ^ <     > ^ <     > ^ <
 /     \~~~/     \~~~/     \~~~
```

A skulk is a group of foxes — this one runs your toolchain.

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
— with `cargo` for the Rust implementation, falling back to `cc` for the C
reference.

## The map

`skulk --help` is generated from the registry, so it never drifts:

```
skulk run script.vix          run a Vixen script (no script: the vixen shell)
skulk exec 'print(1 + 2)'     evaluate a one-liner
skulk test [args]             run a test suite            (vixtest)
skulk fmt [args]              format Vixen source         (vixfmt)
skulk build src.vix out       compile to a native binary  (compile.vix)
skulk new                     scaffold a Vixen project    (vixinit)
skulk vulpix add owner/repo      fetch, pin, build packages  (vulpix.vix)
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
skulk vulpix update lib          # any vulpix subcommand, not just install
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

## Supervising services

A service is one entry in `excubitor.conf.vix` — plain Vixen, evaluated on
load, so you can compute values instead of writing literals:

```vix
let services = {
    web: {
        cmd: "python3 -m http.server 8080",   # must stay in the foreground
        cwd: "/srv/www",          # optional
        env: {PORT: "8081"},      # optional
        autostart: true,          # optional (default true)
        restarts: 5,              # optional: crashes in a row before it gives up
    },
}
```

Then:

```sh
skulk supervise start            # start every autostart service (or name them)
skulk supervise daemon           # background the watch loop — crashes restart
skulk supervise status           # what is up, since when, how often it crashed
skulk supervise log web 50       # tail a service's stdout/stderr
skulk supervise stop web         # SIGTERM to the whole group, then SIGKILL
skulk supervise halt             # every service and the daemon, down
```

Reading `status`: `daemon: not running` means your services are up but
**nobody is watching** — a crash now stays a crash until you run
`skulk supervise daemon` (or the foreground `skulk supervise`). A service
that is `stopped` with `RESTARTS 0` was never started or was stopped, not
crash-looped; if `RESTARTS` climbs to your `restarts` limit, the service
gives up and `skulk supervise log <name>` is where the reason is. The
daemon re-reads its state file every tick, so `start` and `stop` from any
terminal are honored while it watches.

## Packages

Vixen the language needs no packages — Vulpix is for everything beyond the
core: third-party `.vix` libraries and compiled tools, fetched with the
`git` already on your machine. In a project directory:

```sh
skulk vulpix init                         # writes vulpix.json
skulk vulpix add pixelvulp/fox-args       # fetch a package, pin the commit
skulk install                          # fetch everything the manifest asks for
skulk vulpix list                         # packages, pins, what is installed
```

- **A package is a git repo.** `owner/repo` is GitHub shorthand;
  `owner/repo@v1.2` pins a tag or branch, a full URL works too.
- **Name it for import:** `skulk vulpix add github.com/someone/fox-strings.git
  as strings` — packages land in `vulpix_modules/` inside your project.
- **Reproducible builds:** `skulk vulpix lock` pins every package to an exact
  commit in `vulpix.lock` — commit it, and `install` on a fresh clone fetches
  exactly what was last tested. `skulk vulpix update` moves pins forward.
- **Compiling with a cache:** `skulk vulpix build main.vix` wraps the
  compiler and caches binaries by content hash in `vulpix_cache/`; `skulk
  build main.vix out` is the same compiler without vulpix's cache.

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
