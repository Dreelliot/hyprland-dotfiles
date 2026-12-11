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
| `Super+R` | rofi app list; the app opens on an empty workspace (`rofi/apps.sh`) |
| `Super+E` | superfile |
| `Super+C` | close window |
| `Super+M` | log out (`logout.sh`: stops daemons, then hyprshutdown) |
| `Super+L` | lock |
| `Super+V` | toggle floating |
| `Super+P` | pseudotile |
| `Super+J` / `Super+Shift+J` | next / previous column width (0.5, 0.667, 1.0) |
| `Super+F` / `Super+Shift+F` | fullscreen / maximize |
| `Super+arrows` / `Super+Shift+arrows` | focus / move window (left/right stacks it into the next column) |
| `Super+1..0` / `Super+Shift+1..0` | go to / move window to workspace |
| `Super+X` / `Super+Shift+X` | show/hide scratchpad / send window to it |
| `Super+Shift+V` | clipboard history |
| `Super+N` / `Super+Shift+N` | close the newest / all notification popups |
| `Super+Shift+S` | capture bar (screenshot or screen recording); while recording, stops the recording |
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
  (each with a `›` list popup), Do Not Disturb, Reading mode, Capture, power mode; brightness and volume sliders.
  Closes on Esc (Hyprland submap `panel`), on a click outside (invisible `panel_closer` window), or the cog.
- **Wi-Fi / Bluetooth popups**: open left of the panel (`corner/scripts/popup_open.sh`).
- **Glass**: the layer rule `eww-glass` in `hypr/hyprland.lua` blurs the eww surfaces (bar, panel, dashboard,
  capture, osd, power; never the invisible `*-closer` windows). Backgrounds are translucent (bar, panel, dashboard
  `rgba($crust, 0.75)`, capture cards 0.85). Windows use Hyprland's blur (`size 7`, `passes 1`); kitty is at
  `background_opacity 0.75`. The blur only shows over detail (another window or text); the wallpaper is too smooth. Measured on
  battery (12 samples, 5 s apart, idle): 6.5 W average with all of this on, so no visible power cost. The bar's left/right pills are transparent
  on purpose; only the workspace pill is darker.
- **Capture bar** (`Super+Shift+S`, `capture/scripts/capture.sh open|close|toggle|start`): a pill under the top
  bar, same pattern as the panel (closer window, submap `capture`, Esc / click outside / the key closes it).
  Chips open option cards (eww 0.5.0's combo box cannot preselect, so they are `revealer` cards): mode
  (Screenshot / Record), area (Region / Full screen), and for Record also audio (none / system / microphone) and
  fps (60 / 30). The button reads "Take screenshot" or "● Record" (red). Screenshots reuse
  `hypr/scripts/screenshot.sh`; recordings use `wf-recorder` on Intel VAAPI (`/dev/dri/renderD128`, H.264) into
  `~/Videos/Recordings`. Pressing the key while recording stops it. Microphone is refused while the bar's mic
  is muted. Choices (`cap_*` variables) persist until eww restarts.
  Sections Known/Available and My devices/Nearby; click connects or disconnects; `×` forgets (two clicks).
  Wi-Fi: only the most recently connected network autoconnects (`connect_wifi.sh` switches it).
- **Power menu**: hover the right screen edge (shutdown, reboot, suspend, logout; two clicks to confirm).
- **OSD**: volume and brightness popup on the media keys. Brightness uses a perceptual curve (`brightnessctl -e2`);
  the OSD and the panel slider show the perceived percentage.
- **Idle cost**: the panel sliders and power mode only poll while the panel is open (`:run-while panel_open`);
  battery and notifications listen to upower and dunst (D-Bus) instead of polling.
- **Display changes**: `hypr/scripts/display-switch.sh` reopens the bar when a monitor is plugged in or out.
- **Dashboard** (`dashboard/scripts/dashboard.sh open|close|toggle|next|prev|page N`): the bar's Arch icon.
  Three pages, Themes | Controls | Telemetry, picked with dots at the bottom (click, scroll, or the arrow keys);
  always opens on Controls. Closes like the panel (Esc, click outside, the icon).
  - Controls: media player (cover, title, artist, seek slider, previous/play/next; any MPRIS player via
    `player.sh`), clock and calendar, Caffeine (keeps the screen awake, `caffeine.sh`), Do Not Disturb,
    Reading mode, power mode.
  - Telemetry: rings for CPU, CPU temperature, RAM and NVIDIA GPU; battery (rate, time left, health, power mode,
    charger); storage (`/`, `/home`, `/data`) with pending updates and an Update button; top 5 processes.
    `telemetry.sh` polls every 3 s, only while this page shows (`dash_tele`); `updates.sh` every 30 min while open.
  - Themes: wallpaper grid from `~/walls/bkg/` (folder chips from its subfolders, resolution under each preview,
    current one highlighted; click applies it on every screen with `awww img`, `awww restore` brings it back at
    login). `walls.sh` builds the list when the page shows; thumbnails via libvips (`vipsthumbnail`) in
    `~/.cache/wallthumbs/`, made once (~5 s for 30 wallpapers), then ~0.7 s. Below: night light, warmth slider
    (2500-6000 K), reading mode.
- **Night light and reading mode** (`hypr/scripts/screen-mode.sh`): night light is hyprsunset's color temperature;
  reading mode is a screen shader (`hypr/shaders/reading.frag`, a "smart invert": brightness flipped, colors kept,
  so white pages turn dark; photos and videos look odd, so turn it off for those). State in
  `~/.local/state/screen-mode`: `hyprland.lua` reads it for the shader (survives `hyprctl reload`), the autostart
  and hypridle's on-resume run `screen-mode.sh restore`. Buttons: panel, Controls page, Themes page.
- **Panel player**: a compact card (cover, title, previous/play/next) above the sliders, only while something
  plays or is paused.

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
| 1 min | dim: laptop backlight to 10% and `hyprctl hyprsunset gamma 50` (darker image, OLED-friendly); on resume `screen-mode.sh restore` (gamma 100, night light back) |
| 1.5 min | lock and screen off |
| 30 min | suspend, **only on battery** (`systemd-ac-power \|\| systemctl suspend`) |

hyprlock runs with `--no-fade-in` and hypridle has `inhibit_sleep = 3`, so the lock screen is the first
thing visible after waking.

## Power and GPUs

Idle on battery went from **20.8 W to about 6 W** (laptop screen, Wi-Fi, nothing running). Measure with
`sudo turbostat --quiet --Summary --show PkgWatt,Pkg%pc2,Pkg%pc3,Pkg%pc6,Pkg%pc8 --interval 30 --num_iterations 1`
(the CPU package should reach PC8) and the battery loop (`current_now` x `voltage_now`, charger unplugged).

| Change | Saves |
|---|---|
| BIOS 11C, **Native ASPM = Enabled** (Advanced > RC ACPI Settings): Linux controls PCIe link power, SSDs reach L1.2 | ~2 W, needed for deep idle |
| Runtime power management for every PCI device, `powersupersave` ASPM, audio codec power save, NMI watchdog off | ~2 W |
| `power-auto.sh`: power-saver + 60 Hz on battery, balanced + 144 Hz on the charger | ~1 W |
| **NVIDIA GPU switched off when undocked** (`gpu-power off`) | ~8 W, lets the CPU reach PC8 |
| `intel-media-driver`: Firefox decodes video on the Intel GPU (`about:support` HARDWARE_VIDEO_DECODING) | 40% CPU less while watching |

- **The NVIDIA GPU can't power itself off** ("Runtime D3: Not supported": MSI's firmware lacks it, its link
  has no ASPM). Awake it costs ~8 W and keeps the CPU package at PC3. So when undocked it is detached instead:
  - Hyprland records the GPU it started with (`HYPR_START_GPU`) and keeps every graphics setting on that GPU
    until logout. Started undocked: Intel only (`AQ_DRM_DEVICES`, `__EGL_VENDOR_LIBRARY_FILENAMES` = Mesa, also
    for the polkit agent), then `gpu-off.sh` runs `sudo gpu-power off` (unload the driver, remove the GPU from the
    PCI bus; its slot goes to D3cold). A notification names any program that still holds the GPU.
  - `logout.sh` runs `gpu-power on` and `console-to-monitor` in the background, so the next login sees the
    monitor and ly appears on the screen in use.
  - Switching between docked and laptop needs a log-out (Super+M): Hyprland can't change GPU while running.
  - `gpu-power on|off|status` by hand; `/etc/sudoers.d/gpu-power` allows only this script and
    `console-to-monitor` without a password.
- **Docked routine**: charger in, lid closed. End the day with Suspend (power menu); a key on the keyboard
  (through the LG's USB hub) or a mouse click wakes it. Starting from fully off needs the power button.
- `power-profiles-daemon` (needs `python-gobject`); the panel tile cycles the modes; power-auto sets them on plug/unplug.
- **Deep sleep** (ACPI S3) instead of s2idle; NVIDIA suspend/resume services enabled (they skip themselves
  when the driver isn't loaded).
- Stable GPU names: `/dev/dri/intel-igpu`, `/dev/dri/nvidia-dgpu` (udev rule).
- The power button only works for waking up: MSI's controller never passes a short press to Linux.

## Firewall (ufw)

ufw is enabled: default deny incoming, allow outgoing (`sudo ufw status verbose`). Set up 2026-12-11.
`ufw.service` is enabled so it loads at every boot; **`nftables.service` stays disabled on purpose**.

- **nftables** is the firewall in the kernel, with its own rule language (`/etc/nftables.conf`, `nft`).
- **ufw** is a simple front end that writes the rules for you (`ufw allow 22/tcp`). It writes iptables rules, and
  `/usr/bin/iptables` here is `xtables-nft-multi`, which translates them into nftables rules in the kernel. So
  ufw's rules end up as nftables rules.
- Use only one of them to manage rules: ufw plus a hand-written `nftables.service` fight over the rule set.
- Nothing listens on the network now, so the rules block nothing today. Steam Remote Play, LAN discovery or
  KDE Connect would need `sudo ufw allow ...` rules. Blocked packets: `journalctl -k | grep UFW`.
- `ufw enable` once failed with `iptables-restore ... Could not fetch rule set generation id` and "conntrack not
  supported, missing kernel module": the running kernel (7.3.6) had been replaced by 7.3.8 and its modules were gone.
  A reboot fixed it. Same cause for any `nf_tables` or module error after a kernel update (see Gotchas).

## System files (outside `~/.config`)

zsh reads its config from `zsh/` because of one line in `~/.zshenv` (outside the repo; recreate it on a new
machine): `echo 'export ZDOTDIR="$HOME/.config/zsh"' > ~/.zshenv`. History stays in `~/.zsh_history`,
the completion cache in `~/.cache/zsh/`.

Copies live in `system/`, mirroring their real paths. `system/power-setup.sh` installs the power part
(`sudo bash system/power-setup.sh`, then reboot; `... undo` reverts).

| File | Purpose |
|---|---|
| `/etc/systemd/sleep.conf.d/10-deep.conf` | deep sleep |
| `/etc/modprobe.d/nvidia-power.conf` | NVIDIA power management options |
| `/etc/udev/rules.d/80-nvidia-pm.rules` | NVIDIA runtime power control |
| `/etc/udev/rules.d/61-gpu-names.rules` | `/dev/dri/intel-igpu`, `/dev/dri/nvidia-dgpu` |
| `/etc/systemd/logind.conf.d/10-lid.conf` | ignore lid on AC / docked |
| `/etc/systemd/system/console-to-monitor.service` + `/usr/local/bin/console-to-monitor` | ly on the screen in use (boot and logout) |
| `/usr/local/bin/gpu-power` + `/etc/sudoers.d/gpu-power` | NVIDIA GPU off when undocked, back on at logout |
| `/etc/udev/rules.d/81-runtime-pm.rules` | runtime power management for all PCI devices, RGB controller autosuspend |
| `/etc/udev/rules.d/82-usb-wakeup.rules` | USB keyboards, mice and hubs may wake the laptop (Bluetooth, webcam may not) |
| `/etc/tmpfiles.d/pcie-aspm.conf` | ASPM policy `powersupersave` (needs Native ASPM in the BIOS) |
| `/etc/modprobe.d/audio-powersave.conf` | audio codec off after 1 s of silence |
| `/etc/sysctl.d/90-power.conf` | NMI watchdog off, longer disk writeback interval |
| `/etc/modprobe.d/spd5118.conf` | RAM temperature sensor driver off (errors after resume) |

Install a changed script with `sudo install -m 0755 -o root -g root system/<path> /<path>`; sudoers files with
`sudo visudo -cf system/etc/sudoers.d/gpu-power` first, then `install -m 0440`. BIOS (Ctrl+Shift+Alt+F2 shows
the advanced menus): Native ASPM Enabled, Wake on LAN S5 Disabled.

Other system changes: `/boot/loader/entries/arch.conf` (systemd-boot; `quiet loglevel=3` at the end of `options`),
`/etc/pacman.conf` (`Color`, `ParallelDownloads = 5`, `[multilib]`), reflector mirror list,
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

- **eww's `stack` shows its first page when its window opens**, whatever `:selected` says; it only follows the
  variable after a change. `dashboard.sh` opens on page 0 and switches to 1 once the window is up.
- **Firefox MPRIS is unreliable**: next/previous become available a moment *after* a new track is announced
  (so `player.sh` re-reads on every D-Bus `PropertiesChanged`, not only on metadata), and after a seek it reports
  position 0 and no length until the page sends them again (so `player.sh` keeps the last real reading).
- **A dragged eww slider runs `:onchange` many times a second.** Debounce it (`player.sh seek` only acts on the
  last call) and write shared files atomically (temp file + `mv`).

- **`hl.env` values stay after a reload.** A reload that sees a different docked state must not change the
  graphics settings of a running Hyprland, or new apps fail to start (hyprshutdown crashed in `initEGL`).
  Everything GPU-related follows `HYPR_START_GPU`, set once per session.
- **A monitor can drop out and come back within seconds** (the LG does). `display-switch.sh` ends by checking
  that the screens match reality and reloads again if not; before, the second event was dropped and the bar
  ended up on the closed laptop screen.
- **`modprobe -r` also removes a module's unused helpers** and fails if the Intel driver shares one; `gpu-power`
  uses `rmmod` for exactly the four NVIDIA modules.
- **Text consoles are tied to a GPU's framebuffer.** ly runs on tty2; `console-to-monitor` moves tty2-6 to the
  screen in use, or ly draws on a monitor that isn't there.
- **rofi's app list (drun) ignores `-run-command`** and starts apps itself; also, rofi runs commands without a
  shell, so `~` isn't expanded there. `rofi/apps.sh` waits for the next new window after you pick an app instead.
- **Only one hyprsunset may run.** A second one first replaces the control socket, then quits ("A CTM manager is
  already running"), so `hyprctl hyprsunset ...` can no longer reach the running one. Change gamma/temperature
  only with `hyprctl hyprsunset`; to restart it, wait until the old one has exited and delete
  `$XDG_RUNTIME_DIR/hypr/$HYPRLAND_INSTANCE_SIGNATURE/.hyprsunset.sock` before starting a new one.
- **Steam ignores `STEAM_FORCE_DESKTOPUI_SCALING`** here; with `force_zero_scaling` it scales from `Xft.dpi`
  (autostart sets 144 with `xrdb`) plus Steam's "Scale text and icons to match monitor settings".
- **Black window in a Flatpak GTK4 app (docked, NVIDIA):** Flatpaks can't use the host driver and need
  `org.freedesktop.Platform.GL.nvidia-<version>` (+ `GL32`) matching `/sys/module/nvidia/version`. Run
  `flatpak update` after every NVIDIA driver update. If Flathub doesn't have the version yet:
  `flatpak override --user --env=GSK_RENDERER=cairo <app>`. A "trayer" tray warning (Boxflat) is harmless.
- **Dashboard/panel won't close, keys stuck in its submap:** an `eww open` that times out starts a second
  daemon. Started from `dashboard.sh`/`panel.sh`, it used to keep their lock (fd 9) forever. Both scripts now
  run eww with `9>&-`, and the autostart waits for `eww ping`. Since 2026-12-11 `dashboard.sh`, `panel.sh` and
  `capture.sh` also source `eww/lib/eww-guard.sh`: if the daemon does not answer `eww ping` within 3 s they show
  "eww is not responding" and exit instead of letting `eww open` start a second daemon (closing still resets the
  Esc submap). Cause seen: opening the dashboard about a minute after login, while the daemon was still busy.
  Check for a split state with `pgrep -a -x eww` (two lines = two daemons). To recover by hand:
  `hyprctl dispatch 'hl.dsp.submap("reset")'; pkill -x eww; eww daemon && sleep 2 && eww open-many bar window_power`.
- **Laptop panel stays black after idle screen-off (undocked):** seen once (2026-12-03). The system keeps running;
  the kernel logs `i915 … Unclaimed access detected prior to suspending` when you try to wake it. Don't hold
  power: `Ctrl+Alt+F3`, log in, save `$XDG_RUNTIME_DIR/hypr/<newest>/hyprland.log` (it's gone after a reboot),
  then `Ctrl+Alt+F2`. If it comes back, turn off Panel Self Refresh: add `i915.enable_psr=0` to the `options`
  line in `/boot/loader/entries/arch.conf`.

## Resume here (2026-12-11)

- **Done 2026-11-27:** dashboard steps 1-3 (shell, Telemetry, Controls + panel player); the idle power work
  (20.8 W -> ~6 W, see Power and GPUs); suspend + USB wake as the docked routine; kitty One Dark actually loaded
  (the include path was wrong) with readable `color0`/`color8`; Super+F fullscreen, Super+Shift+F maximize.
- **Done 2026-11-29:** scrolling layout (half-width columns, two fill the screen, new ones on the right;
  Super+Shift+arrows stack a window into the next column, Super+J / Super+Shift+J cycle column widths);
  Steam readable size (`Xft.dpi` 144); multilib + 32-bit NVIDIA/Intel Vulkan drivers for Steam/Proton.
  Games go on `/data` (`/data/SteamLibrary`, `/data/Games`).
- **Done 2026-11-30:** `quiet loglevel=3` on the kernel line, `blacklist spd5118` (see System files).
- **Done 2026-12-01:** dashboard step 4, Themes page (wallpaper grid, night light, warmth) and the reading mode
  toggle (panel, Controls, Themes). Flatpak GTK4 apps need the matching `org.freedesktop.Platform.GL.nvidia-*`
  extension (see Gotchas).
- **Done 2026-12-11:** emoji fonts, hyprlock in One Dark (blurred wallpaper that follows the Themes page, clock only),
  dashboard calendar enlarged, kitty `font_size 15.0`.
- **Done 2026-12-11 (later):** capture bar on `Super+Shift+S` (see eww section). Needs `wf-recorder`.
- **Next, pick one:** backups are on hold (only dotfiles are synced for now); otherwise see To do (Qt theming,
  kitty opacity, zsh plugins, ly look, dashboard extras).
- Gaming or CUDA while undocked: `sudo gpu-power on`, then `prime-run` (Vulkan works; OpenGL apps may need
  `__EGL_VENDOR_LIBRARY_FILENAMES` unset). Simplest is to log in docked.
- Facts: battery health 76%; MSI EC firmware `1585EMS1.115` isn't supported by `msi-ec`.
- Working style: Claude guides and puts code in the chat; you make the changes unless you ask Claude to apply them.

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
- **Build order**: 1 shell (window, dots, switching, open/close; done), 2 Telemetry (done),
  3 Controls + panel player (done; no Bluetooth battery or player picker yet), 4 Themes (done). Backlog: one palette source for every app, then `matugen` themes from the wallpaper; weather.

## To do

- [ ] Backups beyond this repo (P0): files in `~` and `/data`, e.g. restic/borg or Timeshift
- [x] Capture selector on `Super+Shift+S` (done 2026-12-11, see eww section)
- [x] hyprlock in One Dark (done 2026-12-11; follows the Themes page via `~/.cache/lock-wall.jpg`, written by `walls.sh set`)
- [x] Fonts: `noto-fonts`, `noto-fonts-emoji` (installed 2026-12-11)
- [ ] A 5120x2160 wallpaper (the current one is 2560x1440)
- [ ] Qt theming (qt6ct or kvantum) for hyprpolkitagent's dialog
- [ ] kitty: opacity and blur, `onedark.conf` vs `onedark-soft.conf`; zsh plugins (syntax highlighting, completions)
- [ ] ly look (`/etc/ly/config.ini`); console font done (`terminus-font`, `FONT=ter-124b` in `/etc/vconsole.conf`)
- [ ] Dashboard extras: Bluetooth device battery (bluez `Experimental = true`), picker for several players
- [x] Firewall (`ufw`, see Firewall section)
- [ ] Optional: zram, LG brightness over DDC/CI (`ddcutil`), cliphist size limit
- [ ] Optional: plain Ctrl+V / Ctrl+C in kitty (default is Ctrl+Shift+V / Ctrl+Shift+C; Shift+Insert and middle
      click already paste). In `kitty/kitty.conf`, before the theme include: `map ctrl+v paste_from_clipboard` and
      `map ctrl+c copy_or_interrupt` (copies when text is selected, otherwise still stops the program).
      Costs zsh's literal-insert on Ctrl+V; reload with Ctrl+Shift+F5
- [ ] Confirm: clicking a workspace dot switches workspace; `Super+R` shows rofi in One Dark
