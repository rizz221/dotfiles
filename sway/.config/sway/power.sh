#!/usr/bin/env bash
# Rofi power menu for SwayWM
# Deps: rofi (wayland-capable, e.g. rofi 1.7.5+ / rofi-wayland), swaylock, systemd

set -euo pipefail

# Menu entries (icons need a Nerd Font; remove them if you don't have one)
lock="  Lock"
logout="󰍃  Logout"
suspend="󰤄  Suspend"
hibernate="󰒲  Hibernate"
reboot="  Reboot"
shutdown="  Shutdown"

rofi_cmd() {
    rofi -dmenu -i -p "$1" -theme-str 'window {width: 20em;} listview {lines: '"$2"';}'
}

confirm() {
    local answer
    answer=$(printf "Yes\nNo" | rofi_cmd "Confirm: $1?" 2)
    [[ "$answer" == "Yes" ]]
}

chosen=$(printf '%s\n' "$lock" "$logout" "$suspend" "$hibernate" "$reboot" "$shutdown" \
    | rofi_cmd "Power" 6) || exit 0

case "$chosen" in
    "$lock")
        swaylock -f
        ;;
    "$logout")
        confirm "Logout" && swaymsg exit
        ;;
    "$suspend")
        swaylock -f & systemctl suspend
        ;;
    "$hibernate")
        confirm "Hibernate" && { swaylock -f & systemctl hibernate; }
        ;;
    "$reboot")
        confirm "Reboot" && systemctl reboot
        ;;
    "$shutdown")
        confirm "Shutdown" && systemctl poweroff
        ;;
    *)
        exit 0
        ;;
esac
