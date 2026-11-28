#!/bin/sh
set -eu

if [ "$#" -ne 2 ]; then
    echo "Usage: $0 NEW.zip OLD.zip" >&2
    exit 2
fi
new=$(realpath "$1")
old=$(realpath "$2")
greeter=${GREETER:-/usr/lib/x86_64-linux-gnu/libexec/kscreenlocker_greet}
profile=$(mktemp -d)
trap 'rm -rf -- "$profile"' EXIT
export HOME="$profile" XDG_CONFIG_HOME="$profile/config" XDG_DATA_HOME="$profile/data"
export XDG_CACHE_HOME="$profile/cache" XDG_RUNTIME_DIR="$profile/runtime"
mkdir -m 700 "$XDG_RUNTIME_DIR" "$XDG_CONFIG_HOME"
unset DISPLAY WAYLAND_DISPLAY DBUS_SESSION_BUS_ADDRESS
export QT_QPA_PLATFORM=offscreen QT_QUICK_BACKEND=software

plugin=local.asciiafterglow
stock=org.kde.color
installed="$XDG_DATA_HOME/plasma/wallpapers/$plugin"

kpackage() {
    kpackagetool6 --type Plasma/Wallpaper "$@"
}

select_wallpaper() {
    kwriteconfig6 --file kscreenlockerrc --group Greeter --key WallpaperPlugin "$1"
    test "$(kreadconfig6 --file kscreenlockerrc --group Greeter --key WallpaperPlugin)" = "$1"
}

smoke() {
    expected=$1
    log="$profile/greeter.log"
    status=0
    QML_IMPORT_TRACE=1 timeout 5 dbus-run-session -- "$greeter" --testing >"$log" 2>&1 || status=$?
    if [ "$status" -ne 124 ] || ! grep -Fq "$expected/contents/ui/main.qml" "$log" \
        || ! grep -q 'Locked at ' "$log" \
        || grep -Eq "$expected/contents/ui/.*\.qml:[0-9]+(:[0-9]+)?: " "$log"; then
        cat "$log" >&2
        exit 1
    fi
}

kpackage --install "$new"
kpackage --show "$plugin"
unzip -p "$new" metadata.json >"$profile/expected.json"
cmp "$profile/expected.json" "$installed/metadata.json"
select_wallpaper "$plugin"
smoke "$plugin"
echo "Fresh archive installed and loaded by the greeter"

kpackage --remove "$plugin"
kpackage --install "$old"
settings_key() {
    kwriteconfig6 --file kscreenlockerrc --group Greeter --group Wallpaper --group "$plugin" --group General "$@"
}
settings_key --key Scene waves
settings_key --key Palette amber
settings_key --key ClockSource built-in
settings_key --key Animate true
cp "$XDG_CONFIG_HOME/kscreenlockerrc" "$profile/before-upgrade"
kpackage --upgrade "$new"
cmp "$XDG_CONFIG_HOME/kscreenlockerrc" "$profile/before-upgrade"
cmp "$profile/expected.json" "$installed/metadata.json"
smoke "$plugin"
echo "Upgrade loaded and preserved the saved configuration"

select_wallpaper "$stock"
smoke "$stock"
kpackage --remove "$plugin"
test ! -e "$installed"
smoke "$stock"
echo "Stock wallpaper restored and add-on removed"
