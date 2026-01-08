#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/env.sh"

LOG_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/wayfish"
mkdir -p "$LOG_DIR"
LOG_FILE="${LOG_DIR}/wayfish-virtual-$(date +%Y%m%d-%H%M%S).log"

if [[ -t 1 ]]; then
    exec > >(tee -a "$LOG_FILE") 2>&1
else
    exec >>"$LOG_FILE" 2>&1
fi

echo "Wayfish virtual session starting at $(date)"
echo "Log file: $LOG_FILE"
echo "PREFIX=$PREFIX"
echo "WAYFISH_ROOT=$WAYFISH_ROOT"
echo "DBUS_SESSION_BUS_ADDRESS=${DBUS_SESSION_BUS_ADDRESS:-}"

if [[ -d "/run/user/$(id -u)/doc" && ! -r "/run/user/$(id -u)/doc" ]]; then
    echo "WARNING: /run/user/$(id -u)/doc is not accessible; portal may be broken"
fi

SESSION_BIN="${WAYFISH_SESSION_BIN:-wayfish-session}"
SESSION_PATH="$(command -v "$SESSION_BIN" || true)"
if [[ -z "$SESSION_PATH" ]]; then
    echo "ERROR: ${SESSION_BIN} not found in PATH"
    exit 1
fi

KWIN_BIN="$(command -v kwin_wayland || true)"
if [[ -z "$KWIN_BIN" ]]; then
    echo "ERROR: kwin_wayland not found in PATH"
    exit 1
fi

unset DISPLAY
unset WAYLAND_DISPLAY

exec dbus-run-session "$KWIN_BIN" --xwayland --virtual --exit-with-session "$SESSION_PATH"
