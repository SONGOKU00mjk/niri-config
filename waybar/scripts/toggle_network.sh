#!/usr/bin/env bash
# Toggle the ethernet interface up/down via NetworkManager.
# Falls back to `ip link` if nmcli is unavailable.

set -euo pipefail

# Find the first wired ethernet device (non-wifi, non-virtual)
DEV="${1:-$(nmcli -t -f DEVICE,TYPE device status 2>/dev/null \
    | awk -F: '$2=="ethernet" { print $1; exit }')}"

if [[ -z "${DEV:-}" ]]; then
    # Fallback: detect via `ip`
    DEV=$(ip -o link show | awk -F': ' '
        $2 !~ /^(lo|docker|br-|virbr|veth|wl|wlan|tun|tap)/ && $2 !~ /@/ {
            gsub(/ /, "", $2); print $2; exit
        }')
fi

if [[ -z "${DEV:-}" ]]; then
    notify-send -u critical "Ethernet" "No ethernet interface found"
    exit 1
fi

if command -v nmcli >/dev/null 2>&1; then
    STATE=$(nmcli -t -f DEVICE,STATE device status | awk -F: -v d="$DEV" '$1==d { print $2; exit }')
    case "$STATE" in
        connected)
            nmcli device disconnect "$DEV" >/dev/null
            notify-send "Ethernet" "$DEV: disconnected"
            ;;
        *)
            nmcli device connect "$DEV" >/dev/null
            notify-send "Ethernet" "$DEV: connected"
            ;;
    esac
else
    if ip link show "$DEV" | grep -q 'state UP'; then
        sudo ip link set "$DEV" down
        notify-send "Ethernet" "$DEV: down"
    else
        sudo ip link set "$DEV" up
        notify-send "Ethernet" "$DEV: up"
    fi
fi
