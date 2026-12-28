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

clone() {
    name="$1"
    dir="$SKULK_HOME/$name"
    if [ -d "$dir" ]; then
        echo "skulk: $dir already here"
    elif command -v gh >/dev/null 2>&1 && gh repo clone "pixelvulp/$name" "$dir" -- --depth 1; then
        : gh clone worked
    else
        echo "skulk: cloning $GITHUB/$name into $dir"
        git clone --depth 1 "$GITHUB/$name" "$dir"
    fi
}

# skulk itself: use this checkout if install.sh lives next to skulk.vix,
# otherwise clone it like the rest.
if [ -f "$(dirname "$0")/skulk.vix" ]; then
    SKULK_DIR="$(cd "$(dirname "$0")" && pwd)"
else
    SKULK_DIR="$SKULK_HOME/Skulk"
    clone Skulk
fi
if [ "$SKULK_DIR" != "$SKULK_HOME/Skulk" ]; then
    ln -sfn "$SKULK_DIR" "$SKULK_HOME/Skulk"
fi
clone Vixen
clone Excubitor
clone foxfetch
clone vixen-packages

# the interpreter: already on PATH, or build it, or say how
if command -v vixen >/dev/null 2>&1; then
    echo "skulk: vixen found on PATH"
elif [ -x "$SKULK_HOME/Vixen/vixen" ]; then
    ln -sf "$SKULK_HOME/Vixen/vixen" "$BIN_DIR/vixen"
    echo "skulk: linked the built vixen into $BIN_DIR"
elif [ -x "$SKULK_HOME/Vixen/rust/target/release/vixen" ]; then
    ln -sf "$SKULK_HOME/Vixen/rust/target/release/vixen" "$BIN_DIR/vixen"
    echo "skulk: linked the built vixen into $BIN_DIR"
else
    if command -v cargo >/dev/null 2>&1; then
        echo "skulk: building vixen (Rust)"
        cargo build --release --manifest-path "$SKULK_HOME/Vixen/rust/Cargo.toml" >/dev/null
        ln -sf "$SKULK_HOME/Vixen/rust/target/release/vixen" "$BIN_DIR/vixen"
        echo "skulk: linked the built vixen into $BIN_DIR"
    elif command -v cc >/dev/null 2>&1; then
        echo "skulk: building vixen (C reference, one cc command)"
        make -C "$SKULK_HOME/Vixen" vixen-c >/dev/null
        ln -sf "$SKULK_HOME/Vixen/vixen-c" "$BIN_DIR/vixen"
        echo "skulk: linked the built vixen into $BIN_DIR"
    else
        echo "skulk: WARNING: no vixen on PATH and neither cargo nor cc to build it — install Rust or a C compiler"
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
