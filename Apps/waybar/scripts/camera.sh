#!/usr/bin/env bash

ICON="󰄀"

# Find the USB camera's "authorized" node. The path differs per machine, and on
# some machines (MIPI/IPU6 cameras) there is no USB node at all -> "not found".
#
# Note: a deauthorized device loses its interfaces in sysfs, so the video class
# (0e) can only be matched while the camera is on. The product/manufacturer
# strings survive deauthorization, so they are tried first.
find_dev() {
    local d

    for d in /sys/bus/usb/devices/*; do
        [ -e "$d/authorized" ] || continue
        if grep -qiE 'camera|webcam' "$d/product" "$d/manufacturer" 2>/dev/null; then
            printf '%s\n' "$d/authorized"
            return 0
        fi
    done

    # fallback: device owning a video-class interface (only visible when on)
    for d in /sys/bus/usb/devices/*/bInterfaceClass; do
        [ "$(cat "$d" 2>/dev/null)" = "0e" ] || continue
        d=${d%/bInterfaceClass}       # .../3-7:1.0
        d=${d%:*}                     # .../3-7
        if [ -e "$d/authorized" ]; then
            printf '%s\n' "$d/authorized"
            return 0
        fi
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
