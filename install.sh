#!/bin/sh
# install.sh — put the Skulk ecosystem in one place and skulk on your PATH.
#
#   ./install.sh                       # clones the repos into ~/.skulk
#   SKULK_HOME=/opt/skulk ./install.sh # or wherever you like
#
# After it runs: `skulk --help` is the map of the whole toolchain.
set -e

SKULK_HOME="${SKULK_HOME:-$HOME/.skulk}"
GITHUB="https://github.com/pixelvulp"
BIN_DIR="$HOME/.local/bin"

mkdir -p "$SKULK_HOME" "$BIN_DIR"

# skulk itself: use this checkout if install.sh lives next to skulk.vix,
# otherwise clone it like the rest.
if [ -f "$(dirname "$0")/skulk.vix" ]; then
    SKULK_DIR="$(cd "$(dirname "$0")" && pwd)"
    ln -sfn "$SKULK_DIR" "$SKULK_HOME/Skulk"
    echo "skulk: using this checkout as $SKULK_HOME/Skulk"
else
    SKULK_DIR="$SKULK_HOME/Skulk"
    clone Skulk
fi

clone() {
    name="$1"
    dir="$SKULK_HOME/$name"
    if [ -d "$dir" ]; then
        echo "skulk: $dir already here"
    elif command -v gh >/dev/null 2>&1; then
        echo "skulk: cloning $name via gh into $dir"
        gh repo clone "pixelvulp/$name" "$dir" -- --depth 1
    else
        echo "skulk: cloning $GITHUB/$name into $dir"
        git clone --depth 1 "$GITHUB/$name" "$dir"
    fi
}

if [ "$SKULK_DIR" != "$SKULK_HOME/Skulk" ]; then
    ln -sfn "$SKULK_DIR" "$SKULK_HOME/Skulk"
fi
clone Vixen
clone Excubitor
clone foxfetch

# the interpreter: already on PATH, or build it, or say how
if command -v vixen >/dev/null 2>&1; then
    echo "skulk: vixen found on PATH"
elif [ -x "$SKULK_HOME/Vixen/vixen" ]; then
    ln -sf "$SKULK_HOME/Vixen/vixen" "$BIN_DIR/vixen"
    echo "skulk: linked the built vixen into $BIN_DIR"
else
    if command -v cc >/dev/null 2>&1; then
        echo "skulk: building vixen (one cc command, nothing else needed)"
        make -C "$SKULK_HOME/Vixen" >/dev/null
        ln -sf "$SKULK_HOME/Vixen/vixen" "$BIN_DIR/vixen"
        echo "skulk: linked the built vixen into $BIN_DIR"
    else
        echo "skulk: WARNING: no vixen on PATH and no cc to build it — install a C compiler and run: make -C $SKULK_HOME/Vixen"
    fi
fi

# the front door
ln -sf "$SKULK_HOME/Skulk/skulk.vix" "$BIN_DIR/skulk"
chmod +x "$SKULK_HOME/Skulk/skulk.vix" 2>/dev/null || true

echo ""
echo "skulk: installed — the repos live in $SKULK_HOME, skulk is in $BIN_DIR"
case ":$PATH:" in
    *":$BIN_DIR:"*) ;;
    *) echo "skulk: add $BIN_DIR to your PATH, then run: skulk --help" ;;
esac
