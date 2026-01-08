#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/env.sh"

build_repo() {
    local name="$1"
    shift
    local src="${WAYFISH_ROOT}/${name}"
    local build="${src}/build"

    mkdir -p "$build"
    cmake -S "$src" -B "$build" \
        -DCMAKE_INSTALL_PREFIX="$PREFIX" \
        -DCMAKE_PREFIX_PATH="${PREFIX}${CMAKE_PREFIX_PATH:+;${CMAKE_PREFIX_PATH}}" \
        -DCMAKE_BUILD_TYPE=RelWithDebInfo \
        -DENABLE_TRANSLATIONS=OFF \
        "$@"

    cmake --build "$build" --parallel
    cmake --install "$build"
}

build_repo fishui -DINSTALL_QMLDIR=lib/qml
build_repo qt-plugins -DCMAKE_INSTALL_QTPLUGINDIR=lib/qt/plugins -DQT_PLUGINS_DIR=lib/qt/plugins
build_repo core

if [[ ! -x "${PREFIX}/bin/wayfish-session" ]]; then
    cat > "${PREFIX}/bin/wayfish-session" <<'EOF'
#!/usr/bin/env bash
exec cutefish-session "$@"
EOF
    chmod +x "${PREFIX}/bin/wayfish-session"
fi

build_repo statusbar
build_repo dock
build_repo launcher
build_repo settings
build_repo filemanager
