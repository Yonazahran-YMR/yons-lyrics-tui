#!/usr/bin/env sh
set -e

SCRIPT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
TARGET_DIR="${HOME}/.local/bin"
TARGET_BIN="${TARGET_DIR}/lyrics-tui"

if ! command -v python3 >/dev/null 2>&1; then
    echo "Error: python3 is required but not found." >&2
    exit 1
fi

if ! command -v playerctl >/dev/null 2>&1; then
    echo "Warning: playerctl not found. MPRIS playback sync requires playerctl." >&2
fi

if ! command -v pgrep >/dev/null 2>&1; then
    echo "Warning: pgrep not found. Install procps-ng / procps for browser detection." >&2
fi

mkdir -p "$TARGET_DIR"
cp "${SCRIPT_DIR}/lyrics-tui" "$TARGET_BIN"
chmod +x "$TARGET_BIN"

echo "Installed lyrics-tui to ${TARGET_BIN}"
case ":$PATH:" in
    *":${TARGET_DIR}:"*) ;;
    *) echo "Note: ${TARGET_DIR} is not currently in your PATH." ;;
esac
