# nix-dotfiles

Dotfiles de usuario portables y configuración NixOS **de referencia** para una ThinkPad T14 Gen 3 (incluye también el host de escritorio `kr13g` como referencia). El entorno visual es SwayFX + Waybar + Dunst + Rofi + Matugen, con estética retro IBM VGA, GTK/Qt coherentes y sin Home Manager.

> **Regla de seguridad principal:** [`install.sh`](./install.sh) solo instala dotfiles dentro de `$HOME`. No usa `sudo`, no instala paquetes, no toca `/etc`, no modifica usuarios ni contraseñas, no toca `~/nixos` y no aplica la configuración NixOS. [`nixos-config/`](./nixos-config) es material de referencia para revisar y adaptar manualmente (por ejemplo con OpenCode); el instalador nunca lo lee ni lo ejecuta.

## Contenido del repositorio

| Ruta | Qué es |
| --- | --- |
| `install.sh` | Instalador seguro de usuario con respaldo previo, `--dry-run`, `--no-deps` y `--help`. |
| `dotfiles/` | Dotfiles ya materializados y listos para copiar en `$HOME` (sin enlaces a Nix Store ni a Home Manager). |
| `nixos-config/` | Configuración NixOS de referencia **solo de sistema**, sin Home Manager. No la instala ni la activa `install.sh`. |
| `nixos-config/OPENCODE.md` | Checklist paso a paso para adaptar la configuración de sistema en la ThinkPad con OpenCode. |
| `AGENTS.md` | Reglas para agentes que editen este repositorio. |
| `SHA256SUMS` | Huellas SHA-256 de todos los archivos versionados (excepto el propio archivo). |

## Instalación de los dotfiles

Requisitos mínimos: `bash`, utilidades básicas de `coreutils` y, si no se usa `--no-deps`, `git` con acceso a GitHub. Los programas de escritorio (SwayFX, Waybar, Kitty, Rofi, Matugen, etc.) deben venir de la configuración del sistema; el instalador no los instala, solo avisa si faltan.

```bash
git clone https://github.com/lilkrieg/nix-dotfiles.git ~/nix-dotfiles
cd ~/nix-dotfiles

# 1) Ver qué haría sin escribir nada
./install.sh --dry-run

# 2) Instalar (clona oh-my-zsh y sus plugins si faltan)
./install.sh

# Alternativa sin red ni dependencias de zsh
./install.sh --no-deps
```

Opciones:

```text
--dry-run   Muestra lo que haría sin escribir ni clonar nada.
--no-deps   No clona oh-my-zsh ni sus plugins.
-h, --help  Muestra la ayuda.
```

### Qué hace `install.sh`

- Se niega a ejecutarse como `root` y exige un `HOME` válido con permisos de escritura.
- Verifica que todos los archivos de origen existan antes de modificar nada.
- Si el destino ya existe, lo mueve primero a un respaldo dentro de `$HOME`.
- Copia los dotfiles y personaliza `@HOME@` en `qt5ct.conf` y `qt6ct.conf` con tu `$HOME` real.
- Actualiza la caché de fuentes del usuario con `fc-cache` si está disponible.
- Clona `oh-my-zsh`, `zsh-autosuggestions` y `fast-syntax-highlighting` dentro de `~/.oh-my-zsh` solo si faltan (se omite con `--no-deps`).
- Comprueba comandos de runtime y muestra un aviso con los que falten, sin instalar nada.

### Qué NO hace `install.sh`

- No usa `sudo` ni privilegios de administrador.
- No instala paquetes ni modifica el perfil del sistema.
- No toca `/etc`, `/etc/nixos`, `~/nixos` ni `nixos-config/`.
- No ejecuta `nixos-rebuild`, `nix`, `switch`, `build` ni nada equivalente.
- No crea, modifica ni desbloquea usuarios, contraseñas, grupos o `sudoers`.
- No descarga nada aparte de los tres repositorios de zsh indicados (y con `--no-deps` no hace ninguna petición de red).
- No borra respaldos anteriores.

### Respaldos

Cada ejecución real que reemplace algo crea un directorio privado (modo `700`):

```text
~/.local/state/dotfiles-backups/<AAAAMMDD-HHMMSS>-<pid>/
```

Dentro se guarda cada ruta reemplazada conservando su ruta relativa a `$HOME`. Los symlinks se mueven como symlinks y los directorios completos se mueven enteros. Para restaurar un elemento:

```bash
BK="$HOME/.local/state/dotfiles-backups/<timestamp>-<pid>"

# Ejemplo: restaurar el directorio sway anterior
rm -rf "$HOME/.config/sway"
cp -a "$BK/.config/sway" "$HOME/.config/sway"
```

Los directorios que se reemplazan completos son: `.config/hypr`, `.config/sway`, `.config/waybar`, `.config/kitty`, `.config/rofi`, `.config/matugen`, `.config/dunst`, `.config/swaylock`, `.config/gtk-3.0`, `.config/gtk-4.0`, `.config/qt6ct`, `.config/qt5ct`, `.config/nvim`, `.config/yazi`, `.config/cava`, `.config/bat`, `.config/btop`, `.config/lazygit`, `.config/fastfetch`, `.config/opencode` y `.config/quickshell`. Los demás elementos se respaldan archivo por archivo.

## Qué incluye `dotfiles/`

- **Shell:** `.zshrc` con Oh My Zsh, plugins, Starship, zoxide, aliases y PATH a `~/.local/bin`.
- **Sway/Wayland:** `.config/sway`, `.config/waybar`, `.config/kitty`, `.config/rofi`, `.config/dunst`, `.config/swaylock` y `.config/hypr`.
- **Color y tema:** `.config/matugen` (configuración, presets y plantillas), paletas base generadas con `#cdc991`, CSS de GTK 3/4, colores de Qt5ct/Qt6ct, `.gtkrc-2.0`, `.config/kded6rc` (evita que Plasma pise GTK) y `.icons/default/index.theme` (cursor `breeze_cursors`).
- **Aplicaciones:** configuraciones de Neovim/LazyVim, Yazi, CAVA, bat, btop, lazygit, fastfetch, VSCodium, OpenCode y Quickshell.
- **Fuentes y fondos:** `PxPlus_IBM_VGA8.ttf`, `LibertinusMono-Regular.otf` y los wallpapers `noctalia.jpg` y `default.png`.
- **Scripts en `.local/bin`:**

| Script | Uso |
| --- | --- |
| `theme-set image <ruta>` | Cambia el wallpaper y regenera toda la paleta con Matugen. |
| `theme-set color <#rrggbb>` | Regenera la paleta desde un color. |
| `theme-set preset <nombre>` | Aplica un preset de `presets.tsv`. |
| `theme-menu` | Menú Rofi con presets y wallpapers de `~/Pictures/Wallpapers`. |
| `theme-reload` | Recarga Waybar y Dunst (y Sway si hay sesión activa). |
| `screenshot [full\|region\|clipboard]` | Captura con `grim`/`slurp` y copia con `wl-copy`. |
| `clipboard-history` | Historial de portapapeles con `cliphist` y Rofi. |
| `power-menu` | Menú Rofi de bloqueo, cierre de sesión, suspensión, reinicio y apagado. |
| `start-wallpaper` | Arranca `swaybg` con el último wallpaper o el fallback incluido. |
| `polkit-agent` | Lanza el primer agente Polkit instalado que encuentre. |

Notas prácticas:

- La salida por defecto de Sway es `eDP-1` (ThinkPad). Para otro monitor edita `~/.config/sway/outputs.conf`. Waybar declara `["eDP-1", "DP-1"]`; ajústalo si usas otras salidas.
- Los scripts asumen que sus dependencias están en `PATH`; no usan rutas de Nix Store.
- VSCodium conserva la ruta `/run/current-system/sw/bin/qtpaths` porque es específica de NixOS; si usas otra distribución, ajústala.
- `dotfiles/.config/opencode/package.json`, `package-lock.json` y `.gitignore` se versionan a propósito (con `git add -f` si se reimporta el repo) porque forman parte de la configuración de OpenCode. Nunca se versiona `node_modules/`.

## Dependencias de runtime

El instalador no instala paquetes, pero estos comandos deben existir en el sistema para que las configuraciones funcionen:

- **Base:** `zsh`, `git`, `fc-cache` (fontconfig), `procps` (`pkill`), `findutils`, `jq`.
- **Wayland/Sway:** `swayfx` (o `sway`), `waybar`, `dunst`, `rofi`, `kitty`, `swaybg`, `swaylock`, `swayidle`, `grim`, `slurp`, `wl-clipboard`, `cliphist`, `wlogout`, `brightnessctl`, `playerctl`, `libnotify`, `matugen`.
- **Escritorio:** `librewolf`, `dolphin`, `neovim`, `yazi`, `cava`, `fastfetch`, `btop`, `bat`, `eza`, `starship`, `zoxide`, `fzf`, `fd`, `cowsay`, `fortune`, `networkmanagerapplet`, `pavucontrol`, `wireplumber` (`wpctl`), un agente Polkit (`polkit-kde-agent-1` o `polkit_gnome`).
- **Temas:** `adw-gtk3`, `papirus-icon-theme`, `qt5ct`, `qt6ct`, `breeze` (cursores), `libertinus` y `nerd-fonts.jetbrains-mono`/`nerd-fonts.symbols-only` para glifos de Waybar.

`nixos-config/` incluye equivalentes de estos paquetes en sus módulos, pero **no se instalan automáticamente**. El instalador solo verifica un subconjunto de comandos y avisa de los que faltan.

## Primeros pasos tras instalar

1. Cierra sesión y vuelve a entrar (o recarga Sway/Waybar/Dunst) para aplicar los cambios.
2. Si tu shell no es `zsh`, cámbialo con `chsh -s "$(command -v zsh)"` (lo hace el administrador de tu cuenta, no `install.sh`).
3. Prueba el tema en una terminal:

   ```bash
   theme-set preset "Noctalia Green"
   theme-set color "#ffb000"
   theme-menu
   ```

4. Si Waybar no aparece, revisa que la salida configurada coincida con la de tu monitor y ejecuta `waybar` desde una terminal dentro de Sway para ver errores.

## Configuración NixOS de referencia

[`nixos-config/`](./nixos-config) contiene `flake.nix`, `flake.lock`, `configuration.nix`, `modules/` y `hosts/` para los hosts `kr13g` y `kr13g-t14`. Se eliminó Home Manager del flake y del lock; los archivos de usuario viven ahora en `dotfiles/`.

Antes de usar esta configuración en una máquina real:

- Lee [`nixos-config/README.md`](./nixos-config/README.md) y sigue [`nixos-config/OPENCODE.md`](./nixos-config/OPENCODE.md).
- Copia el `/etc/nixos/hardware-configuration.nix` real de la ThinkPad al host `thinkpad-t14-g3` (la versión del repo es solo una plantilla con placeholders).
- Ajusta `kr13g.thinkpad.cpuVariant` según el CPU real (`amd` o `intel`).
- Mantén `users.mutableUsers = true` y **no** definas `hashedPassword` ni `initialPassword`.
- Mantén Plasma como sesión por defecto y como fallback mientras validas Sway/Hyprland.
- Construye y valida antes de activar; nunca ejecutes `switch` a ciegas.

## Validación rápida

```bash
bash -n install.sh
for f in install.sh dotfiles/.local/bin/* dotfiles/.config/waybar/kblayout.sh; do bash -n "$f"; done
./install.sh --dry-run --no-deps
sha256sum -c SHA256SUMS

cd nixos-config
nix --extra-experimental-features "nix-command flakes" flake show --no-write-lock-file
```

No hay secretos, tokens, hashes de contraseñas, historiales de shell ni `node_modules` en el repositorio. Los respaldos que genere el instalador se quedan solo en tu `$HOME`.
