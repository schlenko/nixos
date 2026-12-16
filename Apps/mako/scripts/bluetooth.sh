
#!/usr/bin/env bash

# Bluetooth event notifications.
#
# Event-driven: `bluetoothctl --monitor` blocks on BlueZ's D-Bus signals and
# only prints when something actually changes -- nothing here polls or
# re-queries in a loop. States are remembered per device, so one connect yields
# exactly one banner even when BlueZ repeats the property.

shopt -s extglob

declare -A state   # MAC -> last reported connection state
declare -A names   # MAC -> cached friendly name

# bluetoothctl dumps the current state of every known object when the monitor
# starts (and this service starts on every login), so swallow that first burst
# instead of announcing devices that were already connected.
started=$(date +%s)
grace=3

# bluetoothctl is a readline REPL even in --monitor mode: it quits the instant
# stdin hits EOF, which under systemd (StandardInput=null) is immediately. Hand
# it the read end of a fifo we also hold open for writing, so stdin never
# closes and no helper process is needed to keep it that way.
fifo=$(mktemp -u)
mkfifo "$fifo" || exit 1
exec 3<>"$fifo"
rm -f "$fifo"

device_name() {
    local mac=$1 line name=""
    if [ -z "${names[$mac]+x}" ]; then
        while IFS= read -r line; do
            case "$line" in
                *"Alias: "*) name=${line#*"Alias: "}; break ;;
                *"Name: "*)  [ -n "$name" ] || name=${line#*"Name: "} ;;
            esac
        done < <(bluetoothctl info "$mac" 2>/dev/null)
        [ -n "$name" ] || name=$mac
        names[$mac]=$name
    fi
    printf '%s' "${names[$mac]}"
}

while IFS= read -r line; do
    # Monitor output carries the colour codes and prompt redraws of the REPL;
    # strip them so the value in "Connected: yes" is plain text to match on.
    line=${line//$'\e'[\[]*([0-9;])[mK]/}
    line=${line//$'\r'/}

    case "$line" in
        *"Device "*"Connected: "*)
            [[ $line =~ ([0-9A-Fa-f]{2}:){5}[0-9A-Fa-f]{2} ]] || continue
            mac=${BASH_REMATCH[0]}

            case "$line" in
                *"Connected: yes"*) new=yes ;;
                *)                  new=no  ;;
            esac

            # unchanged for this device -> no duplicate banner
            [ "${state[$mac]-}" = "$new" ] && continue
            state[$mac]=$new

            [ $(( $(date +%s) - started )) -lt $grace ] && continue

            name=$(device_name "$mac")
            if [ "$new" = yes ]; then
                notify-sound device-added
                notify-send -a bluetooth "󰂱 $name connected" "Bluetooth device connected"
            else
                notify-sound device-removed
                notify-send -a bluetooth "󰂲 $name disconnected" "Bluetooth device disconnected"
                unset "names[$mac]"
            fi
            ;;

        *"Powered: yes"*)
            [ $(( $(date +%s) - started )) -lt $grace ] && continue
            notify-sound device-added
            notify-send -a bluetooth "󰂯 Bluetooth enabled" "Bluetooth adapter powered on"
            ;;
        *"Powered: no"*)
            state=()
            [ $(( $(date +%s) - started )) -lt $grace ] && continue
            notify-sound device-removed
            notify-send -a bluetooth "󰂲 Bluetooth disabled" "Bluetooth adapter powered off"
            ;;
    esac
done < <(bluetoothctl --monitor <&3)

# Reading the loop's status would always report the loop; if the monitor itself
# died we want the unit to fail so Restart=on-failure brings it back.
echo "bluetoothctl --monitor exited" >&2
exit 1
