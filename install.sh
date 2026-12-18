#!/usr/bin/env bash
# install.sh — install the Niri RICE setup into the current user's config.
# Works from a local clone or piped via curl:
#   curl -fsSL https://raw.githubusercontent.com/SONGOKU00mjk/niri-config/main/install.sh | bash
# Flags: --no-deps  --with-irori
set -euo pipefail

WITH_IORORI=0
INSTALL_DEPS=1
for arg in "$@"; do
    case "$arg" in
        --with-irori) WITH_IORORI=1 ;;
        --no-deps) INSTALL_DEPS=0 ;;
        -h|--help)
            cat <<'EOF'
Usage: ./install.sh [--no-deps] [--with-irori]

  --no-deps      Skip automatic dependency installation.
  --with-irori   Also install Irori (optional game launcher) via its
                 official installer: https://github.com/irori-app/irori
EOF
            exit 0
            ;;
        *) printf 'install.sh: unknown option: %s\n' "$arg" >&2; exit 2 ;;
    esac
done

# Locate the repository. When piped through curl there is no local checkout,
# so download the current main archive into a temporary directory.
SRC_ARG="$(set +u; printf '%s' "${BASH_SOURCE[0]:-}")"
[[ -n "$SRC_ARG" ]] || SRC_ARG="$0"
SRC_DIR="$(cd -- "$(dirname -- "$SRC_ARG")" 2>/dev/null && pwd || true)"
if [[ -n "$SRC_DIR" && -f "$SRC_DIR/niri/config.kdl" ]]; then
    SRC="$SRC_DIR"
else
    for cmd in curl tar mktemp; do
        command -v "$cmd" >/dev/null 2>&1 || {
            printf 'install.sh: missing %s; install it or clone the repo manually.\n' "$cmd" >&2
            exit 1
        }
    done
    TMP_DIR="$(mktemp -d)"
    trap 'rm -rf "$TMP_DIR"' EXIT
    printf 'Downloading niri-config...\n'
    curl -fsSL https://github.com/SONGOKU00mjk/niri-config/archive/refs/heads/main.tar.gz \
        | tar -xz -C "$TMP_DIR"
    SRC="$TMP_DIR/niri-config-main"
fi

CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
BIN_DIR="${BIN_DIR:-$HOME/.local/bin}"
DEFAULT_THEME="${DEFAULT_THEME:-mocha}"
DEFAULT_ANIMATION="${DEFAULT_ANIMATION:-glide}"
BACKUP="$CONFIG_HOME/niri-rice-backup-$(date +%Y%m%d-%H%M%S)"

# ---------------------------------------------------------------------------
# Dependencies
# ---------------------------------------------------------------------------
run_root() {
    if [[ "${EUID:-$(id -u)}" -eq 0 ]]; then
        "$@"
    elif command -v sudo >/dev/null 2>&1; then
        sudo "$@"
    else
        printf 'install.sh: need root privileges to run: %s\n' "$*" >&2
        return 1
    fi
}

install_deps() {
    local -a missing=()
    local spec cmd pkg

    # Commands provided by normal distro packages; package names differ per
    # distro, so each distro helper maps command -> package below.
    need() {
        cmd="$1"; pkg="$2"
        command -v "$cmd" >/dev/null 2>&1 || missing+=("$pkg")
    }

    local pm=""
    for candidate in pacman apt-get dnf zypper; do
        if command -v "$candidate" >/dev/null 2>&1; then pm="$candidate"; break; fi
    done
    [[ -n "$pm" ]] || { printf 'install.sh: no supported package manager found (pacman/apt/dnf/zypper); skipping system packages.\n' >&2; return 0; }

    case "$pm" in
        pacman)
            need niri niri
            need waybar waybar
            need mako mako
            need foot foot
            need python3 python
            need slurp slurp
            need grim grim
            need wl-copy wl-clipboard
            need notify-send libnotify
            need gsettings glib2
            need cliphist cliphist
            need playerctl playerctl
            for pkg in "${missing[@]}"; do
                run_root pacman -S --needed --noconfirm "$pkg" || printf 'install.sh: could not install %s; continuing.\n' "$pkg" >&2
            done
            ;;
        apt-get)
            need niri niri
            need waybar waybar
            need mako mako-notifier
            need foot foot
            need python3 python3
            need slurp slurp
            need grim grim
            need wl-copy wl-clipboard
            need notify-send libnotify-bin
            need gsettings libglib2.0-bin
            need cliphist cliphist
            need playerctl playerctl
            if ((${#missing[@]})); then
                run_root apt-get update || true
                for pkg in "${missing[@]}"; do
                    run_root apt-get install -y "$pkg" || printf 'install.sh: could not install %s; continuing.\n' "$pkg" >&2
                done
            fi
            ;;
        dnf)
            need niri niri
            need waybar waybar
            need mako mako
            need foot foot
            need python3 python3
            need slurp slurp
            need grim grim
            need wl-copy wl-clipboard
            need notify-send libnotify
            need gsettings glib2
            need cliphist cliphist
            need playerctl playerctl
            for pkg in "${missing[@]}"; do
                run_root dnf install -y "$pkg" || printf 'install.sh: could not install %s; continuing.\n' "$pkg" >&2
            done
            ;;
        zypper)
            need niri niri
            need waybar waybar
            need mako mako
            need foot foot
            need python3 python3
            need slurp slurp
            need grim grim
            need wl-copy wl-clipboard
            need notify-send libnotify-tools
            need gsettings glib2-tools
            need cliphist cliphist
            need playerctl playerctl
            for pkg in "${missing[@]}"; do
                run_root zypper --non-interactive install "$pkg" || printf 'install.sh: could not install %s; continuing.\n' "$pkg" >&2
            done
            ;;
    esac

    # Tools that are usually not packaged by distros: use their official
    # release installers (prebuilt, checksum-verified).
    if ! command -v wally >/dev/null 2>&1; then
        printf 'Installing wally...\n'
        curl -fsSL https://raw.githubusercontent.com/SONGOKU00mjk/WALLY/main/install.sh | sh \
            || printf 'install.sh: wally install failed; install manually: https://github.com/SONGOKU00mjk/WALLY\n' >&2
    fi
    if ! command -v foto >/dev/null 2>&1; then
        printf 'Installing foto...\n'
        curl -fsSL https://raw.githubusercontent.com/SONGOKU00mjk/foto/main/scripts/install.sh | bash \
            || printf 'install.sh: foto install failed; install manually: https://github.com/SONGOKU00mjk/foto\n' >&2
    fi

    if ((WITH_IORORI)); then
        if command -v irori >/dev/null 2>&1; then
            printf 'Irori already installed; skipping.\n'
        else
            printf 'Installing Irori (optional)...\n'
            curl -fsSL https://packages.irori.app/install.sh | sh \
                || printf 'install.sh: Irori install failed; see https://github.com/irori-app/irori\n' >&2
        fi
    fi
}

if ((INSTALL_DEPS)); then
    install_deps
else
    printf 'Skipping dependency installation (--no-deps).\n'
fi

# ---------------------------------------------------------------------------
# Backup and install configs
# ---------------------------------------------------------------------------
backup() {
    local src="$1" rel
    [[ -e "$src" || -L "$src" ]] || return 0
    rel="${src#"$HOME"/}"
    mkdir -p "$BACKUP/$(dirname "$rel")"
    cp -a "$src" "$BACKUP/$rel"
}

mkdir -p "$BIN_DIR" \
    "$CONFIG_HOME/niri/rice/current" "$CONFIG_HOME/niri/rice/state" \
    "$CONFIG_HOME/waybar/modules" "$CONFIG_HOME/waybar/rice" "$CONFIG_HOME/waybar/scripts" \
    "$CONFIG_HOME/mako/rice" "$CONFIG_HOME/foto/rice" \
    "$CONFIG_HOME/foot"

for f in \
    "$CONFIG_HOME/niri/config.kdl" \
    "$CONFIG_HOME/niri/config.d" \
    "$CONFIG_HOME/waybar/config.jsonc" \
    "$CONFIG_HOME/waybar/style.css" \
    "$CONFIG_HOME/waybar/modules/left.jsonc" \
    "$CONFIG_HOME/waybar/modules/center.jsonc" \
    "$CONFIG_HOME/waybar/modules/right.jsonc" \
    "$CONFIG_HOME/mako/config" \
    "$CONFIG_HOME/foto/config.toml" \
    "$CONFIG_HOME/foot/foot.ini" \
    "$CONFIG_HOME/gtk-3.0/settings.ini" \
    "$CONFIG_HOME/gtk-4.0/settings.ini"; do
    backup "$f"
done
for f in "$CONFIG_HOME/gtk-4.0/gtk.css" "$CONFIG_HOME/gtk-4.0/gtk-dark.css" "$CONFIG_HOME/gtk-4.0/assets"; do
    [[ -L "$f" ]] && backup "$f"
done

install -m 0755 "$SRC/bin/rice" "$BIN_DIR/rice"
install -m 0755 "$SRC/bin/rice-menu" "$BIN_DIR/rice-menu"
install -m 0755 "$SRC/bin/screenshot-region" "$BIN_DIR/screenshot-region"

rm -rf "$CONFIG_HOME/niri/rice/themes" "$CONFIG_HOME/niri/rice/animations"
cp -a "$SRC/niri/rice/themes" "$CONFIG_HOME/niri/rice/themes"
cp -a "$SRC/niri/rice/animations" "$CONFIG_HOME/niri/rice/animations"

cp -a "$SRC/waybar/config.jsonc" "$CONFIG_HOME/waybar/config.jsonc"
cp -a "$SRC/waybar/style.css" "$CONFIG_HOME/waybar/style.css"
cp -a "$SRC/waybar/modules/left.jsonc" "$CONFIG_HOME/waybar/modules/left.jsonc"
cp -a "$SRC/waybar/modules/center.jsonc" "$CONFIG_HOME/waybar/modules/center.jsonc"
cp -a "$SRC/waybar/modules/right.jsonc" "$CONFIG_HOME/waybar/modules/right.jsonc"
cp -a "$SRC/waybar/rice/modules.css" "$CONFIG_HOME/waybar/rice/modules.css"
install -m 0755 "$SRC/waybar/scripts/niri-layout.py" "$CONFIG_HOME/waybar/scripts/niri-layout.py"
install -m 0755 "$SRC/waybar/scripts/toggle_network.sh" "$CONFIG_HOME/waybar/scripts/toggle_network.sh"

cp -a "$SRC/niri/config.kdl" "$CONFIG_HOME/niri/config.kdl"
rm -rf "$CONFIG_HOME/niri/config.d"
cp -a "$SRC/niri/config.d" "$CONFIG_HOME/niri/config.d"
cp -a "$SRC/mako/config" "$CONFIG_HOME/mako/config"
cp -a "$SRC/foto/config.toml" "$CONFIG_HOME/foto/config.toml"
cp -a "$SRC/foot/foot.ini" "$CONFIG_HOME/foot/foot.ini"

theme_id="$(head -n 1 "$CONFIG_HOME/niri/rice/state/theme" 2>/dev/null || true)"
[[ -n "$theme_id" && -f "$CONFIG_HOME/niri/rice/themes/$theme_id/meta" ]] || theme_id="$DEFAULT_THEME"
[[ -f "$CONFIG_HOME/niri/rice/themes/$theme_id/meta" ]] || theme_id="mocha"
anim_id="$(head -n 1 "$CONFIG_HOME/niri/rice/state/animation" 2>/dev/null || true)"
[[ -n "$anim_id" && -f "$CONFIG_HOME/niri/rice/animations/$anim_id.kdl" ]] || anim_id="$DEFAULT_ANIMATION"
[[ -f "$CONFIG_HOME/niri/rice/animations/$anim_id.kdl" ]] || anim_id="default"

cp -f "$CONFIG_HOME/niri/rice/themes/$theme_id/niri.kdl" \
    "$CONFIG_HOME/niri/rice/current/theme.kdl"
cp -f "$CONFIG_HOME/niri/rice/animations/$anim_id.kdl" \
    "$CONFIG_HOME/niri/rice/current/animation.kdl"

# Install bundled theme wallpapers without overwriting user files.
mkdir -p "$HOME/Pictures/Wallpapers"
for wp_file in "$SRC"/wallpapers/*; do
    [[ -f "$wp_file" ]] || continue
    wp_dest="$HOME/Pictures/Wallpapers/$(basename "$wp_file")"
    [[ -e "$wp_dest" ]] || cp -a "$wp_file" "$wp_dest"
done

"$BIN_DIR/rice" theme set "$theme_id" --no-wallpaper
"$BIN_DIR/rice" animation set "$anim_id"

wp="$(head -n 1 "$CONFIG_HOME/niri/rice/state/wallpaper" 2>/dev/null || true)"
if [[ -z "$wp" || ! -f "$wp" ]]; then
    wp="$(sed -n 's/^wallpaper=//p' "$CONFIG_HOME/niri/rice/themes/$theme_id/meta" | head -n 1)"
    case "$wp" in
        "~/"*) wp="$HOME/${wp#\~/}" ;;
        /*) ;;
        ?*) wp="$HOME/Pictures/Wallpapers/$wp" ;;
    esac
fi
if [[ -n "$wp" && -f "$wp" ]]; then
    "$BIN_DIR/rice" wallpaper apply "$wp"
fi

if pgrep -x waybar >/dev/null 2>&1; then
    pkill -x waybar >/dev/null 2>&1 || true
    sleep 0.4
    setsid waybar >/dev/null 2>&1 < /dev/null &
fi
if pgrep -x mako >/dev/null 2>&1; then
    makoctl reload >/dev/null 2>&1 || true
fi

printf '\nNiri RICE installed.\n'
printf '  theme:     %s\n' "$theme_id"
printf '  animation: %s\n' "$anim_id"
printf '  backup:    %s\n' "$BACKUP"
printf '\nBindings: Mod+Shift+T themes · Mod+Shift+A animations · Mod+Shift+W wallpapers\n'
printf 'CLI:      rice status | rice theme list | rice animation list\n'
