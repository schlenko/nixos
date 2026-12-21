#!/usr/bin/env bash
# Boot summary box, printed in the kitty terminal that autostart-layout.sh opens.
#
# Lives here (and not in a systemd unit) because anything printed to the tty
# during boot is wiped the moment hyprland grabs the vt.
set -u

ok=$(systemctl list-units --type=service --state=active --no-legend | wc -l)
bad=$(systemctl list-units --state=failed --no-legend | wc -l)

# when startup finished, in us since boot -- not the uptime at this point,
# which would also count however long the hyprlock screen was up
finish=$(systemctl show -p FinishTimestampMonotonic --value)
if [ -n "$finish" ] && [ "$finish" -gt 0 ] 2>/dev/null; then
    secs=$(awk -v us="$finish" 'BEGIN{printf "%.1f", us/1000000}')
else
    secs=$(awk '{printf "%.1f", $1}' /proc/uptime)
fi

B=$'\033[95m'      # border: purple
G=$'\033[96m'      # success: bright cyan/mint
R=$'\033[91m'      # failure: bright red
Y=$'\033[93m'      # timer: yellow
W=$'\033[97;1m'    # labels: bold white
X=$'\033[0m'

if [ "$bad" -eq 0 ]; then
    rc=$G; result="SUCCESS"; fc=$G
else
    rc=$R; result="DEGRADED"; fc=$R
fi

row() { printf '%s║%s  %-20s%s%14s%s  %s║%s\n' "$B" "$W" "$1" "$2" "$3" "$X" "$B" "$X"; }

printf '\n%s╔══════════════════════════════════════╗%s\n' "$B" "$X"
printf '%s║%s%9s%sSUMMARY%s%9s%s║%s\n' "$B" "$X" "" "$W" "$X" "" "$B" "$X"
printf '%s╠══════════════════════════════════════╣%s\n' "$B" "$X"
row "Services loaded:" "$G" "$ok"
row "Services failed:" "$fc" "$bad"
row "Boot time:"       "$Y" "${secs}s"
printf '%s╚══════════════════════════════════════╝%s\n' "$B" "$X"
