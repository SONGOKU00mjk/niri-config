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

# Locate the repository. A local clone is used in place, so edits in the clone
# are live immediately. When piped through curl, keep a persistent copy under
# ~/.local/share so the config symlinks have a stable source to point at.
SRC_ARG="$(set +u; printf '%s' "${BASH_SOURCE[0]:-}")"
[[ -n "$SRC_ARG" ]] || SRC_ARG="$0"
SRC_DIR="$(cd -- "$(dirname -- "$SRC_ARG")" 2>/dev/null && pwd || true)"
INSTALL_DIR="${NIRI_CONFIG_DIR:-$HOME/.local/share/niri-config}"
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
    # Keep runtime state when refreshing the persistent source copy.
    if [[ -d "$INSTALL_DIR/niri/rice" ]]; then
        for d in state current; do
            [[ -d "$INSTALL_DIR/niri/rice/$d" ]] || continue
            mkdir -p "$TMP_DIR/niri-config-main/niri/rice"
            rm -rf "$TMP_DIR/niri-config-main/niri/rice/$d"
            cp -a "$INSTALL_DIR/niri/rice/$d" "$TMP_DIR/niri-config-main/niri/rice/$d"
        done
    fi
    for f in mpv/memo-history.jsonl mpv/ytsub_cache_dir mpv/subtitles; do
        [[ -e "$INSTALL_DIR/$f" ]] || continue
        mkdir -p "$TMP_DIR/niri-config-main/$(dirname -- "$f")"
        rm -rf "$TMP_DIR/niri-config-main/$f"
        cp -a "$INSTALL_DIR/$f" "$TMP_DIR/niri-config-main/$f"
    done
    rm -rf "$INSTALL_DIR"
    mkdir -p "$(dirname -- "$INSTALL_DIR")"
    mv "$TMP_DIR/niri-config-main" "$INSTALL_DIR"
    SRC="$INSTALL_DIR"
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

detect_os() {
    OS_ID="unknown"
    OS_LIKE=""
    OS_NAME="Linux"
    if [[ -r /etc/os-release ]]; then
        # shellcheck disable=SC1091
        . /etc/os-release
        OS_ID="${ID:-unknown}"
        OS_LIKE="${ID_LIKE:-}"
        OS_NAME="${PRETTY_NAME:-${NAME:-$OS_ID}}"
    fi

    DISTRO_FAMILY=""
    case " $OS_ID $OS_LIKE " in
        *" arch "*|*" manjaro "*|*" endeavouros "*|*" cachyos "*|*" garuda "*) DISTRO_FAMILY="arch" ;;
        *" debian "*|*" ubuntu "*|*" linuxmint "*|*" pop "*|*" kali "*) DISTRO_FAMILY="debian" ;;
        *" fedora "*|*" rhel "*|*" centos "*|*" rocky "*|*" alma "*|*" nobara "*) DISTRO_FAMILY="fedora" ;;
        *" opensuse "*|*" suse "*|*" sles "*) DISTRO_FAMILY="suse" ;;
        *" alpine "*) DISTRO_FAMILY="alpine" ;;
        *" void "*) DISTRO_FAMILY="void" ;;
    esac

    PKG_MANAGER=""
    for candidate in pacman apt-get dnf zypper apk xbps-install; do
        if command -v "$candidate" >/dev/null 2>&1; then
            PKG_MANAGER="$candidate"
            break
        fi
    done
    if [[ -z "$DISTRO_FAMILY" ]]; then
        case "$PKG_MANAGER" in
            pacman) DISTRO_FAMILY="arch" ;;
            apt-get) DISTRO_FAMILY="debian" ;;
            dnf) DISTRO_FAMILY="fedora" ;;
            zypper) DISTRO_FAMILY="suse" ;;
            apk) DISTRO_FAMILY="alpine" ;;
            xbps-install) DISTRO_FAMILY="void" ;;
        esac
    fi
    # Prefer the package manager native to the detected distro family.
    local preferred=""
    case "$DISTRO_FAMILY" in
        arch) preferred="pacman" ;;
        debian) preferred="apt-get" ;;
        fedora) preferred="dnf" ;;
        suse) preferred="zypper" ;;
        alpine) preferred="apk" ;;
        void) preferred="xbps-install" ;;
    esac
    if [[ -n "$preferred" ]] && command -v "$preferred" >/dev/null 2>&1; then
        PKG_MANAGER="$preferred"
    fi
}

install_deps() {
    local -a missing=()
    local cmd pkg pm family

    detect_os
    pm="$PKG_MANAGER"
    family="$DISTRO_FAMILY"
    printf 'Detected OS: %s (%s)\n' "$OS_NAME" "${family:-unknown}"

    need() {
        cmd="$1"; pkg="$2"
        command -v "$cmd" >/dev/null 2>&1 || missing+=("$pkg")
    }

    case "$family" in
        arch)
            need niri niri
            need waybar waybar
            need mako mako
            need foot foot
            need python3 python
            need wl-copy wl-clipboard
            need notify-send libnotify
            need gsettings glib2
            need cliphist cliphist
            need playerctl playerctl
            need mpv mpv
            need nvim neovim
            ;;
        debian)
            need niri niri
            need waybar waybar
            need mako mako-notifier
            need foot foot
            need python3 python3
            need wl-copy wl-clipboard
            need notify-send libnotify-bin
            need gsettings libglib2.0-bin
            need cliphist cliphist
            need playerctl playerctl
            need mpv mpv
            need nvim neovim
            ;;
        fedora)
            need niri niri
            need waybar waybar
            need mako mako
            need foot foot
            need python3 python3
            need wl-copy wl-clipboard
            need notify-send libnotify
            need gsettings glib2
            need cliphist cliphist
            need playerctl playerctl
            need mpv mpv
            need nvim neovim
            ;;
        suse)
            need niri niri
            need waybar waybar
            need mako mako
            need foot foot
            need python3 python3
            need wl-copy wl-clipboard
            need notify-send libnotify-tools
            need gsettings glib2-tools
            need cliphist cliphist
            need playerctl playerctl
            need mpv mpv
            need nvim neovim
            ;;
        alpine)
            need niri niri
            need waybar waybar
            need mako mako
            need foot foot
            need python3 python3
            need wl-copy wl-clipboard
            need notify-send libnotify
            need gsettings glib
            need cliphist cliphist
            need playerctl playerctl
            need mpv mpv
            need nvim neovim
            ;;
        void)
            need niri niri
            need waybar waybar
            need mako mako
            need foot foot
            need python3 python3
            need wl-copy wl-clipboard
            need notify-send libnotify
            need gsettings glib
            need cliphist cliphist
            need playerctl playerctl
            need mpv mpv
            need nvim neovim
            ;;
        *)
            printf 'install.sh: distro not recognised (%s); skipping system package installation.\n' "$OS_NAME" >&2
            printf 'install.sh: install niri, waybar, mako, foot, python3, wl-clipboard, libnotify, cliphist, playerctl, mpv and neovim manually.\n' >&2
            ;;
    esac

    if ((${#missing[@]})); then
        if [[ -z "$pm" ]]; then
            printf 'install.sh: no supported package manager found; install these packages manually: %s\n' "${missing[*]}" >&2
        else
            printf 'Installing missing packages via %s: %s\n' "$pm" "${missing[*]}"
            if [[ "$pm" == "apt-get" ]]; then
                run_root apt-get update || true
            fi
            for pkg in "${missing[@]}"; do
                case "$pm" in
                    pacman) run_root pacman -S --needed --noconfirm "$pkg" ;;
                    apt-get) run_root apt-get install -y "$pkg" ;;
                    dnf) run_root dnf install -y "$pkg" ;;
                    zypper) run_root zypper --non-interactive install "$pkg" ;;
                    apk) run_root apk add "$pkg" ;;
                    xbps-install) run_root xbps-install -Sy -y "$pkg" ;;
                    *) return 1 ;;
                esac || printf 'install.sh: could not install %s; continuing.\n' "$pkg" >&2
            done
        fi
    elif [[ -n "$family" ]]; then
        printf 'All core system packages are already installed.\n'
    fi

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

    local -a still_missing=()
    for cmd in niri waybar mako foot wally foto wl-copy notify-send gsettings cliphist playerctl mpv nvim; do
        command -v "$cmd" >/dev/null 2>&1 || still_missing+=("$cmd")
    done
    if ((${#still_missing[@]})); then
        printf 'install.sh: still missing commands: %s\n' "${still_missing[*]}" >&2
        printf '  Niri install guide: https://github.com/YaLTeR/niri/wiki/Getting-Started\n' >&2
    fi
}

if ((INSTALL_DEPS)); then
    install_deps
else
    printf 'Skipping dependency installation (--no-deps).\n'
fi

# ---------------------------------------------------------------------------
# Backup and install configs
# The repo IS the live config: symlink each config dir and binary instead of
# copying, so there is a single source of truth and no manual syncing.
# ---------------------------------------------------------------------------
backup() {
    local src="$1" rel
    [[ -e "$src" || -L "$src" ]] || return 0
    rel="${src#"$HOME"/}"
    mkdir -p "$BACKUP/$(dirname "$rel")"
    cp -a "$src" "$BACKUP/$rel"
}

# Runtime state the user already picked survives the switch to symlinks.
prev_theme="$(head -n 1 "$CONFIG_HOME/niri/rice/state/theme" 2>/dev/null || true)"
prev_anim="$(head -n 1 "$CONFIG_HOME/niri/rice/state/animation" 2>/dev/null || true)"
prev_wallpaper="$(head -n 1 "$CONFIG_HOME/niri/rice/state/wallpaper" 2>/dev/null || true)"

for f in "$CONFIG_HOME/gtk-3.0/settings.ini" "$CONFIG_HOME/gtk-4.0/settings.ini"; do
    backup "$f"
done
for f in "$CONFIG_HOME/gtk-4.0/gtk.css" "$CONFIG_HOME/gtk-4.0/gtk-dark.css" "$CONFIG_HOME/gtk-4.0/assets"; do
    [[ -L "$f" ]] && backup "$f"
done

mkdir -p "$BIN_DIR" "$CONFIG_HOME"
link_path() {
    local src="$1" dst="$2"
    [[ -e "$src" ]] || { printf 'install.sh: missing %s\n' "$src" >&2; exit 1; }
    backup "$dst"
    rm -rf "$dst"
    ln -s "$src" "$dst"
    printf '  linked %s -> %s\n' "$dst" "$src"
}

link_path "$SRC/niri"      "$CONFIG_HOME/niri"
link_path "$SRC/waybar"    "$CONFIG_HOME/waybar"
link_path "$SRC/mako"      "$CONFIG_HOME/mako"
link_path "$SRC/foto"      "$CONFIG_HOME/foto"
link_path "$SRC/foot"      "$CONFIG_HOME/foot"
link_path "$SRC/mpv"       "$CONFIG_HOME/mpv"
link_path "$SRC/nvim"      "$CONFIG_HOME/nvim"
link_path "$SRC/bin/rice"       "$BIN_DIR/rice"
link_path "$SRC/bin/rice-menu"  "$BIN_DIR/rice-menu"
# Screenshots now use Niri's built-in tool; drop the old helper on upgrades.
rm -f "$BIN_DIR/screenshot-region"

mkdir -p "$SRC/niri/rice/current" "$SRC/niri/rice/state"

theme_exists() {
    [[ -n "$1" && -f "$SRC/niri/rice/themes/$1/palette" ]] || return 1
    awk -F '\t' -v id="$1" '$1 == id { found=1 } END { exit !found }' \
        "$SRC/niri/rice/themes/index.tsv"
}
theme_id="$prev_theme"
theme_exists "$theme_id" || theme_id="$DEFAULT_THEME"
theme_exists "$theme_id" || theme_id="mocha"
anim_id="$prev_anim"
[[ -n "$anim_id" && -f "$SRC/niri/rice/animations/$anim_id.kdl" ]] || anim_id="$DEFAULT_ANIMATION"
[[ -f "$SRC/niri/rice/animations/$anim_id.kdl" ]] || anim_id="default"

# Install bundled theme wallpapers without overwriting user files.
mkdir -p "$HOME/Pictures/Wallpapers"
for wp_file in "$SRC"/wallpapers/*; do
    [[ -f "$wp_file" ]] || continue
    wp_dest="$HOME/Pictures/Wallpapers/$(basename "$wp_file")"
    [[ -e "$wp_dest" ]] || cp -a "$wp_file" "$wp_dest"
done

"$BIN_DIR/rice" theme set "$theme_id" --no-wallpaper
"$BIN_DIR/rice" animation set "$anim_id"

wp="$prev_wallpaper"
if [[ -z "$wp" || ! -f "$wp" ]]; then
    wp="$(awk -F '\t' -v id="$theme_id" '$1 == id { print $4; exit }' \
        "$SRC/niri/rice/themes/index.tsv")"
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

printf '\nNiri RICE installed (symlinked to %s).\n' "$SRC"
printf '  theme:     %s\n' "$theme_id"
printf '  animation: %s\n' "$anim_id"
printf '  backup:    %s\n' "$BACKUP"
printf '\nBindings: Mod+Shift+T themes · Mod+Shift+A animations · Mod+Shift+W wallpapers\n'
printf 'CLI:      rice status | rice theme list | rice animation list\n'
