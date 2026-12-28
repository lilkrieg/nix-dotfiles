#!/usr/bin/env bash
# Instalador de dotfiles de usuario.
#
# Solo copia archivos dentro de $HOME (y, opcionalmente, clona oh-my-zsh y sus
# plugins). No pide privilegios, no toca archivos del sistema y no instala ni
# activa la configuración de sistema que acompaña al repositorio como referencia.
#
# Uso: ./install.sh [opciones]
#   --dry-run   Muestra lo que haría sin escribir ni clonar nada.
#   --no-deps   No clona oh-my-zsh ni sus plugins.
#   -h, --help  Muestra esta ayuda.
set -euo pipefail

REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
DOTFILES_DIR="$REPO_DIR/dotfiles"
HOME_DIR="${HOME:?HOME no está definido}"
HOME_DIR="${HOME_DIR%/}"
STAMP="$(date +%Y%m%d-%H%M%S)-$$"
BACKUP_DIR="$HOME_DIR/.local/state/dotfiles-backups/$STAMP"

DRY_RUN=0
INSTALL_DEPS=1
BACKUP_CREATED=0

# Directorios completos: si el destino existe se mueve a un respaldo antes de
# copiar el directorio nuevo (así no quedan archivos viejos mezclados).
DIR_ITEMS=(
  ".config/hypr"
  ".config/sway"
  ".config/waybar"
  ".config/kitty"
  ".config/rofi"
  ".config/matugen"
  ".config/dunst"
  ".config/swaylock"
  ".config/gtk-3.0"
  ".config/gtk-4.0"
  ".config/qt6ct"
  ".config/qt5ct"
  ".config/nvim"
  ".config/yazi"
  ".config/cava"
  ".config/bat"
  ".config/btop"
  ".config/lazygit"
  ".config/fastfetch"
  ".config/opencode"
  ".config/quickshell"
)

# Archivos individuales: solo se respalda ese archivo, nunca su directorio
# padre completo (para no pisar otros archivos del usuario).
FILE_ITEMS=(
  ".zshrc"
  ".gtkrc-2.0"
  ".config/starship.toml"
  ".config/kded6rc"
  ".config/VSCodium/User/settings.json"
  ".icons/default/index.theme"
  ".local/bin/clipboard-history"
  ".local/bin/polkit-agent"
  ".local/bin/power-menu"
  ".local/bin/screenshot"
  ".local/bin/start-wallpaper"
  ".local/bin/theme-menu"
  ".local/bin/theme-reload"
  ".local/bin/theme-set"
  ".local/share/fonts/PxPlus_IBM_VGA8.ttf"
  ".local/share/fonts/LibertinusMono-Regular.otf"
  "Pictures/Wallpapers/noctalia.jpg"
  "Pictures/Wallpapers/default.png"
)

# Archivos que contienen @HOME@ y se personalizan con el $HOME real al copiar.
TEMPLATE_ITEMS=(
  ".config/qt6ct/qt6ct.conf"
  ".config/qt5ct/qt5ct.conf"
)

info() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[aviso]\033[0m %s\n' "$*" >&2; }
die()  { printf '\033[1;31m[error]\033[0m %s\n' "$*" >&2; exit 1; }

usage() {
  cat <<'EOF'
Uso: ./install.sh [opciones]

Instala únicamente los dotfiles de usuario en $HOME (con respaldo de lo que
reemplace). No usa privilegios ni modifica la configuración del sistema.

  --dry-run   Muestra lo que haría sin escribir ni clonar nada.
  --no-deps   No clona oh-my-zsh ni sus plugins.
  -h, --help  Muestra esta ayuda.
EOF
}

while [ "$#" -gt 0 ]; do
  case "$1" in
    --dry-run) DRY_RUN=1 ;;
    --no-deps) INSTALL_DEPS=0 ;;
    -h|--help) usage; exit 0 ;;
    *) die "opción desconocida: $1 (usa --help)" ;;
  esac
  shift
done

[ "$(id -u)" -ne 0 ] || die "no ejecutes install.sh como root: solo escribe en \$HOME y no necesita privilegios."
[ -n "$HOME_DIR" ] && [ -d "$HOME_DIR" ] || die "HOME no es un directorio válido: ${HOME_DIR:-<vacío>}"
[ -d "$DOTFILES_DIR" ] || die "no encuentro el directorio de dotfiles: $DOTFILES_DIR"
if [ "$DRY_RUN" -eq 0 ] && [ ! -w "$HOME_DIR" ]; then
  die "no tengo permiso de escritura en $HOME_DIR"
fi

# Verificar todo antes de tocar nada (evita instalaciones a medias).
for item in "${DIR_ITEMS[@]}"; do
  [ -d "$DOTFILES_DIR/$item" ] || die "falta el directorio en el repo: dotfiles/$item"
done
for item in "${FILE_ITEMS[@]}" "${TEMPLATE_ITEMS[@]}"; do
  [ -f "$DOTFILES_DIR/$item" ] || die "falta el archivo en el repo: dotfiles/$item"
done
for item in "${DIR_ITEMS[@]}" "${FILE_ITEMS[@]}" "${TEMPLATE_ITEMS[@]}"; do
  case "$item" in
    /*|..|../*|*/../*|*/..)
      die "ruta no permitida en la lista de instalación: $item"
      ;;
  esac
done

backup_existing() {
  local item="$1"
  local dst="$HOME_DIR/$item"

  if [ ! -e "$dst" ] && [ ! -L "$dst" ]; then
    return 0
  fi

  if [ "$DRY_RUN" -eq 1 ]; then
    printf '[dry-run] respaldar %s -> %s/%s\n' "$dst" "$BACKUP_DIR" "$item"
    return 0
  fi

  if [ "$BACKUP_CREATED" -eq 0 ]; then
    mkdir -p -- "$BACKUP_DIR"
    chmod 700 -- "$BACKUP_DIR"
    BACKUP_CREATED=1
  fi
  mkdir -p -- "$(dirname -- "$BACKUP_DIR/$item")"
  mv -- "$dst" "$BACKUP_DIR/$item"
  printf '  respaldo: %s\n' "$item"
}

install_dir_item() {
  local item="$1"
  local src="$DOTFILES_DIR/$item"
  local dst="$HOME_DIR/$item"

  backup_existing "$item"
  if [ "$DRY_RUN" -eq 1 ]; then
    printf '[dry-run] copiar directorio %s\n' "$item"
    return 0
  fi

  mkdir -p -- "$(dirname -- "$dst")"
  cp -a -- "$src" "$dst"
  printf '  ✓ %s/\n' "$item"
}

install_file_item() {
  local item="$1"
  local src="$DOTFILES_DIR/$item"
  local dst="$HOME_DIR/$item"

  backup_existing "$item"
  if [ "$DRY_RUN" -eq 1 ]; then
    printf '[dry-run] copiar archivo %s\n' "$item"
    return 0
  fi

  mkdir -p -- "$(dirname -- "$dst")"
  cp -a -- "$src" "$dst"
  printf '  ✓ %s\n' "$item"
}

render_template_item() {
  local item="$1"
  local src="$DOTFILES_DIR/$item"
  local dst="$HOME_DIR/$item"

  if [ "$DRY_RUN" -eq 1 ]; then
    printf '[dry-run] personalizar @HOME@ en %s\n' "$item"
    return 0
  fi

  [ -f "$dst" ] || die "no existe $dst para personalizar"
  local tmp="$dst.tmp.$$"
  local line
  : > "$tmp"
  while IFS= read -r line || [ -n "$line" ]; do
    printf '%s\n' "${line//@HOME@/$HOME_DIR}" >> "$tmp"
  done < "$src"
  chmod 644 -- "$tmp"
  mv -- "$tmp" "$dst"
}

install_deps() {
  if [ "$INSTALL_DEPS" -eq 0 ]; then
    info "Dependencias de zsh omitidas (--no-deps)"
    return 0
  fi

  info "Preparando oh-my-zsh y plugins de zsh"
  if [ "$DRY_RUN" -eq 0 ] && ! command -v git >/dev/null 2>&1; then
    warn "git no está en PATH; se omite oh-my-zsh. Instala git y vuelve a ejecutar ./install.sh."
    return 0
  fi

  local omz="$HOME_DIR/.oh-my-zsh"
  if [ ! -d "$omz" ]; then
    if [ "$DRY_RUN" -eq 1 ]; then
      printf '[dry-run] git clone --depth=1 https://github.com/ohmyzsh/ohmyzsh.git %s\n' "$omz"
    else
      git clone --depth=1 https://github.com/ohmyzsh/ohmyzsh.git "$omz" \
        || warn "no se pudo clonar oh-my-zsh (¿sin red?)"
    fi
  fi

  if [ ! -d "$omz" ] && [ "$DRY_RUN" -eq 0 ]; then
    return 0
  fi

  local plugin_dir plugin_name plugin_url
  for spec in \
    "zsh-autosuggestions|https://github.com/zsh-users/zsh-autosuggestions.git" \
    "fast-syntax-highlighting|https://github.com/zdharma-continuum/fast-syntax-highlighting.git"; do
    plugin_name="${spec%%|*}"
    plugin_url="${spec#*|}"
    plugin_dir="$omz/custom/plugins/$plugin_name"

    if [ -d "$plugin_dir" ]; then
      continue
    fi
    if [ "$DRY_RUN" -eq 1 ]; then
      printf '[dry-run] git clone --depth=1 %s %s\n' "$plugin_url" "$plugin_dir"
    else
      git clone --depth=1 "$plugin_url" "$plugin_dir" \
        || warn "no se pudo clonar $plugin_name (¿sin red?)"
    fi
  done
}

check_runtime_commands() {
  local missing=()
  local cmd
  for cmd in \
    zsh git kitty sway waybar rofi dunst matugen swaybg swaylock \
    grim slurp wl-copy wl-paste cliphist jq notify-send playerctl \
    brightnessctl wlogout fc-cache; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
      missing+=("$cmd")
    fi
  done

  if [ "${#missing[@]}" -gt 0 ]; then
    warn "faltan comandos en PATH: ${missing[*]}"
    warn "los dotfiles quedaron instalados; esos programas deben venir de tu configuración de sistema."
  fi
}

if [ "$DRY_RUN" -eq 1 ]; then
  info "Simulación (--dry-run): no se modificará nada"
fi
info "Instalando dotfiles de usuario en $HOME_DIR"

info "Directorios de configuración"
for item in "${DIR_ITEMS[@]}"; do
  install_dir_item "$item"
done

info "Archivos individuales"
for item in "${FILE_ITEMS[@]}"; do
  install_file_item "$item"
done

info "Personalizando rutas de usuario"
for item in "${TEMPLATE_ITEMS[@]}"; do
  render_template_item "$item"
done

if [ "$DRY_RUN" -eq 0 ] && command -v fc-cache >/dev/null 2>&1; then
  fc-cache -f "$HOME_DIR/.local/share/fonts" >/dev/null 2>&1 \
    || warn "no se pudo actualizar la caché de fuentes del usuario"
fi

install_deps
check_runtime_commands

if [ "$DRY_RUN" -eq 1 ]; then
  info "Simulación terminada: no se escribió ni se clonó nada."
  exit 0
fi

if [ "$BACKUP_CREATED" -eq 1 ]; then
  info "Respaldo de lo reemplazado: $BACKUP_DIR"
fi
info "Listo. Los dotfiles quedaron en $HOME_DIR."
info "La configuración de sistema del repo no se instaló ni se modificó."
info "Cierra sesión y vuelve a entrar (o recarga el entorno) para aplicar los cambios."
