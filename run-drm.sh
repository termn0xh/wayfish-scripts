#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/env.sh"

LOG_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/wayfish"
mkdir -p "$LOG_DIR"
LOG_FILE="${LOG_DIR}/wayfish-drm-$(date +%Y%m%d-%H%M%S).log"

if [[ -t 1 ]]; then
    exec > >(tee -a "$LOG_FILE") 2>&1
else
    exec >>"$LOG_FILE" 2>&1
fi

echo "Wayfish DRM session starting at $(date)"
echo "Log file: $LOG_FILE"
echo "PREFIX=$PREFIX"
echo "WAYFISH_ROOT=$WAYFISH_ROOT"
echo "DBUS_SESSION_BUS_ADDRESS=${DBUS_SESSION_BUS_ADDRESS:-}"

echo "id: $(id)"
echo "groups: $(id -Gn)"
echo "DISPLAY=${DISPLAY:-}"
echo "WAYLAND_DISPLAY=${WAYLAND_DISPLAY:-}"
echo "XDG_SESSION_TYPE=${XDG_SESSION_TYPE:-}"
echo "XDG_SESSION_ID=${XDG_SESSION_ID:-}"
echo "ls -l /dev/dri/*:"
ls -l /dev/dri/* 2>&1 || echo "WARNING: /dev/dri is not accessible"

if ! id -nG | grep -Eq '(^| )video( |$)|(^| )render( |$)'; then
    echo "WARNING: user is not in video/render groups; DRM access may fail"
fi

if command -v loginctl >/dev/null 2>&1; then
    echo "logind session info:"
    if [[ -n "${XDG_SESSION_ID:-}" ]]; then
        loginctl show-session "$XDG_SESSION_ID" -p Active -p Type -p Class -p State -p Remote -p Seat 2>&1 \
            || echo "WARNING: loginctl show-session failed"
    else
        echo "WARNING: XDG_SESSION_ID is not set; logind integration may be missing"
    fi
else
    echo "WARNING: loginctl not found; cannot verify logind session"
fi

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

if [[ -z "${DBUS_SESSION_BUS_ADDRESS:-}" ]]; then
    echo "DBUS_SESSION_BUS_ADDRESS not set, starting dbus-run-session"
    exec dbus-run-session "$KWIN_BIN" --xwayland --exit-with-session "$SESSION_PATH"
fi

echo "DBUS_SESSION_BUS_ADDRESS is set, using existing session bus"
exec "$KWIN_BIN" --xwayland --exit-with-session "$SESSION_PATH"
