#!/bin/bash
# =============================================================================
# autostart.sh — bspwm session startup script
#
# Called BY bspwmrc (not by the display manager directly), so it has NO
# window-manager loop — it just starts the background services and exits.
# bspwm's status bar is polybar (shipped by the kiro-polybar package).
#
# To autostart your own apps, add:  run "your-app"
# To stop an autostart entry, comment it out with #
# =============================================================================

# run() — start a program only if it is not already running. A bspwm restart
# (super+alt+r) re-sources bspwmrc and re-runs this script, so the exact-match
# pgrep guard stops tray applets from stacking up duplicates on reload.
run() {
  if ! pgrep -x "$(basename "$1" | head -c 15)" >/dev/null; then
    "$@" &
  fi
}

# ── One-time setup ────────────────────────────────────────────────────────────
xsetroot -cursor_name left_ptr &                     # default X cursor shape

# ── Monitor layout ────────────────────────────────────────────────────────────
# Apply a saved arandr/xrandr screen layout named after the current user.
# Generate your layout with arandr, save it to ~/.screenlayout/<username>.sh
# Uncomment the xrandr line below if you are running inside VirtualBox.
#run xrandr --output Virtual-1 --primary --mode 1920x1080 --pos 0x0 --rotate normal
# screen layout generated with arandr
[ -f "$HOME/.screenlayout/$(whoami).sh" ] && sh "$HOME/.screenlayout/$(whoami).sh"

# ── System tray applets ───────────────────────────────────────────────────────
run variety                                          # Wallpaper rotator
run nm-applet                                        # NetworkManager wifi/eth tray
run pamac-tray                                       # Arch package manager tray
run xfce4-power-manager                              # Battery / display power management
run blueberry-tray                                   # Bluetooth manager tray
run /usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1  # Polkit auth popups (sudo GUI)

# Live ISO only: start the installer (the bootmnt folder exists only in the live session, so this does nothing once
# installed). After the polkit agent, because calamares_polkit asks for the password through pkexec. The pgrep
# guard keeps a reload of this script from opening a second installer.
sh -c '[ -d /run/archiso/bootmnt ] && ! pgrep -x calamares >/dev/null && calamares_polkit -d -style kvantum' &
run /usr/lib/xfce4/notifyd/xfce4-notifyd             # Desktop notification daemon

# ── Compositor ────────────────────────────────────────────────────────────────
# Provides transparency, shadows and smooth window rendering.
# fastcompmgr is the lightweight default; toggle with super+g. One at a time.
# -C: no shadow on dock windows; Plank's tall window otherwise draws a line across the wallpaper (2026-12-17)
run fastcompmgr -c -C

# ── Keyboard ──────────────────────────────────────────────────────────────────
run numlockx on                                      # Enable numlock on login
# sxhkd handles keybindings. One config serves both QWERTY and Belgian AZERTY:
# the workspace number-row bindings are defined for both layouts at once, and
# they never collide (different keysyms). No layout detection or switching.
run sxhkd -c ~/.config/bspwm/sxhkd/sxhkdrc

# ── Volume control ────────────────────────────────────────────────────────────
# volctl 1.x only offers a StatusNotifierItem icon; the polybar tray is XEmbed.
# snixembed bridges the two. --fork returns once it owns the watcher name, so
# volctl finds it at start-up.
command -v snixembed >/dev/null && ! pgrep -x snixembed >/dev/null && snixembed --fork
run volctl                                           # PipeWire/PulseAudio volume tray

# ── Wallpaper ─────────────────────────────────────────────────────────────────
# Restore the last wallpaper set by feh (saved to ~/.fehbg automatically).
# Falls back to the default Kiro wallpaper if no history exists yet.
if [ -f "$HOME/.fehbg" ]; then
    sh "$HOME/.fehbg" &
else
    feh --bg-fill /usr/share/backgrounds/kiro/kiro-wallpaper.jpg &
fi

# ── Status bar ────────────────────────────────────────────────────────────────
# polybar (shipped by the kiro-polybar package, not this repo).
$HOME/.config/polybar/launch.sh &
