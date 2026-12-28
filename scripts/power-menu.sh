#!/usr/bin/env bash
# =========================================================
# POWER MENU — "CAMP"
# Konfirmasi Ya/Belum hanya untuk Shutdown dan Reboot.
# Hibernate tidak ada: kernel belum punya resume= (lihat README).
# Keybind: SUPER + X (hypr/keybinds/menus.lua)
# =========================================================

source "$(dirname "$(readlink -f "$0")")/lib.sh"

REST="󰌾  Rest  ·  kunci layar"
SLEEP="󰒲  Sleep  ·  suspend"
LEAVE="󰍃  Leave Party  ·  logout"
DEPART="󰑐  Depart Again  ·  reboot"
HOME_="󰋜  Return Home  ·  matikan"

# item <label> <kata kunci>: kata kunci tidak tampil tapi ikut dicari,
# jadi mengetik "shutdown" atau "lock" tetap menemukan pilihannya.
item() { printf '%s\0meta\x1f%s\n' "$1" "$2"; }

# confirm <judul> <pertanyaan>  -> status 0 hanya jika memilih Ya ("Belum"
# ada di atas supaya Enter tanpa sengaja tidak mematikan komputer)
confirm() {
    local answer
    answer=$(printf '%s\n%s\n' "Belum" "Ya" | menu "$1" 2 -mesg "$2") || return 1
    [[ "$answer" == "Ya" ]]
}

choice=$({
    item "$REST"   "lock"
    item "$SLEEP"  "tidur"
    item "$LEAVE"  "keluar"
    item "$DEPART" "restart"
    item "$HOME_"  "shutdown poweroff"
} | menu "󰻝  Camp" 5) || exit 0

case "$choice" in
    "$REST")    loginctl lock-session ;;
    "$SLEEP")   systemctl suspend ;;
    # Hyprland 0.55+ (config Lua): argumen dispatch adalah ekspresi Lua
    "$LEAVE")   hyprctl dispatch 'hl.dsp.exit()' ;;
    "$DEPART")  confirm "Depart Again" "Yakin mau reboot?" && systemctl reboot ;;
    "$HOME_")   confirm "Return Home" "Yakin mau mematikan laptop?" && systemctl poweroff ;;
esac
