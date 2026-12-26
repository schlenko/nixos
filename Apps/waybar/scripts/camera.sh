#!/usr/bin/env bash

ICON="󰄀"

# Find the USB camera's "authorized" node. The path differs per machine, and on
# some machines (MIPI/IPU6 cameras) there is no USB node at all -> "not found".
#
# A deauthorized device loses its child interfaces in sysfs, so neither the
# live bInterfaceClass nor product/manufacturer name matching ("UVC Camera",
# "Integrated Webcam", ... but plenty of devices - e.g. "Acer FHD User Facing"
# - have no such hint at all) can be trusted once the camera is off. udev's
# device database is the one place that still remembers the interface classes
# of a deauthorized device (ID_USB_INTERFACES, cached from last enumeration),
# so query that instead of sysfs/name heuristics - works regardless of on/off
# state and regardless of how the vendor named the device.
find_dev() {
    local d ifaces

    for d in /sys/bus/usb/devices/*-*; do
        case "$d" in *:*) continue ;; esac   # skip interface nodes (N-N:I.I)
        [ -e "$d/authorized" ] || continue
        ifaces=$(udevadm info --path="$d" --property=ID_USB_INTERFACES --value 2>/dev/null)
        case "$ifaces" in
            *:0e*) printf '%s\n' "$d/authorized"; return 0 ;;
        esac
    done

    return 1
}

DEV=$(find_dev)

enabled() { [ "$(cat "$DEV" 2>/dev/null)" = 1 ]; }

show() {
    # re-resolve: the camera may have been plugged in since the last redraw
    [ -n "$DEV" ] || DEV=$(find_dev)

    if [ -z "$DEV" ]; then
        printf '{"text":"%s not found","class":"notfound","tooltip":"No switchable camera found on this device"}\n' "$ICON"
    elif enabled; then
        printf '{"text":"%s on","class":"enabled","tooltip":"Camera enabled"}\n' "$ICON"
    else
        printf '{"text":"%s off","class":"disabled","tooltip":"Camera disabled"}\n' "$ICON"
    fi
}

# long-running: one instance per bar, redraws only when it gets USR1
watch() {
    trap show USR1
    show
    sleep infinity &
    sp=$!
    trap 'kill $sp 2>/dev/null' EXIT
    while true; do wait "$sp"; done
}

toggle() {
    if [ -z "$DEV" ]; then
        notify-send "Camera" "No switchable camera found on this device"
        return
    fi

    if enabled; then val=0; else val=1; fi

    pkexec sh -c "echo $val > $DEV"
    rc=$?

    # 126 = dialog dismissed, 127 = auth failed; stay quiet on cancel
    if [ $rc -ne 0 ] && [ $rc -ne 126 ]; then
        notify-send -u critical "Camera" "Toggle failed (exit $rc)"
    fi

    # wake every running watcher (one per bar)
    pkill -USR1 -f "camera.sh watch"
}

case "${1:-show}" in
    show)   show ;;
    watch)  watch ;;
    toggle) toggle ;;
esac
