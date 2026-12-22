#!/usr/bin/env bash
# Smoke-test the RICE renderer/switcher without touching the live desktop.
set -euo pipefail

REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
RICE="$REPO_DIR/bin/rice"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

mkdir -p "$TMP/home/.config/niri" "$TMP/bin"
cp -a "$REPO_DIR/niri/rice" "$TMP/home/.config/niri/"
mkdir -p "$TMP/home/Pictures"
ln -s "$REPO_DIR/wallpapers" "$TMP/home/Pictures/Wallpapers"

# Stub desktop commands so the test never reloads the real session.
for cmd in niri gsettings wally; do
    printf '#!/bin/sh\nexit 0\n' > "$TMP/bin/$cmd"
    chmod +x "$TMP/bin/$cmd"
done
printf '#!/bin/sh\nexit 1\n' > "$TMP/bin/pgrep"
chmod +x "$TMP/bin/pgrep"
printf '#!/bin/sh\nexit 0\n' > "$TMP/bin/foto-cancel"
printf '#!/bin/sh\nprintf "* Neon Tide  ·  test\\n"\n' > "$TMP/bin/foto-accept"
chmod +x "$TMP/bin/foto-cancel" "$TMP/bin/foto-accept"

export HOME="$TMP/home"
export CONFIG_HOME="$TMP/home/.config"
export XDG_CONFIG_HOME="$CONFIG_HOME"
export GSETTINGS_BACKEND=memory
export PATH="$TMP/bin:$PATH"

# Pre-create a partial GTK3 file so the test checks missing keys are appended.
mkdir -p "$CONFIG_HOME/gtk-3.0"
printf '[Settings]\ngtk-theme-name=old\n' > "$CONFIG_HOME/gtk-3.0/settings.ini"

mapfile -t themes < <("$RICE" theme list | cut -f1)
((${#themes[@]} > 0)) || { echo "no themes listed" >&2; exit 1; }

for id in "${themes[@]}"; do
    "$RICE" theme set "$id" --no-wallpaper >/dev/null
    for f in \
        "$CONFIG_HOME/niri/rice/current/theme.kdl" \
        "$CONFIG_HOME/waybar/rice/colors.css" \
        "$CONFIG_HOME/mako/rice/theme.conf" \
        "$CONFIG_HOME/foto/rice/current.rasi" \
        "$CONFIG_HOME/foot/rice.ini"; do
        [[ -s "$f" ]] || { echo "missing/empty $f for $id" >&2; exit 1; }
        if grep -q '{{' "$f"; then
            echo "unresolved template token in $f for $id" >&2
            exit 1
        fi
    done
done

for f in "$CONFIG_HOME/gtk-3.0/settings.ini" "$CONFIG_HOME/gtk-4.0/settings.ini"; do
    for key in gtk-theme-name gtk-icon-theme-name gtk-application-prefer-dark-theme; do
        grep -q "^${key}=" "$f" || { echo "missing $key in $f" >&2; exit 1; }
    done
done

# Theme cycling wraps in both directions.
"$RICE" theme set "${themes[0]}" --no-wallpaper >/dev/null
"$RICE" theme prev >/dev/null
[[ "$("$RICE" theme current)" == "${themes[-1]}" ]] || { echo "theme prev wrap failed" >&2; exit 1; }
"$RICE" theme next >/dev/null
[[ "$("$RICE" theme current)" == "${themes[0]}" ]] || { echo "theme next wrap failed" >&2; exit 1; }

# Animation cycling wraps in both directions.
mapfile -t anims < <("$RICE" animation list | cut -f1)
((${#anims[@]} > 0)) || { echo "no animations listed" >&2; exit 1; }
"$RICE" animation set "${anims[0]}" >/dev/null
"$RICE" animation prev >/dev/null
[[ "$("$RICE" animation current)" == "${anims[-1]}" ]] || { echo "animation prev wrap failed" >&2; exit 1; }
"$RICE" animation next >/dev/null
[[ "$("$RICE" animation current)" == "${anims[0]}" ]] || { echo "animation next wrap failed" >&2; exit 1; }
[[ -L "$CONFIG_HOME/niri/rice/current/animation.kdl" ]] || { echo "animation symlink missing" >&2; exit 1; }

# Picker cancel restores the saved theme and custom wallpaper.
CUSTOM_WP="$TMP/custom.png"
printf 'not-a-real-image\n' > "$CUSTOM_WP"
"$RICE" wallpaper apply "$CUSTOM_WP" >/dev/null
"$RICE" theme set mocha --no-wallpaper >/dev/null
FOTO_BIN="$TMP/bin/foto-cancel" "$RICE" menu themes >/dev/null
[[ "$("$RICE" theme current)" == "mocha" ]] || { echo "picker cancel did not restore theme" >&2; exit 1; }
[[ "$(head -n 1 "$CONFIG_HOME/niri/rice/state/wallpaper")" == "$CUSTOM_WP" ]] || { echo "picker cancel did not restore wallpaper" >&2; exit 1; }

# Picker accept applies the highlighted theme.
FOTO_BIN="$TMP/bin/foto-accept" "$RICE" menu themes >/dev/null
[[ "$("$RICE" theme current)" == "neon-tide" ]] || { echo "picker accept did not apply theme" >&2; exit 1; }

# No temp render files should be left behind.
if find "$CONFIG_HOME" -name '.*.tmp.*' | grep -q .; then
    echo "leftover temp files" >&2
    exit 1
fi

echo "rice smoke test: ok"
