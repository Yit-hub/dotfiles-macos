#!/bin/sh

# Shows the current keyboard layout and cycles through them on click.
# The module is hidden when there is only one enabled layout.

CONFIG_DIR="$(cd "$(dirname "$0")/.." && pwd)"
HELPER_SRC="$CONFIG_DIR/helpers/keyboard_layout.swift"
HELPER_BIN="$HOME/.cache/sketchybar/bin/keyboard_layout"

# Compile the Carbon helper on first use (or when the source changes).
if [ ! -x "$HELPER_BIN" ] || [ "$HELPER_SRC" -nt "$HELPER_BIN" ]; then
  mkdir -p "$(dirname "$HELPER_BIN")"
  swiftc -O "$HELPER_SRC" -o "$HELPER_BIN" >/dev/null 2>&1 || exit 0
fi

NAME="${2:-$NAME}"
[ -n "$NAME" ] || NAME="keyboard_layout"

ACTION="$1"
[ "$ACTION" = "cycle" ] || ACTION="status"

STATUS="$("$HELPER_BIN" "$ACTION" 2>/dev/null)"
COUNT="${STATUS%%|*}"
[ -n "$COUNT" ] || COUNT=0
LAYOUT="${STATUS#*|}"

# A single layout has nothing to switch between, so hide the module.
if [ "$COUNT" -lt 2 ] 2>/dev/null; then
  sketchybar --set "$NAME" drawing=off
  exit 0
fi

sketchybar --set "$NAME" drawing=on label="$LAYOUT"
