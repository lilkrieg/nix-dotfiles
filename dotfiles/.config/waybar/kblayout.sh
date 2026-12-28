#!/usr/bin/env bash
# Muestra o rota la distribucion de teclado activa de Hyprland (reemplazo de
# soluxctl para Waybar en Hyprland).
set -euo pipefail

get_layout() {
  hyprctl -j devices 2>/dev/null | jq -r '
    (([.keyboards[] | select(.main == true)] | first) // (.keyboards | first) // {}) as $k
    | ($k.layout // "" | split(",") | map(gsub("^\\s+|\\s+$"; ""))) as $layouts
    | ($layouts[($k.active_layout_index // 0)] // $layouts[0] // "")
  '
}

case "${1:-watch}" in
  watch)
    last=""
    while true; do
      current="$(get_layout || true)"
      if [[ -n "$current" && "$current" != "$last" ]]; then
        printf '%s\n' "$current"
        last="$current"
      fi
      sleep 0.5
    done
    ;;
  next)
    hyprctl switchxkblayout all next >/dev/null 2>&1 || true
    ;;
  prev)
    hyprctl switchxkblayout all prev >/dev/null 2>&1 || true
    ;;
  *)
    echo "uso: kblayout.sh [watch|next|prev]" >&2
    exit 1
    ;;
esac
