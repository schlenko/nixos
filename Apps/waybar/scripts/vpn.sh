#!/usr/bin/env bash
# Pushes the WireGuard (NetworkManager) VPN state to waybar on every change.

last=""

emit() {
  local name out
  name=$(nmcli -t -f TYPE,NAME connection show --active 2>/dev/null \
    | awk -F: '$1=="wireguard"{print $2; exit}')

  if [ -n "$name" ]; then
    out=$(printf '{"text":"󰖂 on","tooltip":"VPN connected\\n%s\\nClick: nmtui","class":"connected"}' "$name")
  else
    out='{"text":"󰖂 off","tooltip":"VPN not connected\nClick: nmtui","class":"disconnected"}'
  fi

  # only print when something changed
  if [ "$out" != "$last" ]; then
    echo "$out"
    last="$out"
  fi
}

while true; do
  emit                                   # initial state / after NM restart
  while read -r _; do
    emit
  done < <(stdbuf -oL nmcli monitor)     # one line per NetworkManager event
  sleep 2                                # nmcli monitor ended (NM restarted), retry
done