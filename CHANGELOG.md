# Changelog

## 2026.12.26

### Super + Ctrl + Shift + V: Virtual Machine Tweak Tool

- **What Changed:** Super + Ctrl + Shift + V opens the Virtual Machine Tweak Tool (Erik), next to G for the Gaming Tweak Tool, the same key on every Kiro
  desktop. With Virtual Machine Tweak Tool Premium installed it opens Premium.
- **Technical Details:** the key was free here. New users get it; existing users keep their own configuration.
- **Files Modified:** `keybindings.txt`, `sxhkdrc`, `CHANGELOG.md`

## 2026.12.23

### What Changed
- **The volume icon in the tray is now pasystray; volctl and snixembed are gone.** volctl 1.x could only show its icon
  through snixembed, and snixembed crashed after some hours, which took the icon away until the next login.
  Scroll on the icon changes the volume, a right click opens the menu. An existing home folder keeps its old start
  lines: refresh the config with `skell` to get the new icon.

### Technical Details
- The start block waits up to 10 s until PipeWire's default sink is in the sink list. pasystray never repaints its
  icon when it only learns the default sink later, so starting too early left its blue "not connected" logo.
- `run pasystray -S` keeps its own line, so the Startup apps page of the TWM tool Premium can switch it on and off.
- kiro-system-files hides the XDG autostart entry pasystray ships (second icon in XFCE, early start in leftwm).
- The package now depends on `pasystray` and `libpulse` (`pactl`).

### Files Modified
- `etc/skel/.config/bspwm/autostart.sh`

## 2026.12.20

### What Changed
- **Super+Ctrl+Shift+G opens the Gaming Tweak Tool.** The key runs `gaming-tweak-tool`; when the paid Premium is installed the same command opens Premium. It sits next to Super+Ctrl+S (kiro-keybindings) and is listed in the keybindings cheatsheet.

### Technical Details
- Same form as the `kiro-keybindings` block: an sxhkd entry `super + ctrl + shift + g` right after `super + ctrl + s`. Cheatsheet line: `super + ctrl + shift + g  gaming-tweak-tool (Steam, GameMode, game tweaks)`.

### Files Modified
- `etc/skel/.config/bspwm/keybindings.txt`, `etc/skel/.config/bspwm/sxhkd/sxhkdrc`

## 2026.12.17

### What Changed
- The compositor starts as `fastcompmgr -c -C`, at login and from the Super+G toggle: no shadow on dock windows.
  A look with a dock (KiroTux premium app) started Plank, and its tall window got a shadow that drew a horizontal
  line across the wallpaper, seen in the KiroTux Bspwm release images. `-C` keeps the dock and drops only its shadow.
- The package recipe depends on `xfce4-notifyd` (autostart runs it; without kiro-xfce nothing installed it).

### Technical Details
- Tested on picard 2026-12-17: Night Owl look (Plank as `_NET_WM_WINDOW_TYPE_DOCK`), screenshot with `-c` vs `-c -C`:
  the only difference is the shadow band (rows 847-863) above the dock and the bottom edge.
- kiro-twm-tweak-tool's `restart_compositor()` restarts with the running process's own argv, so `-C` survives a
  resolution change.

### Files Modified
- etc/skel/.config/bspwm/autostart.sh
- etc/skel/.config/bspwm/scripts/fastcompmgr-toggle.sh

## 2026.12.11

### What Changed
- Brightness keys use `brightnessctl -c backlight` instead of `xbacklight`, which no Kiro package installs; media keys need `playerctl`. The package recipe now depends on both.

### Technical Details
- `etc/skel/.config/bspwm/sxhkd/sxhkdrc`: XF86MonBrightnessUp/Down → `brightnessctl -c backlight set +10%` / `10%-`. Recipe (KIRO-PKG-BUILD-APPS): `playerctl`, `brightnessctl` added to depends. Same fix as kiro-awesome (23f0793); found while regenerating kirotux-iso-bspwm.

### Files Modified
- `etc/skel/.config/bspwm/sxhkd/sxhkdrc`

## 2026.12.10

### What Changed
- **The installer starts by itself on the live ISO.** A bspwm-only ISO built with KIB has no XFCE to launch
  Calamares, so the live session had nothing to install with. The session now starts it, the same way ohmychadwm
  and kiro-chadwm do.
  The same change is in the twin kiro-bspwm-nemesis, so a later promotion keeps it.
- Removed the floating window rule for `Arcolinux-calamares-tool.py`, an ArcoLinux tool Kiro never ships.
- **Ctrl+Alt+H opens the new Kiro TWM Tweak Tool**: resolution, wallpaper, gap, border width and border colours.
  The package now depends on `kiro-twm-tweak-tool`.
- **bspwmrc runs `~/.config/bspwm/kiro-settings.sh`**, the settings the tool saves.
  The same change is in the twin kiro-bspwm-nemesis.

### Technical Details
- Right after the polkit agent: `[ -d /run/archiso/bootmnt ] && ! pgrep -x calamares >/dev/null && calamares_polkit -d -style kvantum`.
  The bootmnt folder exists only in the live session, so on an installed system the line does nothing; nothing has
  to remove it after the install. After the polkit agent, because `calamares_polkit` asks for the password through
  pkexec. The `pgrep` guard keeps a reload of the autostart from opening a second installer.
- Existing users keep their own config (skel is copied once): only new users and fresh installs get the line.
- Hook right after the last `bspc config` line: `[ -f …/kiro-settings.sh ] && sh …/kiro-settings.sh`. Run with `sh`,
  not sourced, so a broken file cannot stop the rest of bspwmrc (tested with missing, broken and valid files).
  Existing users get the same line from the tool's "Add settings hook" button.

### Files Modified
- `etc/skel/.config/bspwm/autostart.sh`
- `etc/skel/.config/bspwm/bspwmrc`
- `etc/skel/.config/bspwm/sxhkd/sxhkdrc`
- `etc/skel/.config/bspwm/keybindings.txt`

## 2026.12.08

### What Changed
- **Own "Kiro Bspwm" login entry.** It creates the config folder at login when it is missing (a desktop installed after the user was made never got it from skel), and the plain upstream entry is hidden by a pacman hook.
- Volume tray icon: volctl (with snixembed).
- bspwm, sxhkd, polybar, kiro-polybar and feh are now dependencies, so the login works however the package was installed.

### Technical Details
- Promoted from the testing twin kiro-bspwm-nemesis (cef9218): its tested files copied in, not merged, so the twin's docs and package name stay there.
- Recipe (KIRO-PKG-BUILD-APPS): the `etc/` + `usr/` copy, the runtime `depends` and the hide step in `readme.install`.
- Tested on the twin on picard and riker (logins as new and existing users, break test, ATT install test 2026-12-08).

### Files Modified
- `etc/skel/.config/bspwm/autostart.sh`
- `usr/bin/kiro-bspwm-hide-upstream-session`
- `usr/bin/kiro-bspwm-session`
- `usr/share/libalpm/hooks/kiro-bspwm-hide-upstream-session.hook`
- `usr/share/xsessions/kiro-bspwm.desktop`

## 2026.10.25

### Desktops on every monitor

**What Changed.** On two monitors only the focused screen got desktops 1–10. The other got a single desktop that bspwm named "Desktop", shown in polybar as one icon that did nothing when clicked. Now the left monitor gets 1–5 and the right one 6–10, and super+1…0 still go to desktops 1–10. A single monitor keeps 1–10, as before.

**Technical Details.** `bspwmrc` sorts the monitors left to right by their x position (`bspc query -T -m`), reorders bspwm's monitor list to match (`bspc wm -O`), since the super+number keys use desktop indexes (`^1`..`^10`) that follow that order, then gives 1–5 and 6–10 to the first two. With one monitor it runs the old `bspc monitor -d 1 … 10`. Extra monitors beyond two keep bspwm's default desktop. Tested on a dual-monitor test box (both screens and the keys), and with one output switched off and bspwm restarted (one monitor, desktops 1–10).

**Files Modified.** `etc/skel/.config/bspwm/bspwmrc`

## 2026.10.22

### Power menu key calls kiro-powermenu

**What Changed.** Super+Shift+X now runs `kiro-powermenu` instead of the old name `edu-powermenu`, and the keybindings cheatsheet says so. The package now depends on `kiro-powermenu`, so the menu is always installed with this desktop.

**Technical Details.** Plain rename of the command. `kiro-powermenu` still ships `edu-powermenu` as a second command, so configs users already have in `~/.config` keep working.

**Files Modified.** `etc/skel/.config/bspwm/keybindings.txt`, `etc/skel/.config/bspwm/sxhkd/sxhkdrc`

## 2026.10.19

### What Changed
- Added the new ohmychadwm keybindings (added to ohmychadwm today) so they work the same here:
  - Super+Ctrl+A opens pavucontrol
  - Super+Ctrl+Shift+A opens an AI agent (`alacritty -e claude`); Claude Code is not part of Kiro, so without it the terminal closes straight away
  - Super+Shift+F opens thunar
  - Super+Shift+B opens vivaldi
  - Super+Shift+N opens code
  - Super+Shift+M opens spotify
  - XF86AudioMicMute mutes the microphone
  - Alt+volume keys change the volume by 1%
- Left out because the key already does something else here: Super+K (focus north); Super+Ctrl+L (preselect east).

### Technical Details
- Propagated with `kiro-update-keybindings.py`, then checked by hand: the engine does not expand sxhkd `{h,j,k,l}` braces, i3 `$down`-style variables, or the WM-native configs, so it proposed some keys that were already taken.
- Super+W (close) and Super+Up/Down (focus) were not ported; they are window-manager actions, native per WM.
- `ctrl+alt+x` → `oma` was not ported: oma is ohmychadwm Appearance and only works there.
- Added the new keys to the cheatsheet and bumped its Generated date.

### Files Modified
- `etc/skel/.config/bspwm/sxhkd/sxhkdrc`
- `etc/skel/.config/bspwm/keybindings.txt`

## 2026.09.27

### What Changed
- Reworded the `keybindings.txt` header: dropped "DO NOT EDIT BY HAND" and the generator name, added a line telling users it lists the default bindings and they can edit it to match their own. A user changed a binding, expected the file to update itself, and went looking for a generator that isn't part of Kiro.

### Technical Details
- `Generated:` now carries only the date, so the kiro-keybindings HTML/PDF footer (which prints everything after `Generated:`) shows a clean date. The new line is a `#` comment, which both kiro-keybindings parsers skip. Bindings unchanged.

### Files Modified
- `etc/skel/.config/bspwm/keybindings.txt`

## 2026.06.30

### What Changed
- Removed the `update-system` keybinding (`ctrl + alt + shift + F1` and `super + ctrl + shift + F1`). `update-system` is a personal maintenance script that had slipped into ohmychadwm and propagated across every Kiro environment; it is not part of the shipped desktop, so the binding is gone. The cheatsheet `keybindings.txt` was updated to match.
- Deleted the generated `keybindings.html` / `keybindings.pdf` cheatsheets — these will be regenerated by a different process.
- **Unified sxhkd config for both layouts.** Merged the separate `sxhkdrc-qwerty` / `sxhkdrc-azerty` files into a single `sxhkdrc` that binds *both* the QWERTY digit row and the Belgian-AZERTY symbol row for desktop focus/move at once. The two keysym sets never collide (on QWERTY the symbols need Shift, on AZERTY the digits need Shift), so no layout detection or file switching is needed — the same trick the app-launcher layer already uses. French AZERTY is left as an opt-in comment block.

### Technical Details
- Removed the two `#update-system` blocks from `sxhkd/sxhkdrc`.
- Uncommented the Belgian-AZERTY focus and move blocks in `sxhkd/sxhkdrc` so both layouts are live simultaneously; deleted the now-redundant `sxhkdrc-azerty` / `sxhkdrc-qwerty` variant files.
- Simplified `autostart.sh`: dropped the `setxkbmap`-based layout detection and now launches `sxhkd -c .../sxhkdrc` directly.
- `keybindings.txt` annotates the workspace rows with `(AZERTY: same physical keys, unshifted)`; bspwm stays a single layout-neutral cheatsheet.

### Files Modified
- `etc/skel/.config/bspwm/sxhkd/sxhkdrc`
- `etc/skel/.config/bspwm/autostart.sh`
- `etc/skel/.config/bspwm/keybindings.txt`

### Files Removed
- `etc/skel/.config/bspwm/keybindings.html`
- `etc/skel/.config/bspwm/keybindings.pdf`
- `etc/skel/.config/bspwm/sxhkd/sxhkdrc-azerty`
- `etc/skel/.config/bspwm/sxhkd/sxhkdrc-qwerty`

## 2026.06.14

### What Changed
- Removed three keybindings: `Super + h` (urxvt htop), `Super + t` (urxvt), and `Super + m` (lollypop). Regenerated the cheatsheet to match.

### Technical Details
- Deleted the three binding blocks from all sxhkd files (`sxhkd/sxhkdrc` plus the `sxhkdrc-azerty` / `sxhkdrc-qwerty` layout variants) so the change survives a keyboard-layout swap, then regenerated `keybindings.txt` → `keybindings.html` + `keybindings.pdf` via `kiro-keybindings-html.py` (107 bindings, 8 sections).

### Files Modified
- `etc/skel/.config/bspwm/sxhkd/sxhkdrc`
- `etc/skel/.config/bspwm/sxhkd/sxhkdrc-azerty`
- `etc/skel/.config/bspwm/sxhkd/sxhkdrc-qwerty`
- `etc/skel/.config/bspwm/keybindings.txt`
- `etc/skel/.config/bspwm/keybindings.html`
- `etc/skel/.config/bspwm/keybindings.pdf`

## 2026.06.08

### What Changed
- Rebound `Super + F9` from `lollypop` to `virt-manager`, matching the distro-wide change applied across all Kiro environments.

### Technical Details
- Edited the `Super + F9` entry in all three sxhkd files (`sxhkd/sxhkdrc` plus the `sxhkdrc-azerty` / `sxhkdrc-qwerty` layout variants, so the binding survives a keyboard-layout swap) and regenerated the cheatsheet (`keybindings.txt` → `keybindings.html` + `keybindings.pdf` via `kiro-keybindings-html.py`).

### Files Modified
- `etc/skel/.config/bspwm/sxhkd/sxhkdrc`
- `etc/skel/.config/bspwm/sxhkd/sxhkdrc-azerty`
- `etc/skel/.config/bspwm/sxhkd/sxhkdrc-qwerty`
- `etc/skel/.config/bspwm/keybindings.txt`
- `etc/skel/.config/bspwm/keybindings.html`
- `etc/skel/.config/bspwm/keybindings.pdf`

## 2026.06.02

### What Changed
- Rewrote `autostart.sh` to the canonical [TWM autostart standard](/home/erik/Insync/Kiro/Kiro-HQ/AUTOSTART_TEMPLATE.md): documented header, `# ──` sections in standard order, canonical `run()` (it was commented out and never used — every launch was a bare `app &`).
- **Keyboard layout now auto-detects.** QWERTY is the default for the world; a Belgian (`be`) layout — chosen at install — auto-loads the AZERTY sxhkd variant. Previously the script hardcoded `sxhkdrc-azerty`, which broke desktop-switching (super+1..9) for every QWERTY user. No manual file editing needed anymore. Mirrors leftwm's existing `be`-detection.
- Removed the rubbish: dead `#xrandr`/`#autorandr` wall, the broken cross-distro `wallpaper.png` line (that file doesn't exist — it's `wallpaper.jpg`), the `~/Dropbox/...` randomize line, and the trailing commented `#run firefox/discord/spotify/...` pile.
- Adopted the standard `.fehbg`-restore wallpaper pattern (fallback to the Kiro wallpaper), and moved the polybar launch into its own Status bar section.
- Removed the now-redundant manual switch scripts `.bin/give-me-azerty-be-bspwm` and `.bin/give-me-qwerty-us-bspwm` — the autostart auto-detects the layout.

### Technical Details
- Layout detection: `setxkbmap -query | awk '/^layout:/{print $2}'` → `case ",$layout," in *,be,*) azerty ;; *) qwerty` → `run sxhkd -c …/<variant>`. The azerty/qwerty files differ only in the workspace number-row bindings.
- Converted all bare `app &` launches to the `pgrep`-guarded `run()` so a bspwm restart (super+alt+r re-runs autostart) doesn't duplicate tray applets.
- Preserved bspwm's per-WM facts: **polybar** status bar (from the kiro-polybar package), `xsetroot` cursor, fastcompmgr default, and **no WM-loop tail** (bspwmrc calls this script).
- `volumeicon` left commented out as it shipped (no volume applet) — flagged for a decision, not changed.
- Validated with `bash -n`; dry-ran the detection (be → azerty, else qwerty).

### Files Modified
- etc/skel/.config/bspwm/autostart.sh
- etc/skel/.bin/give-me-azerty-be-bspwm (removed)
- etc/skel/.bin/give-me-qwerty-us-bspwm (removed)

## 2026.06.01

### What Changed
- Added a global keybinding `super + ctrl + s` to launch **kiro-keybindings**, the new searchable Qt6/PySide6 keybindings cheatsheet (a cross-desktop Kiro feature). `super + ctrl + s` is the universal cheatsheet hotkey across all Kiro tiling window managers ("S" = Shortcuts; AZERTY-safe).

### Technical Details
- `sxhkd/sxhkdrc`: added the `super + ctrl + s` → `kiro-keybindings` block under the "SUPER + ... KEYS" section.
- `keybindings.txt`: fully regenerated by `/kiro-keybindings-all-twms`; the new opener now appears under Applications & Launchers.

### Files Modified
- etc/skel/.config/bspwm/sxhkd/sxhkdrc
- etc/skel/.config/bspwm/keybindings.txt

## 2026.05.27

### What Changed
- Removed bspwm's orphaned conky bits. conky was never launched (`autostart.sh` starts fastcompmgr, and bspwm uses polybar for its bar), so the `conky-rotate` / `conky-toggle` keybinds and the `system-overview` conky config were dead weight.

### Technical Details
- `sxhkd/sxhkdrc`, `sxhkd/sxhkdrc-qwerty`, `sxhkd/sxhkdrc-azerty`: removed the two `#conky-rotate` blocks (`ctrl + alt + Next` / `Prior`). Also removed the `#Conky-toggle` block (`super + c`) from the qwerty/azerty variants (the default `sxhkdrc` had no toggle block).
- Deleted `system-overview` (the conky config) — it was not referenced anywhere in the repo.

### Files Modified
- etc/skel/.config/bspwm/sxhkd/sxhkdrc
- etc/skel/.config/bspwm/sxhkd/sxhkdrc-qwerty
- etc/skel/.config/bspwm/sxhkd/sxhkdrc-azerty
- etc/skel/.config/bspwm/system-overview (deleted)

## 2026.05.26

### What Changed
- Replaced picom with **fastcompmgr** as the compositor. Boot launch and the toggle now use fastcompmgr, and the compositor-toggle keybind moved to the unified `super + g` (was `ctrl + alt + o`).

### Technical Details
- `autostart.sh`: `picom --config ~/.config/bspwm/picom.conf &` → `fastcompmgr -c &`.
- `sxhkd/sxhkdrc` and both keymap variants (`sxhkdrc-azerty`, `sxhkdrc-qwerty`): toggle binding `ctrl + alt + o` → `super + g`, pointing at the renamed script.
- `scripts/picom-toggle.sh` renamed to `fastcompmgr-toggle.sh` (simple on/off toggle — fastcompmgr takes no config file).
- Deleted the now-unused `picom.conf`.

### Files Modified
- etc/skel/.config/bspwm/autostart.sh
- etc/skel/.config/bspwm/sxhkd/sxhkdrc
- etc/skel/.config/bspwm/sxhkd/sxhkdrc-azerty
- etc/skel/.config/bspwm/sxhkd/sxhkdrc-qwerty
- etc/skel/.config/bspwm/scripts/fastcompmgr-toggle.sh (created, replaces picom-toggle.sh)
- etc/skel/.config/bspwm/scripts/picom-toggle.sh (deleted)
- etc/skel/.config/bspwm/picom.conf (deleted)

## 2026.05.21

### What Changed
- Initial markdown scaffold added per the ecosystem MD-scaffold rule ([HQ/CLAUDE.md](/home/erik/Insync/Kiro/Kiro-HQ/CLAUDE.md#required-markdown-scaffold-every-repo)).
- Stubs created for `CHANGELOG.md`, `CLAUDE.md`, `IDEAS.md`, `TODO.md` (whichever were missing).
- README rewritten with real install/usage content (replaced earlier one-line stub) where applicable.

### Files Modified
- CHANGELOG.md (created)
- CLAUDE.md (created where missing)
- IDEAS.md (created where missing)
- TODO.md (created where missing)
- README.md (rewritten where it was a stub)
