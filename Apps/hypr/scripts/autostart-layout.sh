#!/usr/bin/env bash
# Builds the startup layout on the active workspace:
#
#   +--------------------+---------------+
#   |       kitty        |               |
#   +--------------------+ missioncenter |
#   | codium /etc/nixos  |               |
#   +--------------------+---------------+
#
# Apps are started one at a time and each window is waited for by address, so
# the dwindle tree is always built in the same order.
#
# Note: this Hyprland is configured through hyprland.lua, so `hyprctl dispatch`
# takes a Lua expression and `hyprctl keyword` is not available (use eval).
set -u

WS=$(hyprctl -j activeworkspace | jq -r '.id')

addrs() {
    hyprctl -j clients | jq -r --argjson ws "$WS" \
        '.[] | select(.workspace.id == $ws) | .address'
}

# "<x> <y>" of a window, by address
geom() {
    hyprctl -j clients | jq -r --arg a "$1" \
        '.[] | select(.address == $a) | "\(.at[0]) \(.at[1])"'
}

focus() { hyprctl dispatch "hl.dsp.focus({window=\"address:$1\"})" >/dev/null; }

togglesplit() { hyprctl dispatch 'hl.dsp.layout("togglesplit")' >/dev/null; }

# spawn <command...> -> prints the address of the new window
spawn() {
    local before after new
    before=$(addrs | sort)
    setsid "$@" >/dev/null 2>&1 &
    for _ in $(seq 150); do
        sleep 0.1
        after=$(addrs | sort)
        new=$(comm -13 <(printf '%s\n' "$before") <(printf '%s\n' "$after") | head -n1)
        [ -n "$new" ] && break
    done
    sleep 0.3
    printf '%s' "$new"
}

# new windows land on the right/bottom instead of following the mouse
hyprctl eval 'hl.config({dwindle={force_split=2}})' >/dev/null

# 1. kitty -- fills the workspace, greets with the boot summary
KITTY=$(spawn kitty --hold zsh -c "bash \"$HOME/.config/hypr/scripts/boot-summary.sh\"")

# 2. missioncenter -- splits the root node and takes the right half
MC=$(spawn missioncenter)

# the root split has to be left/right; flip it if it came out stacked
read -r kx _ <<<"$(geom "$KITTY")"
read -r mx _ <<<"$(geom "$MC")"
if [ -n "$kx" ] && [ "$kx" = "$mx" ]; then
    togglesplit
    sleep 0.2
fi

# 3. codium -- splits kitty's half only
focus "$KITTY"
sleep 0.2
# --new-window: without it codium would reuse an already running instance and
# no window would appear on this workspace
CODIUM=$(spawn codium --new-window /etc/nixos)

# that half has to be stacked top/bottom; flip it if it came out side by side
read -r _ ky <<<"$(geom "$KITTY")"
read -r _ cy <<<"$(geom "$CODIUM")"
if [ -n "$ky" ] && [ "$ky" = "$cy" ]; then
    togglesplit
fi

hyprctl eval 'hl.config({dwindle={force_split=0}})' >/dev/null

focus "$KITTY"
