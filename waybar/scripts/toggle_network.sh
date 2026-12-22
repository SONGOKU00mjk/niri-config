#!/usr/bin/env bash
# Toggle the ethernet interface up/down via NetworkManager.
# Falls back to `ip link` if nmcli is unavailable or not usable.

set -euo pipefail

# Find the first wired ethernet device (non-wifi, non-virtual)
DEV="${1:-}"
if [[ -z "$DEV" ]] && command -v nmcli >/dev/null 2>&1; then
    DEV="$(nmcli -t -f DEVICE,TYPE device status 2>/dev/null \
        | awk -F: '$2=="ethernet" { print $1; exit }' || true)"
fi

if [[ -z "$DEV" ]]; then
    # Fallback: detect via `ip`
    DEV="$(ip -o link show 2>/dev/null | awk -F': ' '
        $2 !~ /^(lo|docker|br-|virbr|veth|wl|wlan|tun|tap)/ && $2 !~ /@/ {
            gsub(/ /, "", $2); print $2; exit
        }' || true)"
fi

if [[ -z "$DEV" ]]; then
    notify-send -u critical "Ethernet" "No ethernet interface found"
    exit 1
fi

STATE=""
if command -v nmcli >/dev/null 2>&1; then
    STATE="$(nmcli -t -f DEVICE,STATE device status 2>/dev/null \
        | awk -F: -v d="$DEV" '$1==d { print $2; exit }' || true)"
fi

if [[ -n "$STATE" ]]; then
    case "$STATE" in
        connected)
            if nmcli device disconnect "$DEV" >/dev/null; then
                notify-send "Ethernet" "$DEV: disconnected"
            else
                notify-send -u critical "Ethernet" "$DEV: disconnect failed"
                exit 1
            fi
            ;;
        *)
            if nmcli device connect "$DEV" >/dev/null; then
                notify-send "Ethernet" "$DEV: connected"
            else
                notify-send -u critical "Ethernet" "$DEV: connect failed"
                exit 1
            fi
            ;;
    esac
else
    LINK="$(ip link show "$DEV" 2>/dev/null || true)"
    if [[ "$LINK" == *"state UP"* ]]; then
        if sudo ip link set "$DEV" down; then
            notify-send "Ethernet" "$DEV: down"
        else
            notify-send -u critical "Ethernet" "$DEV: failed to bring down"
            exit 1
        fi
    else
        if sudo ip link set "$DEV" up; then
            notify-send "Ethernet" "$DEV: up"
        else
            notify-send -u critical "Ethernet" "$DEV: failed to bring up"
            exit 1
        fi
    fi
fi
