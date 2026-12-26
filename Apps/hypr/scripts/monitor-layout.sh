#!/usr/bin/env bash
set -uo pipefail

# Dynamic external-monitor layout: the laptop panel (eDP-1) is fixed.
# Whichever external monitor is on the HDMI port always sits above the
# laptop; the other external (if any) sits to the laptop's right - no
# matter which one was plugged in first. If neither/no external is on HDMI
# (e.g. only a single non-HDMI monitor, or two non-HDMI monitors), we fall
# back to whichever was seen first, remembered by hardware description
# (vendor+model+serial, stable across cables/ports) in $STATE_FILE.
#
# Reacts live: "watch" tails Hyprland's event socket and re-applies the
# layout whenever a monitor is added/removed, so plugging things in just
# works without a manual reload.

LAPTOP="eDP-1"
IGNORE="Virtual-1"
TOP_PORT_PATTERN="HDMI"
STATE_FILE="${XDG_CACHE_HOME:-$HOME/.cache}/hypr/monitor-order.json"

best_mode() {
    jq -r '
        .availableModes
        | map(capture("(?<w>\\d+)x(?<h>\\d+)@(?<hz>[0-9.]+)Hz"))
        | map({w: (.w|tonumber), h: (.h|tonumber), hz: (.hz|tonumber)})
        | sort_by(.w * .h, .hz)
        | last
        | "\(.w)x\(.h)@\(.hz)"
    ' <<<"$1"
}

# Sorts $1 (external monitor objects): whichever is on TOP_PORT_PATTERN
# (e.g. HDMI) always comes first, regardless of plug order. Among any
# remaining tie (no HDMI present, or more than one), falls back to
# first-seen order, remembered by hardware description in STATE_FILE.
ordered_externals() {
    mkdir -p "$(dirname "$STATE_FILE")"
    local known merged
    known=$(cat "$STATE_FILE" 2>/dev/null)
    jq -e . >/dev/null 2>&1 <<<"$known" || known='[]'

    merged=$(jq -c --argjson known "$known" '$known + ([.[].description] - $known)' <<<"$1")
    printf '%s' "$merged" >"$STATE_FILE"

    jq -c --argjson order "$merged" --arg top "$TOP_PORT_PATTERN" '
        sort_by(.description as $d | [(if (.name | startswith($top)) then 0 else 1 end), ($order | index($d))])
    ' <<<"$1"
}

assign_workspaces() {
    local monitor=$1
    local first=$2
    shift
    for ws in "$@"; do
        hyprctl eval "hl.workspace_rule({workspace = \"$ws\", monitor = \"$monitor\"})" >/dev/null
    done
    # without this, Hyprland opens its own default workspace (monitor_index
    # * 10 + 1, e.g. 11 for the second monitor) on connect, ignoring the
    # range above until you manually switch to one of its workspaces.
    hyprctl eval "hl.workspace_rule({workspace = \"$first\", monitor = \"$monitor\", default = true})" >/dev/null
}

# "default" above only takes effect the next time a monitor needs a
# workspace and has none - it does nothing if Hyprland already auto-opened
# its own (e.g. 11) just now, before this rule existed. Only call this for
# an external monitor's own primary range (never for the laptop, whose
# active workspace belongs to the user, not to our slot bookkeeping):
# corrects that immediately if the monitor's current workspace is a
# stray one Hyprland made up rather than one we assigned it.
correct_stray_workspace() {
    local monitor=$1
    local first=$2
    shift
    local active ws in_range=0
    active=$(hyprctl monitors -j | jq -r --arg m "$monitor" '.[] | select(.name == $m) | .activeWorkspace.id')
    for ws in "$@"; do
        [ "$active" = "$ws" ] && in_range=1 && break
    done
    [ "$in_range" -eq 0 ] && hyprctl eval "hl.dispatch(hl.dsp.focus({workspace = $first}))" >/dev/null
}

apply() {
    local mons externals count

    mons=$(hyprctl monitors -j) || return
    externals=$(jq -c --arg laptop "$LAPTOP" --arg ignore "$IGNORE" \
        '[.[] | select(.name != $laptop and .name != $ignore)]' <<<"$mons")
    count=$(jq 'length' <<<"$externals")

    if [ "$count" -eq 0 ]; then
        assign_workspaces "$LAPTOP" 5 6 7 8 9 10
        return
    fi

    externals=$(ordered_externals "$externals")

    # slotB (the first external ever seen) sits directly above the laptop
    # (x=0, y=-height). slotC (the second), if present, sits directly to the
    # laptop's right (x=laptop width, y=0) - both computed explicitly rather
    # than via Hyprland's auto-up/auto-right placement, which packs against
    # the whole current bounding box and doesn't reliably target one
    # specific monitor.
    local laptop_w
    laptop_w=$(jq -r --arg laptop "$LAPTOP" '.[] | select(.name == $laptop) | .width' <<<"$mons")

    local slotB slotB_name slotB_mode slotB_h
    slotB=$(jq -c '.[0]' <<<"$externals")
    slotB_name=$(jq -r '.name' <<<"$slotB")
    slotB_mode=$(best_mode "$slotB")
    slotB_h=${slotB_mode#*x}
    slotB_h=${slotB_h%%@*}
    hyprctl eval "hl.monitor({output = \"$slotB_name\", mode = \"$slotB_mode\", position = \"0x-${slotB_h}\", scale = 1})" >/dev/null

    if [ "$count" -ge 2 ]; then
        local slotC slotC_name slotC_mode
        slotC=$(jq -c '.[1]' <<<"$externals")
        slotC_name=$(jq -r '.name' <<<"$slotC")
        slotC_mode=$(best_mode "$slotC")
        hyprctl eval "hl.monitor({output = \"$slotC_name\", mode = \"$slotC_mode\", position = \"${laptop_w}x0\", scale = 1})" >/dev/null

        assign_workspaces "$slotB_name" 5 6 7
        assign_workspaces "$slotC_name" 8 9 10
        correct_stray_workspace "$slotB_name" 5 6 7
        correct_stray_workspace "$slotC_name" 8 9 10
    else
        assign_workspaces "$slotB_name" 5 6 7 8 9
        assign_workspaces "$LAPTOP" 10
        correct_stray_workspace "$slotB_name" 5 6 7 8 9
    fi
}

watch() {
    apply

    local sock="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}/hypr/${HYPRLAND_INSTANCE_SIGNATURE}/.socket2.sock"

    python3 -c '
import socket, sys
s = socket.socket(socket.AF_UNIX, socket.SOCK_STREAM)
s.connect(sys.argv[1])
buf = b""
while True:
    data = s.recv(4096)
    if not data:
        break
    buf += data
    while b"\n" in buf:
        line, buf = buf.split(b"\n", 1)
        print(line.decode(errors="replace"), flush=True)
' "$sock" | while IFS= read -r line; do
        case "$line" in
        monitoraddedv2* | monitorremoved*)
            sleep 0.5 # let Hyprland finish settling the change before we query it
            apply
            ;;
        esac
    done
}

case "${1:-watch}" in
apply) apply ;;
watch) watch ;;
esac
