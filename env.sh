#!/usr/bin/env bash
set -euo pipefail

if [[ -n "${BASH_SOURCE[0]:-}" ]]; then
    SCRIPT_SOURCE="${BASH_SOURCE[0]}"
elif [[ -n "${ZSH_VERSION:-}" ]]; then
    SCRIPT_SOURCE="${(%):-%x}"
else
    SCRIPT_SOURCE="$0"
fi

SCRIPT_DIR="$(cd "$(dirname "${SCRIPT_SOURCE}")" && pwd)"
ROOT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"

PREFIX="${PREFIX:-${ROOT_DIR}/_install}"
export PREFIX
export WAYFISH_ROOT="${ROOT_DIR}"

if [[ -z "${XDG_RUNTIME_DIR:-}" ]]; then
    RUNTIME_BASE="/run/user/$(id -u)"
    if [[ -d "$RUNTIME_BASE" && -w "$RUNTIME_BASE" ]]; then
        export XDG_RUNTIME_DIR="$RUNTIME_BASE"
    else
        export XDG_RUNTIME_DIR="${ROOT_DIR}/.run/$(id -u)"
        mkdir -p "$XDG_RUNTIME_DIR"
        chmod 700 "$XDG_RUNTIME_DIR"
    fi
fi

export PATH="${PREFIX}/bin:${PATH}"
export XDG_DATA_DIRS="${PREFIX}/share${XDG_DATA_DIRS:+:${XDG_DATA_DIRS}}"
export XDG_CONFIG_DIRS="${PREFIX}/etc/xdg${XDG_CONFIG_DIRS:+:${XDG_CONFIG_DIRS}}"
export QT_PLUGIN_PATH="${PREFIX}/lib/qt/plugins:${PREFIX}/lib64/qt/plugins:${PREFIX}/plugins${QT_PLUGIN_PATH:+:${QT_PLUGIN_PATH}}"
export QML2_IMPORT_PATH="${PREFIX}/lib/qml:${PREFIX}/lib64/qml:${PREFIX}/share/qml${QML2_IMPORT_PATH:+:${QML2_IMPORT_PATH}}"
