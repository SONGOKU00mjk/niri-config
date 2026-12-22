# Niri RICE

A compact, resource-light [Niri](https://github.com/YaLTeR/niri) desktop setup built around **Foto**, **Waybar**, **Mako**, **Wally**, **Foot**, **mpv** and **Neovim**.

Seven coordinated themes restyle the compositor, bar, notifications, launcher, terminal, GTK apps, icons and wallpaper together. **7 themes** and **20 window animations** (19 from [jgarza9788/niri-animation-collection](https://github.com/jgarza9788/niri-animation-collection) plus Niri's stock motion) switch live without restarting the session.

Everything is plain files plus tiny shell/Python helpers — no daemon, no framework, no background polling. Gaming-friendly defaults include on-demand VRR, game window rules that skip desktop-only compositor effects, and Niri's built-in screenshot tool.

## Screenshots

| Cappuccino | Mocha |
| --- | --- |
| ![Cappuccino — Foot with fastfetch and btop](screenshots/unixporn-cappuccino.jpg) | ![Mocha — Foot with fastfetch and btop](screenshots/unixporn-mocha.jpg) |
| **Mauve** | **Tokyo Night** |
| ![Mauve — Foot with fastfetch and btop](screenshots/unixporn-mauve.jpg) | ![Tokyo Night — Foot with fastfetch and btop](screenshots/unixporn-tokyo-night.jpg) |
| **Neon Tide** | **Violet Bloom** |
| ![Neon Tide — Foot with fastfetch and btop](screenshots/unixporn-neon-tide.jpg) | ![Violet Bloom — Foot with fastfetch and btop](screenshots/unixporn-violet-bloom.jpg) |
| **Cobalt Noir** | **Foto theme picker** |
| ![Cobalt Noir — Foot with fastfetch and btop](screenshots/unixporn-cobalt-noir.jpg) | ![Foto theme picker](screenshots/picker.jpg) |

Each theme screenshot shows the live Waybar islands, the focused-window accent border, the theme wallpaper, and Foot tiled with fastfetch and btop. The three islands float over the wallpaper with blur; the middle island shows the focused window title. The Foto picker previews themes live and rolls back on `Esc`.

## One-click install

Copy and paste this into a terminal:

```bash
curl -fsSL https://raw.githubusercontent.com/SONGOKU00mjk/niri-config/main/install.sh | bash
```

The installer reads `/etc/os-release` and picks the native package manager (`pacman` on Arch, `apt-get` on Debian/Ubuntu, `dnf` on Fedora, `zypper` on openSUSE, `apk` on Alpine, `xbps-install` on Void). It installs only missing core dependencies, fetches `wally` and `foto` from their official release installers, backs up existing configs, and applies the default theme, animation and wallpaper.

Add the optional Irori game launcher with:

```bash
curl -fsSL https://raw.githubusercontent.com/SONGOKU00mjk/niri-config/main/install.sh | bash -s -- --with-irori
```

---

## Themes

| Id | Name | Mood | Wallpaper | GTK theme / color-scheme | Icons | Accent |
| --- | --- | --- | --- | --- | --- | --- |
| `cappuccino` | Cappuccino | warm cream, cinnamon & caramel latte | `67.jpg` | `adw-gtk3` · `prefer-light` | `Catppuccin-SE` | `#b4582b` |
| `mocha` | Mocha | Catppuccin Mocha · mauve & sapphire dusk | `76.png` | `catppuccin-mocha-mauve-standard+default` · `prefer-dark` | `Catppuccin-SE` | `#cba6f7` |
| `mauve` | Mauve | Frappé lavender, rose & mauve velvet | `81.png` | `catppuccin-mocha-mauve-standard+default` · `prefer-dark` | `Catppuccin-SE` | `#ca9ee6` |
| `tokyo-night` | Tokyo Night | neon midnight blue, cyan & violet | `13.png` | `Tokyonight-Dark` · `prefer-dark` | `Tokyonight-Dark` | `#7aa2f7` |
| `neon-tide` | Neon Tide | electric cyan & orchid neon on deep indigo | `91.png` | `Tokyonight-Dark` · `prefer-dark` | `Tokyonight-Dark` | `#6dd0f2` |
| `violet-bloom` | Violet Bloom | royal violet, orchid & twilight pink | `91.png` | `catppuccin-mocha-mauve-standard+default` · `prefer-dark` | `Catppuccin-SE` | `#b98cff` |
| `cobalt-noir` | Cobalt Noir | midnight cobalt, ice blue & pale lavender | `91.png` | `Tokyonight-Dark` · `prefer-dark` | `Catppuccin-SE` | `#7cc7ff` |

Wallpaper names in `niri/rice/themes/index.tsv` are resolved against `~/Pictures/Wallpapers`; an absolute path (or `~/...`) is also accepted. Pick any other wallpaper with `Mod+Shift+W`, or keep the current wallpaper when switching with `rice theme set <id> --no-wallpaper`.

Each theme is **one palette file** — `niri/rice/themes/<id>/palette` — with all app colors defined once. Shared templates in `niri/rice/templates/` hold the config structure, so adding a theme means adding a palette row to `niri/rice/themes/index.tsv` and a matching palette file, not copying five config files.

`rice theme set` renders the palette through the templates:

- `templates/niri.kdl` → `~/.config/niri/rice/current/theme.kdl` — full `layout` block, accent-gradient border (3px, transparent on inactive windows), overview backdrop (included by Niri; reloaded live)
- `templates/waybar.css` → `~/.config/waybar/rice/colors.css` — written in place so Waybar's `reload_style_on_change` reloads CSS without killing the bar or tray
- `templates/mako.conf` → `~/.config/mako/rice/theme.conf` — notification colors and urgency accents (`makoctl reload`)
- `templates/foto.rasi` → `~/.config/foto/rice/current.rasi` — shared Foto CSS with palette `@define-color` values (loaded on next launch)
- `templates/foot.ini` → `~/.config/foot/rice.ini` — terminal palette, cursor and selection (hot include in Foot)

Palette values are bare hex/rgba strings; `$token` references reuse another palette entry, and templates substitute `{{token}}` placeholders. Theme names, taglines, wallpapers, GTK/icon themes and color-schemes live in `niri/rice/themes/index.tsv`.

GTK/icon themes are applied through `gsettings` and `~/.config/gtk-{3,4}.0/settings.ini`; GTK4 override links (`~/.config/gtk-4.0/{gtk.css,gtk-dark.css,assets}`) are repointed when the selected theme has a `gtk-4.0/` directory.

## Wallpapers

The wallpaper selected by each theme is bundled in [`wallpapers/`](wallpapers/):

| Theme | File |
| --- | --- |
| `cappuccino` | [`wallpapers/67.jpg`](wallpapers/67.jpg) |
| `mocha` | [`wallpapers/76.png`](wallpapers/76.png) |
| `mauve` | [`wallpapers/81.png`](wallpapers/81.png) |
| `tokyo-night` | [`wallpapers/13.png`](wallpapers/13.png) |
| `neon-tide` | [`wallpapers/91.png`](wallpapers/91.png) |
| `violet-bloom` | [`wallpapers/91.png`](wallpapers/91.png) |
| `cobalt-noir` | [`wallpapers/91.png`](wallpapers/91.png) |

`install.sh` copies any missing wallpaper into `~/Pictures/Wallpapers/`; existing files are left untouched. `niri/rice/themes/index.tsv` stores just the basename, resolved by `rice` against that folder.

## Animations

All animations are validated against `niri 26.04` with `niri validate` and symlinked at `~/.config/niri/rice/current/animation.kdl` (included by the Niri config; reloaded live).

| Id | Name | Feel |
| --- | --- | --- |
| `default` | Niri default | Niri's stock smooth spring motion |
| `glide` | glide | soft Apple-like glide, low bounce |
| `bloom` | bloom | spring pop · bloom in, shrink out |
| `blur` | blur | frosted blur open & close |
| `chromatic_edge` | chromatic_edge | expanding prism mask + chromatic edge |
| `dither-glitch` | dither-glitch | dither fade in, glitch out |
| `energize_b_niri` | energize_b | Burn-My-Windows Energize B |
| `fold-window` | fold-window | fold window open & close |
| `glitch_00` | glitch_00 | RGB-split CRT glitch + scanlines |
| `glitch_01` | glitch_01 | digital glitch preset |
| `incinerate` | incinerate | Burn-My-Windows fire burn |
| `mushroom` | mushroom | 8-bit mushroom pop |
| `pixelate` | pixelate | pixelate dissolve |
| `pixel-sort` | pixel-sort | luminance pixel-sort streaks |
| `pop-drop` | pop-drop | pop in · fall & rotate away |
| `prism_fold` | prism_fold | chromatic prism fold |
| `ribbons` | ribbons | flowing ribbon open & close |
| `roll-drop` | roll-drop | roll and drop |
| `smoke` | smoke | smoke dissolve |
| `tv_crt` | tv_crt | CRT television power on/off |

The animation sources come from [jgarza9788/niri-animation-collection](https://github.com/jgarza9788/niri-animation-collection); their MIT license is included at [`niri/rice/animations/LICENSE`](niri/rice/animations/LICENSE).

## Desktop integration

### Waybar

Three floating islands (left / center / right) keep every module and add a live layout badge:

- **Left:** Niri workspaces as circular accent pills, layout badge (`Scrolling` / `Floating` / `Overview`), CPU temperature, GPU temperature
- **Center:** focused window title (`niri/window`)
- **Right:** CPU load, memory, network, pulseaudio, keyboard layout (`niri/language`), clock, tray

The layout badge is a single small Python listener on `niri msg --json event-stream` (`waybar/scripts/niri-layout.py`); it only emits when layout-relevant state changes. No polling, no helper process per refresh.

Styling lives in `waybar/style.css` (imports `rice/colors.css` + `rice/modules.css`). Island geometry, circular workspace pills, hover states and the active-workspace accent all follow the active theme's CSS variables.

### Niri

`niri/config.kdl` is a small entry point that includes the generated theme/animation fragments and modular config files under `config.d/`:

```kdl
include "rice/current/theme.kdl"
include "rice/current/animation.kdl"
include "config.d/input.kdl"
include "config.d/outputs.kdl"
include "config.d/blur.kdl"
include "config.d/general.kdl"
include "config.d/gaming.kdl"
include "config.d/startup.kdl"
include "config.d/window-rules.kdl"
include "config.d/layer-rules.kdl"
include "config.d/binds.kdl"
include "config.d/environment.kdl"
include "config.d/cursor.kdl"
include "config.d/debug.kdl"
```

`config.d/` splits settings by concern: `input.kdl`, `outputs.kdl`, `blur.kdl`, `general.kdl`, `gaming.kdl`, `startup.kdl`, `window-rules.kdl`, `layer-rules.kdl`, `environment.kdl`, `cursor.kdl`, `debug.kdl`. `binds.kdl` includes the per-topic binding files under `config.d/binds/` (`apps`, `rice`, `media`, `focus`, `move`, `workspaces`, `layout`, `system`).

`theme.kdl` owns the whole `layout` block because Niri replaces rather than merges duplicate `layout` blocks across includes; that guarantees the active window always gets its 3px accent-gradient border while inactive windows stay clean.

Live-preview binds:

| Binding | Action |
| --- | --- |
| `Mod+Shift+T` | Theme picker — Foto live preview (Enter applies, Esc reverts) |
| `Mod+Shift+A` | Animation picker — Foto live preview (Enter applies, Esc reverts) |
| `Mod+Shift+W` | Wallpaper browser — Foto images mode, picks go through `rice`/Wally |

Application binds:

| Binding | Launches |
| --- | --- |
| `Mod+T` | `foot` |
| `Mod+A` | `foto` (launcher; `Mod+D` opens clipboard history) |
| `Mod+E` | `nautilus` |
| `Mod+B` | `firefox` |
| `Mod+G` | `irori` (optional — install via [irori-app/irori](https://github.com/irori-app/irori) or `--with-irori`) |

The familiar Niri binds (columns, workspaces 1–9, column width presets, overview `Mod+O`, fullscreen `Mod+Shift+F`, volume/media keys, screenshots with `Print`, `Super+Alt+L` swaylock, etc.) are kept. `Print`, `Ctrl+Print` and `Alt+Print` use Niri's built-in region/screen/window screenshot actions. Terminals and Foto share the rounded, blurred window/layer rules.

### Gaming

- **VRR:** outputs use on-demand VRR; game windows (Steam native titles, Proton/Wine `.exe` windows, Lutris, Heroic, Gamescope) always enable it, and mpv enables it only while actively playing fullscreen (its companion profile temporarily changes the Wayland app-id to `mpv-vrr`; windowed/PiP playback never pins the desktop refresh rate). `debug { skip-cursor-only-updates-during-vrr }` avoids cursor-only refreshes while VRR is active.
- **Game window rules (`config.d/gaming.kdl`):** games bypass desktop-only compositor effects — no rounded-corner clipping, focus ring/border, shadow or blur.
- **mpv VRR companion profile:** bundled in [`mpv/mpv.conf`](mpv/mpv.conf) (`wayland-app-id=mpv`) and [`mpv/profiles.conf`](mpv/profiles.conf):

  ```ini
  [vrr-fullscreen]
  profile-restore=copy
  profile-cond=fullscreen and not pause and not p["idle-active"] and not p["eof-reached"]
  wayland-app-id=mpv-vrr
  ```

  Keep `video-sync=audio` and `interpolation=no`: `video-sync=audio` follows Wayland presentation feedback and lets VRR match each frame's exact duration, while `display-resample` assumes a fixed refresh clock and drifts under VRR.
- **Environment:** `mesa_glthread "true"` enables threaded OpenGL dispatch for Mesa/AMD games; the config already prefers Wayland and Xwayland satellite handling via Niri.
- **Screenshots:** Niri's built-in tool handles region (`Print`), screen (`Ctrl+Print`) and window (`Alt+Print`) captures; screenshots are written to `~/Pictures/Screenshots/` by `screenshot-path`.

At login, `rice wallpaper-restore` starts or reuses the Wally daemon and restores the saved wallpaper, falling back to the active theme's default.

### Mako

Base config `mako/config` sets layout/font/position and ends with `include=~/.config/mako/rice/theme.conf`, so theme palette, border, radius and urgency accents are live-reloaded via `makoctl reload`. Notifications use solid, opaque theme colors and are intentionally not blurred.

### Foto

- **Default look:** `foto/config.toml` points `theme_rasi` at `~/.config/foto/rice/current.rasi` (rendered by `rice theme set`; takes effect on next launch).
- **Script picker:** `[script] command = "$HOME/.local/bin/rice-menu"` gives Foto script mode a live-preview picker. The active row is star-marked and pinned to the top; arrow keys preview immediately, Enter commits, Esc rolls back both the theme and its wallpaper.
- **Wallpaper browser:** `[wallpaper] command = "$HOME/.local/bin/rice wallpaper apply {path}"` routes picks through `rice` so Wally cross-fades and the choice persists across theme switches and logins.
- **Modes:** `drun`, `images`, `script` (`Tab` / `Shift+Tab` cycle; wallpaper opens with `foto wallpaper`).

### Foot & GTK

- **Foot:** `foot/foot.ini` hot-includes `~/.config/foot/rice.ini` (the only terminal config shipped).
- **GTK:** `gsettings` (`gtk-theme`, `color-scheme`, `icon-theme`) plus GTK3/GTK4 `settings.ini` and GTK4 override symlinks are updated by `rice theme set`, so newly launched GTK apps match.

### mpv

The full `~/.config/mpv/` setup is tracked under [`mpv/`](mpv/) and copied there by the installer:

- `mpv.conf` / `profiles.conf` — smooth VRR fullscreen playback (`video-sync=audio`, `interpolation=no`, `vo=gpu-next`, Vulkan, `hwdec=auto`) with anime shader profiles, debanding, subtitle styling and the `[vrr-fullscreen]` companion profile used by Niri's `^mpv-vrr$` window rule.
- `input.conf` — custom keybinds wired to uosc and the bundled scripts.
- `scripts/`, `script-opts/` — uosc, thumbfast, quality-menu, evafast, memo, yt-dlp subtitles (`ytsub`), SponsorBlock, reload, cycle-commands and custom shader helpers.
- `shaders/` — bundled shader collections (CuNNy, SSim, CfL, Anime4K, Ani4Kv2/AniSD, ArtCNN, ACNet, RAVU, NNEDI3, CAS/FSR/NVScaler, denoise/sharpen helpers).
- `fonts/` — OSD/uosc fonts used by the config.
- Runtime history/cache (`mpv/memo-history.jsonl`, `mpv/ytsub_cache_dir/`, `mpv/subtitles/`) stays inside the checkout but is gitignored.

### Neovim

The LazyVim-based `~/.config/nvim/` setup is tracked under [`nvim/`](nvim/) and copied there by the installer:

- `init.lua` + `lua/config/{lazy,options,keymaps,autocmds}.lua` — LazyVim bootstrap and personal overrides.
- `lua/plugins/catppuccin.lua` — Catppuccin Mocha (mauve accent) colorscheme for LazyVim.
- `lazy-lock.json` — pinned plugin revisions; `lazyvim.json` and `stylua.toml` complete the setup. The unused LazyVim starter example, README and nested-repo `.gitignore` were removed.

Plugins install into Neovim's data directory (`~/.local/share/nvim/lazy/`) on first launch, so the config directory itself stays tiny and easy to share.

## CLI

```sh
rice status                        # active theme, animation, wallpaper
rice theme current                 # print active theme id
rice theme list                    # id <TAB> name <TAB> tagline
rice theme set mocha [--no-wallpaper]
rice theme next | prev             # cycle in order
rice animation current | list
rice animation set glide
rice animation next | prev
rice menu themes                   # same picker as Mod+Shift+T
rice menu animations               # same picker as Mod+Shift+A
rice wallpaper apply ~/Pictures/Wallpapers/13.png
rice wallpaper-restore             # daemon + saved wallpaper (login hook)
```

State is plain text under `~/.config/niri/rice/state/` (`theme`, `animation`, `wallpaper`, picker anchors); swap themes or animations by editing those files or via the CLI.

## Install

### Requirements

The installer detects the OS and installs missing core packages automatically on Arch, Debian/Ubuntu, Fedora, openSUSE, Alpine and Void. In short you need:

- `niri` (26.04 tested), `waybar` (0.16 tested), `mako`, `foot`, `foto`, `wally`, `mpv`, `neovim`
- `wl-clipboard`, `libnotify`, `cliphist`, `playerctl` (screenshots use Niri's built-in tool — no `slurp`/`grim`)
- `python3` (Waybar layout badge), `glib2`/`gsettings` (`glib2` or `libglib2.0-bin`)
- Optional: `irori` — a game launcher (not required by the desktop; install it from [irori-app/irori](https://github.com/irori-app/irori) or with `--with-irori`)
- Optional GTK themes/icons used by the palettes: `adw-gtk3`, `Tokyonight-Dark`, `Catppuccin-SE`, `catppuccin-mocha-mauve-standard+default`
- Optional fonts: `JetBrainsMono Nerd Font`, `ComicShannsMono Nerd Font`
- Wallpapers: the theme wallpapers are bundled in [`wallpapers/`](wallpapers/) and installed to `~/Pictures/Wallpapers/` if not already present (edit `niri/rice/themes/index.tsv` or use the wallpaper browser for alternatives)

> `wally` and `foto` are installed through their official one-line installers from
> [SONGOKU00mjk/WALLY](https://github.com/SONGOKU00mjk/WALLY) and
> [SONGOKU00mjk/foto](https://github.com/SONGOKU00mjk/foto). `niri` itself depends
> on your distro's availability (Arch has it in the main repos; other distros may
> need a third-party repo or build). `irori` is never installed unless you pass
> `--with-irori`, and it uses Irori's own official installer
> (`https://packages.irori.app/install.sh`).

### Run the installer

One line, no clone needed:

```bash
curl -fsSL https://raw.githubusercontent.com/SONGOKU00mjk/niri-config/main/install.sh | bash
```

From a clone, with optional flags:

```bash
git clone https://github.com/SONGOKU00mjk/niri-config.git
cd niri-config
./install.sh                    # configs + auto-install missing dependencies
./install.sh --no-deps          # configs only, skip dependency install
./install.sh --with-irori       # also install Irori via its official installer
```

The installer:

1. Installs missing core dependencies via your package manager, plus `wally`/`foto` via their official installers (skip with `--no-deps`).
2. Optionally installs Irori with its official installer when `--with-irori` is given.
3. Backs up replaced config files to `~/.config/niri-rice-backup-<timestamp>/`.
4. Copies the repo's `niri/`, `waybar/`, `mako/`, `foto/`, `foot/`, `mpv/` and `nvim/` directories into `~/.config/`, and `bin/{rice,rice-menu}` into `~/.local/bin/`. The installed files are real files, so the desktop does not depend on the checkout or an external drive. After editing the repo, re-run `./install.sh --no-deps` to copy the changes.
5. Copies the bundled wallpapers to `~/Pictures/Wallpapers/` without overwriting existing files.
6. Renders the saved or default theme (`mocha`) palette through the templates and links the animation (`glide`) inside `~/.config/niri/rice/current/` before any reload (safe for live reload).
7. Applies the saved or theme-default wallpaper through Wally, reloads Mako, and cleanly restarts a running Waybar (its config shape changed).

Overrides: `DEFAULT_THEME=mauve DEFAULT_ANIMATION=tv_crt ./install.sh`. Existing state is preserved on re-run; remove `~/.config/niri/rice/state/` to return to installer defaults.

A local clone is only the source for that install run; piped installs extract the release to a temporary directory and clean it up afterwards. Nothing under `/mnt`, the checkout or `~/.local/share/niri-config` is required after installation. Runtime state and generated files live under `~/.config` (`niri/rice/{current,state}/`, `waybar/rice/colors.css`, `mako/rice/`, `foto/rice/`, `foot/rice.ini`, `mpv/memo-history.jsonl`, `mpv/ytsub_cache_dir/`, `mpv/subtitles/`) and are preserved across reinstalls. The repo's `.gitignore` still lists those paths so a development checkout stays clean.

After installation, verify:

```bash
niri validate -c ~/.config/niri/config.kdl
rice status
./tests/rice-smoke.sh   # render/switch every theme in an isolated temp config
```

If Niri was already running when you installed the copied configs, the installer reloads it; you can also run `niri msg action load-config-file` manually. The startup `rice wallpaper-restore` and `waybar` entries take effect at next login (the installer starts/restarts them for the current session).

### Machine-specific settings

Adjust these after cloning for your hardware:

- `niri/config.d/outputs.kdl` → `output "DP-1" { mode "1920x1080@179.998" ... }`
- `niri/config.d/input.kdl` → keyboard layouts (`us,ara`); `niri/config.d/cursor.kdl` → `xcursor-theme` (`Bibata-Modern-Ice`)
- `waybar/modules/left.jsonc` → `temperature#cpu` / `temperature#gpu` (`hwmon-name`: `k10temp`, `amdgpu`)
- `waybar/modules/right.jsonc` → `network.interface` (`enp10s0`) and `niri/language` formats (`EN` / `AR`)
- `niri/rice/themes/index.tsv` → theme order, tagline, wallpaper filename and GTK/icon theme names; `niri/rice/themes/*/palette` → colors
- `mpv/mpv.conf`, `mpv/profiles.conf` → display mode / shader / VRR profile tuning (`screenshot-dir`, `ytdl-format`, etc.)
- `nvim/lua/plugins/catppuccin.lua` → editor colorscheme/accent if you want to match a different theme

The configuration assumes a Wayland session with `mako`, `waybar`, `wally`, `foto`, and `rice` (the Niri binds call `~/.local/bin/rice` directly; screenshots use Niri's built-in actions).

## File layout

```
niri-config/
├── install.sh
├── bin/
│   ├── rice                 # theme/animation/wallpaper/GTK/Waybar/Mako switcher
│   └── rice-menu            # Foto script-mode live preview picker
├── niri/
│   ├── config.kdl           # entry point; includes rice/current/* and config.d/*
│   ├── config.d/
│   │   ├── input.kdl        # keyboard, focus-follows-mouse
│   │   ├── outputs.kdl      # display mode + VRR
│   │   ├── blur.kdl         # blur quality
│   │   ├── general.kdl      # prefer-no-csd, screenshot path
│   │   ├── gaming.kdl       # game VRR + skip compositor effects for games
│   │   ├── startup.kdl      # mako, waybar, clipboard, wallpaper restore
│   │   ├── window-rules.kdl # PiP, rounded corners, Foot blur, mpv VRR
│   │   ├── layer-rules.kdl  # Foto, Waybar, Mako, Wally
│   │   ├── environment.kdl  # Wayland app env vars + mesa_glthread
│   │   ├── cursor.kdl       # cursor theme + size
│   │   ├── debug.kdl        # VRR cursor debug flag
│   │   ├── binds.kdl        # includes binds/*.kdl
│   │   └── binds/           # apps, rice, media, focus, move, workspaces, layout, system
│   └── rice/
│       ├── themes/          # one palette per theme + index.tsv metadata
│       ├── templates/       # shared niri/waybar/mako/foto/foot config templates
│       └── animations/      # 19 community animations + default.kdl, meta.tsv, MIT LICENSE
├── waybar/
│   ├── config.jsonc
│   ├── modules/{left,center,right}.jsonc
│   ├── style.css
│   ├── rice/modules.css
│   └── scripts/{niri-layout.py,toggle_network.sh}
├── wallpapers/              # bundled theme wallpapers: 13.png, 67.jpg, 76.png, 81.png, 91.png
├── mako/config
├── foto/config.toml
├── foot/foot.ini
├── mpv/
│   ├── mpv.conf             # VRR-safe playback, gpu-next/Vulkan, deband, subtitles
│   ├── profiles.conf        # shader profiles + [vrr-fullscreen] app-id toggle
│   ├── input.conf           # uosc + script keybinds
│   ├── scripts/             # uosc, thumbfast, quality-menu, evafast, memo, ytsub, ...
│   ├── script-opts/         # per-script settings
│   ├── shaders/             # bundled upscaler/denoise/sharpen shader collections
│   └── fonts/               # OSD/subtitle/uosc fonts
├── nvim/
│   ├── init.lua             # LazyVim bootstrap
│   ├── lua/config/          # lazy, options, keymaps, autocmds
│   ├── lua/plugins/         # catppuccin colorscheme + plugin overrides
│   └── lazy-lock.json       # pinned plugin revisions
├── tests/
│   └── rice-smoke.sh        # isolated theme render/switch/rollback smoke test
└── screenshots/             # per-theme Foot + fastfetch + btop shots and picker preview
```

Installed layout (real files copied from the checkout):

```
~/.local/bin/{rice,rice-menu}          copies of <checkout>/bin/{rice,rice-menu}
~/.config/niri                         copy of <checkout>/niri
~/.config/waybar                       copy of <checkout>/waybar
~/.config/mako                         copy of <checkout>/mako
~/.config/foto                         copy of <checkout>/foto
~/.config/foot                         copy of <checkout>/foot
~/.config/mpv                          copy of <checkout>/mpv
~/.config/nvim                         copy of <checkout>/nvim
```

Runtime files inside ~/.config (preserved across reinstalls):

```
~/.config/niri/rice/current/theme.kdl          rendered from active theme palette + templates/niri.kdl
~/.config/niri/rice/current/animation.kdl      symlink to active animation
~/.config/niri/rice/state/{theme,animation,wallpaper} -> saved selections
~/.config/waybar/rice/colors.css               rendered from templates/waybar.css (written in place)
~/.config/mako/rice/theme.conf, ~/.config/foto/rice/current.rasi, ~/.config/foot/rice.ini -> rendered theme files
~/.config/mpv/{memo-history.jsonl,ytsub_cache_dir,subtitles} -> mpv runtime history/cache
```

## Notes & uninstall

- **Foto .rasi timing:** Foto loads its `.rasi` once at launch. `rice theme set` writes the new `current.rasi` immediately; the next Foto window uses it. (The picker itself previews colors by applying the theme live to Niri/Waybar/Mako/terminal/wallpaper.)
- **Waybar reload:** `rice theme set` never sends `SIGUSR2`; it rewrites `colors.css` in place and relies on `reload_style_on_change`, preserving tray/SNI registrations. Only `install.sh` restarts Waybar because the module layout changes.
- **Wally:** switching themes uses `wally set -m fill --transition fade --duration 350`; if no daemon is reachable, `rice` starts one detached.
- **Uninstall:** restore the files you want from the latest `~/.config/niri-rice-backup-*`, remove the copied configs in `~/.config/{niri,waybar,mako,foto,foot,mpv,nvim}` and `~/.local/bin/{rice,rice-menu}`, then reload with `niri msg action load-config-file`.

## Credits & license

- **This repository and its config/scripts:** GNU General Public License v3.0 or later (`GPL-3.0-or-later`) — see [`LICENSE`](LICENSE).
- **Animation presets:** [jgarza9788/niri-animation-collection](https://github.com/jgarza9788/niri-animation-collection), MIT (Justin Garza) — separate notice at [`niri/rice/animations/LICENSE`](niri/rice/animations/LICENSE); this third-party MIT notice remains as required.
- **Niri:** [YaLTeR/niri](https://github.com/YaLTeR/niri) (GPL-3.0).
- **Foto** and **Wally:** separate projects by SONGOKU00mjk, installed from their own repositories under their own licenses.
- **Irori (optional):** [irori-app/irori](https://github.com/irori-app/irori), GPL-3.0-or-later; not bundled or required by this repo.
- **mpv scripts, shaders and fonts:** bundled third-party components (uosc, thumbfast, quality-menu, evafast, memo, ytsub, SponsorBlock minimal, reload, cycle-commands, CuNNy, SSim, CfL, Anime4K, Ani4Kv2/AniSD, ArtCNN, ACNet, RAVU, NNEDI3 and others) remain under their respective upstream licenses; see the header comments in each file. The `mpv/` configuration files are GPL-3.0-or-later like the rest of this repo.
- **Neovim config:** derived from [LazyVim/starter](https://github.com/LazyVim/starter) (Apache-2.0, license retained at [`nvim/LICENSE`](nvim/LICENSE)); plugins referenced in `lazy-lock.json` and Catppuccin keep their own upstream licenses.
- Catppuccin, Tokyo Night, adw-gtk3 and the icon themes belong to their respective authors.
