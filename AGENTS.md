# AGENTS.md

Guía para agentes (OpenCode u otros) que trabajen en este repositorio. Leer antes de modificar cualquier archivo.

## Límites de seguridad (no negociables)

1. **`install.sh` es solo de usuario.** Debe ejecutarse sin privilegios, escribir únicamente bajo `$HOME` (incluido `$HOME/.local/state/dotfiles-backups/`) y respaldar lo que reemplace. No debe:
   - invocar ni mencionar `sudo`, `nixos-rebuild`, `nix`, `flake`, `switch`, `passwd`, `useradd`, `usermod`, `shadow`, `/etc/` ni `configuration.nix` (hay una comprobación estática más abajo);
   - tocar `/etc`, `/etc/nixos`, `~/nixos` ni `nixos-config/`;
   - gestionar usuarios, contraseñas, grupos o permisos de administrador;
   - instalar paquetes del sistema ni ejecutar partes de `nixos-config/`.
2. **`nixos-config/` es solo referencia de sistema.** No se carga desde `install.sh`, no se instala en `$HOME` y no debe volver a incluir Home Manager. Cualquier cambio de sistema debe validarse con `nix eval`/`nix build` de la derivación antes de sugerir activarlo.
3. **Seguridad de acceso en NixOS:**
   - Mantener `users.mutableUsers = true`.
   - Nunca añadir `hashedPassword`, `hashedPasswordFile` ni `initialPassword` para `h3rkr13g` (ni desactivar usuarios mutables sin un hash válido y probado).
   - Mantener `services.displayManager.defaultSession = "plasma"`, SDDM, Plasma y X11 como fallback hasta validar Sway en una sesión real.
   - No reemplazar `hosts/thinkpad-t14-g3/hardware-configuration.nix` por datos inventados: en la máquina destino debe copiarse el `/etc/nixos/hardware-configuration.nix` real.
4. **Secretos:** nunca versionar tokens, credenciales, contraseñas, hashes de contraseñas, claves privadas, historiales de shell, `node_modules/`, `.env` reales ni respaldos de usuario. No imprimir el contenido de `~/.config/git/credentials` ni variables con tokens.

## Mapa del repositorio

- `dotfiles/`: árbol materializado que se copia tal cual a `$HOME` (ya no hay enlaces simbólicos a `~/nixos`/Nix Store).
- `install.sh`: listas `DIR_ITEMS`, `FILE_ITEMS` y `TEMPLATE_ITEMS`; cualquier archivo nuevo en `dotfiles/` debe quedar cubierto por una de ellas.
- `nixos-config/`: flake de sistema (`nixosConfigurations.kr13g` y `kr13g-t14`), módulos y hosts. `nixos-config/OPENCODE.md` contiene el procedimiento de adaptación en la ThinkPad.
- `SHA256SUMS`: hashes de todos los archivos versionados excepto el propio archivo.
- `README.md`: documentación para personas; `nixos-config/README.md`: referencia de sistema.

## Convenciones de edición

- Responder al usuario en español y mantener la documentación en español.
- Conservar el estilo existente (tabs/espacios y formato de cada configuración) y evitar reformateos masivos innecesarios.
- Los scripts en `dotfiles/.local/bin/` y `dotfiles/.config/waybar/kblayout.sh` deben conservar el bit ejecutable (`chmod 755`); `install.sh` también es ejecutable.
- Los archivos `qt5ct.conf` y `qt6ct.conf` usan el placeholder `@HOME@`; no introducir rutas absolutas de usuario. `install.sh` las sustituye al copiar.
- No introducir rutas `/home/h3rkr13g`, `/nix/store/...` nuevas ni dependencias de `hm_*`/Home Manager en `dotfiles/`. Excepciones conocidas y documentadas: `/run/current-system/sw/bin/qtpaths` en VSCodium, comprobaciones de `~/.nix-profile` en `.zshrc` y rutas de Polkit en `polkit-agent`.
- En `nixos-config/`, cualquier paquete que necesiten los dotfiles standalone debe declararse en los módulos del sistema (`modules/applications.nix`, `modules/fonts.nix`, etc.), no en un `home.packages` inexistente.
- `dotfiles/.config/opencode/.gitignore` ignora `package.json`, `package-lock.json` y a sí mismo. Esos archivos se versionan a propósito con `git add -f`; no añadir `node_modules/`.

## Validaciones obligatorias antes de confirmar cambios

### 1. Sintaxis y políticas de `install.sh` y scripts

```bash
cd ~/nix-dotfiles
chmod 755 install.sh
for f in install.sh dotfiles/.local/bin/* dotfiles/.config/waybar/kblayout.sh; do
  bash -n "$f" || exit 1
done

# install.sh no debe contener tokens de sistema/privilegios
grep -nEi 'sudo|nixos|nix|/etc/|passwd|flake|rebuild|switch|configuration\.nix|useradd|usermod|chpasswd|shadow' install.sh \
  && echo 'ERROR: token prohibido en install.sh' && exit 1 || echo 'install.sh OK'
```

### 2. Cobertura de `dotfiles/` por `install.sh`

Debe imprimir `faltan por cubrir: NINGUNO` y `items inexistentes: NINGUNO`. Si se añade un archivo, actualizar las listas del instalador:

```bash
python3 - <<'PY'
import os, subprocess
root = "dotfiles"
script = r'''
source <(sed -n "/^DIR_ITEMS=(/,/^)/p; /^FILE_ITEMS=(/,/^)/p; /^TEMPLATE_ITEMS=(/,/^)/p" install.sh)
printf "DIR %s\n" "${DIR_ITEMS[@]}"
printf "FILE %s\n" "${FILE_ITEMS[@]}"
printf "TPL %s\n" "${TEMPLATE_ITEMS[@]}"
'''
out = subprocess.check_output(["bash", "-c", script], text=True)
covered, dirs = set(), []
for line in out.splitlines():
    kind, item = line.split(" ", 1)
    covered.add(item)
    if kind == "DIR":
        dirs.append(item)
actual = {
    os.path.relpath(os.path.join(dp, fn), root)
    for dp, _, fns in os.walk(root) for fn in fns
}
missing = [f for f in sorted(actual) if f not in covered and not any(f.startswith(d + "/") for d in dirs)]
extra = [c for c in sorted(covered) if not os.path.exists(os.path.join(root, c))]
print("faltan por cubrir:", missing or "NINGUNO")
print("items inexistentes:", extra or "NINGUNO")
assert not missing and not extra
PY
```

### 3. Prueba real del instalador en un `HOME` temporal

Nunca probar la instalación real sobre el `$HOME` del usuario. Crear un directorio bajo `/tmp/opencode`, ejecutar `HOME="$TMP" bash ./install.sh --dry-run --no-deps`, comprobar que no crea archivos, y luego una instalación real con `--no-deps`. Verificar como mínimo:

- respaldo en `$TMP/.local/state/dotfiles-backups/...` con modo `700` (incluidos symlinks y directorios reemplazados);
- `@HOME@` sustituido por el `$TMP` real en `qt5ct.conf` y `qt6ct.conf`;
- scripts ejecutables y ausencia de `.oh-my-zsh` con `--no-deps`;
- que un segundo `install.sh --no-deps` crea otro respaldo y no deja archivos viejos en directorios reemplazados;
- que `--dry-run` no modifica hashes ni crea respaldos.

### 4. Validación de configuraciones de usuario

Con `HOME` temporal y sin sesión Wayland:

```bash
# SwayFX: validación de configuración con backend headless
mkdir -p /tmp/opencode/xdg-runtime && chmod 700 /tmp/opencode/xdg-runtime
XDG_RUNTIME_DIR=/tmp/opencode/xdg-runtime WLR_BACKENDS=headless \
  WLR_LIBINPUT_NO_DEVICES=1 WLR_RENDERER=pixman \
  sway -C -c "$TMP/.config/sway/config"

# Waybar (JSON) y Rofi (config + tema generado)
jq . "$TMP/.config/waybar/config" >/dev/null
HOME="$TMP" rofi -config "$TMP/.config/rofi/config.rasi" -dump-config >/dev/null
HOME="$TMP" rofi -config "$TMP/.config/rofi/config.rasi" -dump-theme >/dev/null

# Kitty: parseo real de la configuración (incluye themes/noctalia.conf)
HOME="$TMP" kitty +runpy "from kitty.config import load_config; o=load_config('$TMP/.config/kitty/kitty.conf'); print(o.font_family, o.background)"

# Matugen / theme-set
HOME="$TMP" XDG_STATE_HOME="$TMP/.local/state" "$TMP/.local/bin/theme-set" color '#33ff66'
# ...y comprobar que se regeneran sway/colors.conf, waybar/matugen.css, dunst, rofi, GTK, Qt y swaylock.
```

### 5. Validación de `nixos-config/` (si se tocó)

```bash
cd ~/nix-dotfiles/nixos-config
nix --extra-experimental-features "nix-command flakes" flake show --no-write-lock-file
for h in kr13g kr13g-t14; do
  nix --extra-experimental-features "nix-command flakes" eval --no-write-lock-file --json \
    ".#nixosConfigurations.$h.config" --apply 'c: {
      hostName = c.networking.hostName;
      mutableUsers = c.users.mutableUsers;
      hashedPassword = c.users.users.h3rkr13g.hashedPassword;
      initialPassword = c.users.users.h3rkr13g.initialPassword;
      defaultSession = c.services.displayManager.defaultSession;
    }'
  nix --extra-experimental-features "nix-command flakes" eval --no-write-lock-file --raw \
    ".#nixosConfigurations.$h.config.system.build.toplevel.drvPath"
done
```

Resultados esperados: `mutableUsers: true`, `hashedPassword: null`, `initialPassword: null`, `defaultSession: "plasma"` y una derivación `nixos-system-...drv` para cada host. No ejecutar `nixos-rebuild switch`, `test` ni `boot` sobre la máquina anfitriona como parte de una prueba rutinaria; `build` solo corresponde al validar la adaptación en la ThinkPad y sin activar.

### 6. Limpieza, checksums y Git

- Buscar secretos y rutas antiguas antes de commitear (sin imprimir credenciales):

  ```bash
  grep -rInE '/home/h3rkr13g|ghp_|github_pat_|gho_|BEGIN [A-Z ]*PRIVATE KEY|sk-[A-Za-z0-9]{20,}' \
    . --exclude-dir=.git --exclude=SHA256SUMS --exclude='*.ttf' --exclude='*.otf' --exclude='*.png' --exclude='*.jpg' \
    || echo 'sin coincidencias'
  ```

- Regenerar `SHA256SUMS` después de cualquier cambio (excluir `.git` y el propio archivo) y verificar:

  ```bash
  find . -type f ! -path './.git/*' ! -name SHA256SUMS -print0 \
    | LC_ALL=C sort -z | xargs -0 sha256sum > SHA256SUMS
  sha256sum -c SHA256SUMS >/dev/null && echo 'SHA256SUMS OK'
  ```

- Revisar `git status --short --ignored`; no debe haber `node_modules`, respaldos, historiales ni credenciales. Los archivos de `dotfiles/.config/opencode/` deben estar trackeados (`git ls-files dotfiles/.config/opencode`).
- No reescribir historia ni forzar push sin autorización explícita. Mantener commits claros y atómicos.

## Procedimiento en la ThinkPad (resumen)

1. Instalar solo dotfiles con `./install.sh --dry-run` y `./install.sh`.
2. Seguir [`nixos-config/OPENCODE.md`](./nixos-config/OPENCODE.md) para adaptar hardware, CPU, hostname y validar contraseña.
3. Construir la configuración como usuario normal con `nixos-rebuild build` y revisar que termine sin errores.
4. Solo con autorización explícita del usuario, aplicar con `sudo nixos-rebuild boot` (preferido) o `switch`; jamás ejecutarlo automáticamente ni sin verificar antes `passwd -S "$USER"` y tener una sesión/TTY de rescate.
