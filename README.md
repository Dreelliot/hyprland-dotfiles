# Arch + Hyprland dotfiles

MSI Crosshair 16 (Intel Core i7-13620H + NVIDIA RTX 4070 Max-Q, hybrid graphics), Arch Linux,
systemd-boot, ly, Hyprland with a **Lua** config (`hypr/hyprland.lua`), eww bar and panel,
One Dark everywhere, font FiraCode Nerd Font.

This rice was inspired by **[Athena eww](https://github.com/haikal-hakim/athena-eww)** by
**Muhammad Haikal Hakim**; see Credits below.

Usually docked to an **LG ULTRAGEAR+ 45" OLED 5K2K** (5120x2160@165) over USB-C.
The laptop screen and the monitor are **never used together**.

---

## Components

| Piece | Choice | Notes |
|---|---|---|
| Login | ly (`ly@tty2`) | tty1 stays a plain login as a fallback |
| Compositor | Hyprland, Lua config | many online examples use the old `hyprland.conf` syntax; Lua dispatch is `hyprctl dispatch 'hl.dsp....'` |
| Bar, panel, popups | eww | started from the Athena eww setup, heavily reworked (see eww below) |
| Launcher | rofi (`Super+R`) | One Dark: `rofi/config.rasi` imports `themes/onedark.rasi` |
| Notifications | dunst + rofi notification center | One Dark, Tela-circle-dark icons; history of 50 |
| Auth agent | hyprpolkitagent | Qt, not themed yet |
| Portals | xdg-desktop-portal-hyprland + -gtk | |
| Audio | PipeWire + WirePlumber | mixer: pavucontrol (as a panel, see below) |
| Wallpaper | awww (renamed swww) | `awww img <file>` once per screen; `awww restore` at login |
| Lock / idle | hyprlock + hypridle | see Idle below |
| Logout / power | hyprshutdown via `hypr/scripts/logout.sh` | |
| Screenshots | grim + slurp (`hypr/scripts/screenshot.sh`) | saves to `~/Pictures/Screenshots` and the clipboard |
| Clipboard | cliphist + rofi + wtype | `Super+Shift+V`, auto-pastes |
| Power | power-profiles-daemon, deep sleep | see Power and GPUs |
| Night light / dimming | hyprsunset (`-i`, no filter) | used to darken the image when idle |
| Terminal / shell | kitty, zsh + zinit + oh-my-posh | |
| Editor / files | helix, superfile (`Super+E`) | |
| AUR helper | yay | read PKGBUILDs before installing |

## Keybindings (`hypr/hyprland.lua`)

| Keys | Action |
|---|---|
| `Super+Q` | kitty |
| `Super+R` | rofi |
| `Super+E` | superfile |
| `Super+C` | close window |
| `Super+M` | log out (`logout.sh`: stops daemons, then hyprshutdown) |
| `Super+L` | lock |
| `Super+V` | toggle floating |
| `Super+P` / `Super+J` | pseudotile / toggle split |
| `Super+arrows` / `Super+Shift+arrows` | focus / move window |
| `Super+1..0` / `Super+Shift+1..0` | go to / move window to workspace |
| `Super+X` / `Super+Shift+X` | show/hide scratchpad / send window to it |
| `Super+Shift+V` | clipboard history |
| `Super+N` / `Super+Shift+N` | close the newest / all notification popups |
| `Super+Shift+S` | reserved for the capture selector (not built yet) |
| `Print` / `Shift+Print` | screenshot region / full screen |
| Volume, brightness keys | change level and show the eww OSD |
| Mute, mic-mute, media keys | `wpctl`, `playerctl` |
| `Super+drag` / `Super+right-drag` | move / resize window |

## eww

`eww/eww.yuck` loads `bar/`, `panel/` and `corner/`; styles go through `theme/manifest.scss`,
colors from `theme/onedark.scss` (same variable names as Catppuccin, so any palette file can be swapped in).

- **Bar** (80% wide, centered): workspace dots (1-3 plus any higher one in use), clock,
  mic (click mute, right-click mixer inputs), speaker (click mute, scroll volume, right-click mixer outputs),
  Wi-Fi (click opens panel + Wi-Fi list), battery (hover: time left), notification bell
  (click: notification center, right-click: clear all), cog (opens the panel).
- **Panel** (`panel/scripts/panel.sh open|close|toggle`): drops down under the cog. Tiles: Wi-Fi, Bluetooth
  (each with a `›` list popup), Do Not Disturb, Capture, power mode; brightness and volume sliders.
  Closes on Esc (Hyprland submap `panel`), on a click outside (invisible `panel_closer` window), or the cog.
- **Wi-Fi / Bluetooth popups**: open left of the panel (`corner/scripts/popup_open.sh`).
  Sections Known/Available and My devices/Nearby; click connects or disconnects; `×` forgets (two clicks).
  Wi-Fi: only the most recently connected network autoconnects (`connect_wifi.sh` switches it).
- **Power menu**: hover the right screen edge (shutdown, reboot, suspend, logout; two clicks to confirm).
- **OSD**: volume and brightness popup on the media keys. Brightness uses a perceptual curve (`brightnessctl -e2`);
  the OSD and the panel slider show the perceived percentage.
- **Idle cost**: the panel sliders and power mode only poll while the panel is open (`:run-while panel_open`);
  battery and notifications listen to upower and dunst (D-Bus) instead of polling.
- **Display changes**: `hypr/scripts/display-switch.sh` reopens the bar when a monitor is plugged in or out.

## Notification center

The bell opens `eww/bar/scripts/notifications.sh`: rofi in script mode (`notif_rofi.sh`) with the theme
`rofi/notifications.rasi`, styled like the panel and placed under the bell/cog (on Wayland rofi's `x-offset`
counts inward, so positive moves it left; its layer starts below the bar, so `y-offset: 6px`).
Popups still on screen move into the list first. "Clear all" on top; click a notification to delete it
(`dunstctl history-rm`); up to 12 rows (~620px), then it scrolls. Closes on Esc, a click outside, or the bell.
Never shown together with the panel or mixer. Popups: click closes one, right-click closes all, or `Super+N` / `Super+Shift+N`.

## Sound mixer as a panel

pavucontrol, opened by right-clicking the speaker (outputs) or mic (inputs), `eww/bar/scripts/mixer.sh`:
floating 920x620 under the cog (window rule in `hyprland.lua`); closes on Esc (submap `mixer`),
a click on another window, or the same icon. While it is open, focus is click-only
(`follow_mouse = 2`, `float_switch_override_focus = 0`), restored on close.
Panel and mixer never show together.
`wireplumber/wireplumber.conf.d/51-hide-unwired-hdmi.conf` hides the Intel card's HDMI1-3 outputs
(no port is wired to them).

## Docked setup

- The monitor is on the NVIDIA GPU (`DP-1`; HDMI, DP and a second eDP are NVIDIA, the laptop panel `eDP-1` is Intel).
- `hyprland.lua` checks the NVIDIA ports when it loads (`docked`):
  - docked: `eDP-1` off, `DP-1` at 5120x2160@165 scale 1.25, `AQ_DRM_DEVICES` NVIDIA first
  - not docked: `eDP-1` at scale 1.5, Intel first
  - the GPU order only changes at login; screens switch live through `display-switch.sh`
- Lid closed on AC or docked: nothing happens (`system/etc/systemd/logind.conf.d/10-lid.conf`).
  The LG drops its USB-C link in standby, which used to make logind suspend.
- At boot, if docked, tty2-6 (ly) move to the NVIDIA framebuffer (`console-to-monitor.service`).
- The firmware boot menu cannot be moved to the monitor (UEFI only drives the Intel panel in hybrid mode).
  `systemctl reboot --firmware-setup` opens the BIOS.

## Idle (`hypr/hypridle.conf`)

| Time | Action |
|---|---|
| 1 min | dim: laptop backlight to 10% and `hyprctl hyprsunset gamma 50` (darker image, OLED-friendly) |
| 1.5 min | lock and screen off |
| 30 min | suspend, **only on battery** (`systemd-ac-power \|\| systemctl suspend`) |

hyprlock runs with `--no-fade-in` and hypridle has `inhibit_sleep = 3`, so the lock screen is the first
thing visible after waking.

## Power and GPUs

- `power-profiles-daemon` (needs `python-gobject` for `powerprofilesctl`); panel tile cycles the modes.
- **Deep sleep** (ACPI S3) instead of s2idle; NVIDIA suspend/resume services enabled.
- The NVIDIA GPU **cannot power off at runtime** on this laptop ("Runtime D3: Not supported", the PCIe root
  port has no ACPI power resources). It idles in P8 at about 2.5 W. `prime-run <app>` runs apps on it.
- Stable GPU names: `/dev/dri/intel-igpu`, `/dev/dri/nvidia-dgpu` (udev rule).

## System files (outside `~/.config`)

Copies live in `system/`, mirroring their real paths. `system/power-setup.sh` installs the power part
(`sudo bash system/power-setup.sh`, then reboot; `... undo` reverts).

| File | Purpose |
|---|---|
| `/etc/systemd/sleep.conf.d/10-deep.conf` | deep sleep |
| `/etc/modprobe.d/nvidia-power.conf` | NVIDIA power management options |
| `/etc/udev/rules.d/80-nvidia-pm.rules` | NVIDIA runtime power control |
| `/etc/udev/rules.d/61-gpu-names.rules` | `/dev/dri/intel-igpu`, `/dev/dri/nvidia-dgpu` |
| `/etc/systemd/logind.conf.d/10-lid.conf` | ignore lid on AC / docked |
| `/etc/systemd/system/console-to-monitor.service` + `/usr/local/bin/console-to-monitor` | ly on the monitor when docked |

Other system changes: `/etc/pacman.conf` (`Color`, `ParallelDownloads = 5`), reflector mirror list,
`systemd-timesyncd`, `fstrim.timer`, `bluetooth.service`, `power-profiles-daemon.service`.
GTK: `gsettings` color-scheme `prefer-dark`, font `FiraCode Nerd Font 10`.

## Credits

- **[Athena Elkowars Wacky Widgets](https://github.com/haikal-hakim/athena-eww)** by **Muhammad Haikal Hakim**
  (MIT License, copyright notice in [`LICENSE-athena-eww`](LICENSE-athena-eww)). This setup started from
  Athena's eww bar, panel, corner widgets (Wi-Fi and Bluetooth popups, OSD, power menu), theme structure,
  and its rofi and dunst configs. They have since been reworked: One Dark palette, icon-only tiles,
  Known/Available sections with forget buttons, event-driven scripts instead of polling, a notification
  center, a sound mixer panel, and docked/undocked handling. Thank you for sharing it.
- [eww](https://github.com/elkowar/eww) by elkowar, [Hyprland](https://hypr.land) and the hypr ecosystem.

## Gotchas learned the hard way

- Pasting long lines from a narrow terminal wraps them and breaks scripts; check with `bash -n file`.
- Never paste the explanation text around a command; `sed -i` will happily "edit" whatever words exist as files.
- `sudo` + a pasted heredoc: run `sudo -v` first, or the pasted lines are read as the password.
- GTK3 (eww) has no fractional scaling; it draws at 2x and scales down. Real "ghosting" was GTK's 1px
  button text shadow, removed in `eww.scss`.
- Nerd Font icons center properly only in the "FiraCode Nerd Font Propo" variant.
- eww: a `for` loop next to other widgets in one box appends its rows at the end; give each loop its own box.
- eww opens windows once: `:width "80%"` is computed when the window opens, not when the screen changes.
- hypridle's `brightnessctl set 10` is a raw value (max is 96000 here); use `10%`.
- Hyprland reports every screen as "added" at startup; `display-switch.sh` ignores the first 20 s.
- **eww kills click commands after 200 ms.** Any `:onclick`/`:onrightclick`/`:onscroll` that runs a script
  must end in ` &`, or it gets cut off halfway (this left the panel's invisible closer on screen).
- **`pactl subscribe` loops if you react to every `change`.** Each `wpctl` call is a new client and fires a
  `change` event itself. Filter to `'change' on (sink|source|server)`.

## Resume here (2026-11-27)

- **Dashboard step 1 (shell) is done, tested and committed.**
- **Next: step 2, Telemetry page.** Designed, not built. Do it in two halves:
  1. Data scripts, testable in the terminal: `dashboard/scripts/telemetry.sh` (CPU clock from
     `scaling_cur_freq`, power mode, AC from `ADP1/online`, NVIDIA via `nvidia-smi --query-gpu=power.draw,
     temperature.gpu,utilization.gpu,pstate`, battery from `BAT1` charge fields: rate = current x voltage,
     health = charge_full / charge_full_design, time left; top 5 processes from `top -b -n 2`) and
     `dashboard/scripts/updates.sh` (`checkupdates` + `yay -Qua`; install `pacman-contrib` first).
  2. Widgets: `dashboard/src/telemetry.yuck` + `dashboard/styles/telemetry.scss`. Row 1: four rings
     (CPU load, CPU temp `EWW_TEMPS.CORETEMP_PACKAGE_ID_0`, RAM, GPU load). Row 2: Battery (with power mode, AC),
     Storage (`/`, `/data`) + updates with an Update button (kitty running `yay`), Top processes.
     A new `dash_tele` variable (true only while open on page 2, set by `dashboard.sh`; the dots call
     `dashboard.sh page N`) gates both polls with `:run-while dash_tele`.
- Facts found: battery health is about 70% (3.18 of 4.56 Ah design); MSI reports no cycle count;
  the battery uses `charge_*`/`current_now` (no `energy_*`/`power_now`).
- Then: step 3 Controls page + compact panel player, step 4 Themes page.
- Working style: Claude guides, you make the changes (unless you ask Claude to apply them).

## Planned: dashboard

Opens from the bar's Arch icon, drops down below the bar (centered), one fixed size (~900x560 points,
fits the laptop's 1280x800). Closes on Esc, a click outside, or the Arch icon; never shown together with
the panel, mixer or notification center. Everything polls only while it is open, and each page's data
only while that page shows.

- **Page selector**: three dots centered at the bottom, copied from the bar's workspace dots: same
  container (`rgba($mantle, 0.9)`), inactive `rgba($surface1, 0.95)`, active blue to sapphire gradient,
  hover `rgba($blue, 0.8)`; smaller (dots 10x10, active pill 20x10). Page names only as tooltips.
  Switch with a click, the left/right keys, or scrolling over the dots.
- **Pages** (left to right): Themes | **Controls (opens first, always)** | Telemetry.
- **Themes**: wallpaper grid from `~/walls/bkg/` with a folder filter; each preview shows its resolution
  below it; click to apply with awww; thumbnails cached in `~/.cache/wallthumbs/` (needs `imagemagick`).
  Night light toggle and warmth slider (hyprsunset).
- **Controls**: media player (art, title, artist, seekable progress, previous/play/next, player picker; listens to
  `playerctl --follow`), calendar, caffeine (pause hypridle), Do Not Disturb, power mode,
  Bluetooth device battery. Plus a compact player row in the quick panel, only while something plays.
- **Telemetry**: CPU load/temperature/clock, RAM, `/` and `/data` usage, NVIDIA power/temperature/load/P-state,
  battery rate/health/cycles/time left, power mode and AC state, top 5 processes by CPU,
  pending updates with an update button (`checkupdates`, needs `pacman-contrib`).
- **Build order**: 1 shell (window, dots, switching, open/close; done), 2 Telemetry, 3 Controls + panel player,
  4 Themes. Backlog: one palette source for every app, then `matugen` themes from the wallpaper; weather.

## To do

- [ ] Backups beyond this repo (P0): files in `~` and `/data`, e.g. restic/borg or Timeshift
- [ ] Capture selector on `Super+Shift+S`: rofi script-mode bar (screenshot/record, region/full, audio off/system,
      30/60 fps), `wf-recorder` with Intel encoding (`intel-media-driver`, check with `vainfo`);
      open: NVIDIA when already busy or Intel always, folder `~/Videos/Recordings`?
- [ ] Power mode switches automatically: power-saver on battery, balanced on AC
- [ ] `powertop`: find what wakes the CPU at idle (random fan ramps)
- [ ] hyprlock in One Dark (still the default look)
- [ ] Fonts: `noto-fonts`, `noto-fonts-emoji` (emoji show as boxes)
- [ ] A 5120x2160 wallpaper (the current one is 2560x1440)
- [ ] Qt theming (qt6ct or kvantum) for hyprpolkitagent's dialog
- [ ] kitty: opacity and blur, `onedark.conf` vs `onedark-soft.conf`; zsh plugins (syntax highlighting, completions)
- [ ] ly look (`/etc/ly/config.ini`), console font (`terminus-font`)
- [ ] Dashboard (see Planned: dashboard)
- [ ] Optional: firewall (`ufw`), zram, LG brightness over DDC/CI (`ddcutil`), cliphist size limit
- [ ] Confirm: clicking a workspace dot switches workspace; `Super+R` shows rofi in One Dark
- [ ] `~/.zshrc` is outside this repo (move it to `zsh/` and symlink, or keep a copy)
