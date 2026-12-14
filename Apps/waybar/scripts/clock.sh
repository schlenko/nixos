#!/usr/bin/env bash
# Clock that only shows seconds while latto is open. A permanent seconds
# readout is too busy, but while the island is up it is worth having.
#
# Long-running: ticks once a second but only prints when the rendered string
# actually changes, so waybar redraws at most once per minute when latto is
# closed, and once per second while it is open.

# same process pattern latto-toggle.sh uses, but the match is confirmed against
# the process's exe so an unrelated shell whose command line happens to contain
# the pattern doesn't read as "latto is open"
PATTERN='quickshell.*latto'

latto_open() {
    local p exe
    for p in $(pgrep -u "$USER" -f "$PATTERN" 2>/dev/null); do
        exe=$(readlink -f "/proc/$p/exe" 2>/dev/null) || continue
        case $exe in
            *quickshell*|*/qs) return 0 ;;
        esac
    done
    return 1
}

# JSON + pango escaping (cal output is plain, this is just belt and braces)
escape() {
    local s=$1
    s=${s//\\/\\\\}
    s=${s//\"/\\\"}
    s=${s//&/&amp;}
    s=${s//</&lt;}
    s=${s//>/&gt;}
    printf '%s' "${s//$'\n'/\\n}"
}

last=
last_day=
tooltip=

while true; do
    if latto_open; then
        text=$(date '+%m-%d-%Y    %H:%M:%S')
    else
        text=$(date '+%m-%d-%Y    %H:%M')
    fi

    # calendar tooltip, rebuilt when the day rolls over
    day=$(date '+%F')
    if [ "$day" != "$last_day" ]; then
        tooltip=$(escape "$(cal)")
        last_day=$day
        last=                   # force a redraw so the new tooltip lands
    fi

    if [ "$text" != "$last" ]; then
        printf '{"text":"%s","tooltip":"<tt>%s</tt>"}\n' "$(escape "$text")" "$tooltip"
        last=$text
    fi

    sleep 1
done
