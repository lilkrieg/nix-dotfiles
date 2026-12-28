# nixos-config — configuración NixOS de referencia (solo sistema)

Esta carpeta contiene la configuración **de sistema** para los hosts `kr13g` (escritorio AMD de referencia) y `kr13g-t14` (ThinkPad T14 Gen 3). Es material de referencia para revisar, adaptar y validar manualmente; **no forma parte de `install.sh`** y el instalador nunca la copia, evalúa ni activa.

> **No ejecutes `nixos-rebuild switch` ni `boot` sin leer y completar el checklist de [`OPENCODE.md`](./OPENCODE.md).** La configuración anterior provocó un bloqueo de acceso por no conservar una contraseña utilizable. Aquí la seguridad de acceso es prioritaria.

## Qué cambió respecto a la configuración anterior

- Se eliminó Home Manager de `flake.nix` y `flake.lock` (incluido el nodo `home-manager`). Los archivos de usuario se materializaron como dotfiles independientes en [`../dotfiles/`](../dotfiles) y los instala [`../install.sh`](../install.sh) dentro de `$HOME`.
- El flake solo declara `nixosConfigurations.kr13g` y `nixosConfigurations.kr13g-t14`; no hay `homeManagerConfiguration` ni módulos `home.*`.
- Los paquetes que antes aportaba Home Manager (`btop`, `cowsay`, `fortune`, `fd`, `fzf`, `adw-gtk3`, `breeze`, `libertinus`, etc.) y los necesarios para los dotfiles standalone (`procps`, `findutils`, `kdePackages.dolphin`) se declararon en los módulos del sistema.
- `modules/users.nix` fija explícitamente `users.mutableUsers = true` y no define contraseñas.
- Se conservan las revisiones bloqueadas de `nixpkgs` y `noctalia` del `flake.lock` original.

## Estructura

```text
nixos-config/
├── flake.nix                 # nixosConfigurations.kr13g y kr13g-t14 (sin Home Manager)
├── flake.lock                # nixpkgs + noctalia fijados; sin nodo home-manager
├── configuration.nix         # imports comunes y system.stateVersion
├── modules/
│   ├── core.nix              # boot, locale, flatpak, nixpkgs.config, locate
│   ├── users.nix             # usuario h3rkr13g + mutableUsers = true (sin contraseñas)
│   ├── networking.nix        # NetworkManager, Bluetooth, Blueman
│   ├── audio.nix             # PipeWire + rtkit
│   ├── graphics.nix          # gráficos + firmware redistribuible
│   ├── fonts.nix             # JetBrains Mono, símbolos Nerd Font, Libertinus
│   ├── shell.nix             # zsh, starship, zoxide
│   ├── printing.nix          # CUPS, Avahi, IPP-over-USB
│   ├── applications.nix      # paquetes del sistema (incluye dependencias de los dotfiles)
│   ├── optimization.nix      # zram, sysctl, GC de Nix, fstrim
│   ├── hardware/
│   │   └── thinkpad-t14-g3.nix  # opciones kr13g.thinkpad (CPU Intel/AMD, fwupd, etc.)
│   └── desktop/
│       ├── sddm.nix          # X11 + SDDM + Plasma 6; defaultSession = "plasma"
│       ├── hyprland.nix      # Hyprland con UWSM y XWayland
│       ├── noctalia.nix      # Noctalia (fallback de Hyprland)
│       ├── portals.nix       # xdg.portal
│       └── sway.nix          # SwayFX, PAM de swaylock, portales wlr/gtk, polkit_gnome
└── hosts/
    ├── kr13g/                # escritorio AMD de referencia (UUID reales del escritorio)
    └── thinkpad-t14-g3/      # host de la ThinkPad (hardware-configuration es plantilla)
```

## Seguridad de acceso (obligatorio)

El bloqueo anterior ocurrió porque la configuración migrada dejó a `h3rkr13g` sin una contraseña utilizable. Para evitarlo:

1. **No definir contraseñas en NixOS.** En `modules/users.nix` deben permanecer `users.mutableUsers = true` y **ninguno** de estos campos para `h3rkr13g`: `hashedPassword`, `hashedPasswordFile`, `initialPassword`. La contraseña real vive en `/etc/shadow` y se conserva entre generaciones mientras los usuarios sean mutables.
2. **Verificar la contraseña antes de activar.** En la máquina destino, como usuario normal:

   ```bash
   passwd -S "$USER"
   ```

   La segunda columna debe ser `P` (password utilizable). Si es `L` (bloqueada) o `NP` (sin contraseña), no ejecutes ninguna activación: resuelve el acceso primero con `passwd` o desde una sesión de rescate.
3. **Probar un login real y `sudo` antes del cambio.** Abre una TTY (`Ctrl+Alt+F3`), inicia sesión con `h3rkr13g` y su contraseña actual, y comprueba `sudo -v`. Mantén esa sesión abierta durante la activación.
4. **No desactivar `mutableUsers`.** Si en el futuro se quisiera usar `mutableUsers = false`, primero habría que generar y probar un hash real con `mkpasswd`, y aun así no es necesario para esta migración.
5. **Mantener Plasma como respaldo.** `services.displayManager.defaultSession` debe seguir en `"plasma"` y SDDM, Plasma 6 y X11 deben seguir habilitados durante la primera activación. Cambiar la sesión por defecto a Sway es un cambio posterior y separado.

## Adaptación en la ThinkPad

El procedimiento completo y el checklist para OpenCode están en [`OPENCODE.md`](./OPENCODE.md). Resumen:

1. Copiar la configuración real de disco desde `/etc/nixos/hardware-configuration.nix` a `hosts/thinkpad-t14-g3/hardware-configuration.nix` (reemplazando la plantilla).
2. Ajustar `kr13g.thinkpad.cpuVariant` a `"intel"` o `"amd"` según el CPU real.
3. Verificar que el hostname/atributo del flake sea el deseado (`kr13g-t14`).
4. Comprobar `passwd -S "$USER"` y probar login en TTY.
5. Construir sin activar:

   ```bash
   cd ~/nix-dotfiles
   nixos-rebuild build --flake "$PWD/nixos-config#kr13g-t14"
   ```

   Debe terminar sin errores y crear `./result` (ignorado por Git). Si falla, no continuar.
6. Solo con autorización explícita del usuario, activar de forma segura. Se recomienda `boot` en lugar de `switch` para la primera vez, porque prepara la próxima generación sin tocar la sesión en curso:

   ```bash
   sudo nixos-rebuild boot --flake "$PWD/nixos-config#kr13g-t14"
   ```

   Después, reiniciar y validar el login por TTY y en SDDM/Plasma. `sudo nixos-rebuild switch --flake ...` solo debe usarse si el usuario lo autoriza expresamente y ya existe una sesión/TTY de rescate abierta.

## Notas importantes

- **`hosts/thinkpad-t14-g3/hardware-configuration.nix` es una plantilla** con dispositivos placeholder (`/dev/disk/by-label/nixos` y `BOOT`). No sirve para arrancar una máquina real; debe reemplazarse por el archivo generado por el instalador de NixOS.
- **`hosts/kr13g/hardware-configuration.nix` contiene UUID del escritorio de origen.** No se debe copiar a la ThinkPad.
- **Rutas estables:** si el repositorio se mueve de carpeta, la próxima construcción debe apuntar a la nueva ruta del flake. No se debe sobrescribir `~/nixos` ni `/etc/nixos` automáticamente; el instalador no lo hace y el checklist tampoco lo asume.
- **No hay Home Manager:** los archivos de `~/.config` instalados por `install.sh` quedan fuera del control de NixOS. Editar un dotfile no requiere reconstruir el sistema; cambiar un paquete o módulo sí.
- **Fuentes:** `PxPlus_IBM_VGA8.ttf` se instala como dotfile en `~/.local/share/fonts` y `Libertinus` se añade a `fonts.packages` del sistema (Waybar usa Libertinus Mono).
- **Dependencias de los dotfiles:** los paquetes de runtime están declarados en `modules/applications.nix`, `modules/fonts.nix`, `modules/desktop/sway.nix`, `modules/shell.nix`, etc. `install.sh` no instala paquetes; si se añade un dotfile nuevo que necesite un comando, hay que añadirlo también aquí o documentar el requisito.
- **Secretos:** este directorio no contiene contraseñas, hashes, tokens ni claves. No añadirlos nunca; tampoco copiar `/etc/shadow` ni credenciales al repositorio.

## Validación de referencia

Estas comprobaciones ya se ejecutaron al preparar el repositorio y no activan nada:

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
done
```

Resultado esperado en ambos hosts: `mutableUsers: true`, `hashedPassword: null`, `initialPassword: null` y `defaultSession: "plasma"`. La evaluación completa de `config.system.build.toplevel.drvPath` también debe producir una derivación `nixos-system-kr13g...drv` / `nixos-system-kr13g-t14...drv` sin errores.
