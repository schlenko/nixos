
#!/usr/bin/env bash

# Bluetooth event notifications.
#
# Event-driven: `bluetoothctl monitor` blocks on BlueZ's D-Bus signals and only
# prints when something actually changes -- nothing here polls or re-queries in
# a loop. States are remembered per device, so one connect yields exactly one
# banner even when BlueZ repeats the property.

declare -A state   # MAC -> last reported connection state
declare -A names   # MAC -> cached friendly name

# bluetoothctl dumps the current state of every known object when the monitor
# starts (and this service starts on every login), so swallow that first burst
# instead of announcing devices that were already connected.
started=$(date +%s)
grace=3

device_name() {
    local mac=$1 line name=""
    if [ -z "''${names[$mac]+x}" ]; then
        while IFS= read -r line; do
            case "$line" in
                *"Alias: "*) name=''${line#*"Alias: "}; break ;;
                *"Name: "*)  [ -n "$name" ] || name=''${line#*"Name: "} ;;
            esac
        done < <(bluetoothctl info "$mac" 2>/dev/null)
        [ -n "$name" ] || name=$mac
        names[$mac]=$name
    fi
    printf '%s' "''${names[$mac]}"
}

bluetoothctl monitor | while IFS= read -r line; do
    case "$line" in
        *"Device "*"Connected: "*)
            [[ $line =~ ([0-9A-Fa-f]{2}:){5}[0-9A-Fa-f]{2} ]] || continue
            mac=''${BASH_REMATCH[0]}

            case "$line" in
                *"Connected: yes"*) new=yes ;;
                *)                  new=no  ;;
            esac

            # unchanged for this device -> no duplicate banner
            [ "''${state[$mac]-}" = "$new" ] && continue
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
            notify-sound device-added
            notify-send -a bluetooth "󰂯 Bluetooth enabled" "Bluetooth adapter powered on"
            ;;
        *"Powered: no"*)
            state=()
            notify-sound device-removed
            notify-send -a bluetooth "󰂲 Bluetooth disabled" "Bluetooth adapter powered off"
            ;;
    esac
done
