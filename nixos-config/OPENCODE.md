# OPENCODE.md — checklist para adaptar NixOS en la ThinkPad T14 Gen 3

Checklist operativo para un agente OpenCode (o una persona) que vaya a adaptar y activar esta configuración de sistema en la ThinkPad. La configuración de usuario ya se instala aparte con `../install.sh`; este documento trata **solo** de `nixos-config/`.

## Reglas de seguridad que no se negocian

- **No ejecutar `install.sh` con `sudo` ni como root.** El instalador es solo de usuario y no necesita privilegios.
- **No activar el sistema automáticamente.** Primero construir y validar; `sudo nixos-rebuild boot`, `test` o `switch` solo se ejecutan con autorización explícita del usuario y con el checklist de acceso completado.
- **Nunca definir `hashedPassword`, `hashedPasswordFile` ni `initialPassword` para `h3rkr13g`.** Mantener `users.mutableUsers = true`.
- **Mantener `services.displayManager.defaultSession = "plasma"`**, SDDM, Plasma 6 y X11 habilitados como fallback durante la migración. No cambiar la sesión por defecto a Sway en la primera activación.
- **No sustituir `hosts/thinkpad-t14-g3/hardware-configuration.nix` por datos inventados.** Copiar el archivo real de `/etc/nixos/hardware-configuration.nix` de la ThinkPad; los placeholders del repo no sirven para arrancar.
- **No copiar `hosts/kr13g/` a la ThinkPad.** Su `hardware-configuration.nix` contiene UUID del escritorio de origen.
- **No tocar `/etc/nixos` ni `~/nixos` sin respaldo y autorización.** El flake puede vivir en `~/nix-dotfiles/nixos-config`; no hace falta sobrescribir la configuración existente.
- **No guardar secretos** (contraseñas, hashes, tokens, claves, historiales) en el repositorio ni en `result`.

## 0. Contexto de la máquina

- Modelo: ThinkPad T14 Gen 3 (Intel de 12.ª gen o AMD Ryzen 6000 PRO).
- Usuario existente: `h3rkr13g` (debe conservar su contraseña actual).
- Host de referencia para la ThinkPad: `kr13g-t14`.
- Repositorio esperado: `~/nix-dotfiles` (o la ruta donde se haya clonado/copiado).
- Configuración de usuario: instalar antes o después con `./install.sh --dry-run` y `./install.sh`, nunca con privilegios.

## 1. Preparar los dotfiles (sin privilegios)

```bash
cd ~/nix-dotfiles
./install.sh --dry-run
./install.sh
```

Comprobar que termina sin errores. Esto no toca la configuración de sistema. No es necesario ejecutar `nixos-rebuild` para este paso.

## 2. Verificar el acceso antes de tocar NixOS

Ejecutar como `h3rkr13g` en una terminal/TTY real:

```bash
passwd -S "$USER"
id
sudo -v
```

Criterios de parada:

- `passwd -S "$USER"` debe mostrar `P` en la segunda columna. Si muestra `L` (bloqueada), `NP` (sin contraseña) o algo distinto de `P`, **detenerse**: resolver el acceso antes de continuar.
- `sudo -v` debe funcionar con la contraseña actual.
- Abrir una TTY adicional (`Ctrl+Alt+F3`) e iniciar sesión allí con `h3rkr13g`. Dejarla abierta durante la activación.
- Tener identificada la forma de volver a la generación anterior desde el menú de arranque (systemd-boot) o una sesión de rescate.

No continuar si no hay una forma comprobada de iniciar sesión como usuario y como root/administrador.

## 3. Copiar el hardware real y ajustar CPU/hostname

```bash
cd ~/nix-dotfiles

# Reemplazar la plantilla por el hardware real de ESTA ThinkPad
cp /etc/nixos/hardware-configuration.nix \
   nixos-config/hosts/thinkpad-t14-g3/hardware-configuration.nix

# Detectar el CPU
lscpu | grep -E 'Vendor ID|Model name'
grep -m1 'model name' /proc/cpuinfo
```

Editar `nixos-config/hosts/thinkpad-t14-g3/default.nix`:

- `kr13g.thinkpad.cpuVariant = "intel";` para Intel Core de 12.ª gen (Iris Xe).
- `kr13g.thinkpad.cpuVariant = "amd";` para AMD Ryzen 6000 PRO (Radeon 680M).
- Comprobar `hostname -s`: el host planeado es `kr13g-t14`. Si la máquina tiene otro hostname, decidir con el usuario si se cambia al de la configuración o si se renombra el atributo del flake y `networking.hostName` de forma coherente.

Comprobar que el archivo de hardware copiado tiene los UUID reales de la ThinkPad (no `/dev/disk/by-label/nixos` ni `BOOT`):

```bash
grep -nE 'fileSystems|device|fsType|swapDevices' \
  nixos-config/hosts/thinkpad-t14-g3/hardware-configuration.nix
```

## 4. Revisar el diff de seguridad

Antes de construir, confirmar en `nixos-config/`:

```bash
grep -rnE 'mutableUsers|hashedPassword|initialPassword|hashedPasswordFile' nixos-config --exclude=flake.lock
grep -n 'defaultSession' nixos-config/modules/desktop/sddm.nix
```

Debe verse:

- `users.mutableUsers = true;` en `modules/users.nix`.
- Ninguna asignación de `hashedPassword`, `hashedPasswordFile` ni `initialPassword`.
- `services.displayManager.defaultSession = "plasma";` en `modules/desktop/sddm.nix`.

Si algo de esto no se cumple, corregirlo antes de seguir.

## 5. Construir sin activar

Desde la raíz del repositorio:

```bash
cd ~/nix-dotfiles
nix --extra-experimental-features "nix-command flakes" flake show --no-write-lock-file
nixos-rebuild build --flake "$PWD/nixos-config#kr13g-t14"
```

Alternativa equivalente sin crear el enlace `result` si se prefiere:

```bash
nix --extra-experimental-features "nix-command flakes" build --no-link \
  "$PWD/nixos-config#nixosConfigurations.kr13g-t14.config.system.build.toplevel"
```

Si `nixos-rebuild` se queja de que las flakes están deshabilitadas, ejecutar el comando con `NIX_CONFIG='experimental-features = nix-command flakes'` delante (el módulo `core.nix` las habilita para las generaciones siguientes).

Criterios:

- La evaluación y la construcción deben terminar sin errores.
- `./result` (si se usó `nixos-rebuild build`) debe ser un enlace válido a una generación `nixos-system-kr13g-t14-...`.
- Si falla por un paquete, opción o lock, corregir el error y volver a construir; **no activar una configuración que no construye**.
- Revisar que el diff no haya añadido gestión de archivos de usuario (`home.*`, Home Manager) ni cambiado la sesión por defecto.

Comprobación opcional de los valores efectivos:

```bash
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

Esperado para ambos: `mutableUsers: true`, `hashedPassword: null`, `initialPassword: null`, `defaultSession: "plasma"`.

## 6. Activar solo con autorización explícita

Antes de pedir autorización, resumir al usuario:

- resultado de `passwd -S "$USER"` (`P`);
- que la sesión/TTY de rescate está abierta;
- que la construcción terminó correctamente;
- que Plasma seguirá siendo la sesión por defecto;
- que no se ha definido ninguna contraseña en Nix.

**Preferido para la primera activación:** preparar la próxima generación de arranque sin alterar la sesión actual.

```bash
cd ~/nix-dotfiles
# Solo tras autorización explícita:
sudo nixos-rebuild boot --flake "$PWD/nixos-config#kr13g-t14"
```

Después, reiniciar cuando el usuario lo indique y validar el arranque. Si el sistema no arranca o falla el login, seleccionar la generación anterior en el menú de arranque o usar la TTY de rescate.

**Solo si el usuario lo autoriza expresamente** puede usarse activación inmediata:

```bash
sudo nixos-rebuild switch --flake "$PWD/nixos-config#kr13g-t14"
```

No usar `test` como primera activación en una sesión remota o sin TTY de rescate.

## 7. Validar después de reiniciar

1. Iniciar sesión en una TTY con `h3rkr13g` y la contraseña de siempre.
2. Ejecutar:

   ```bash
   passwd -S "$USER"        # debe seguir mostrando P
   id
   sudo -v
   hostname -s
   ```

3. Comprobar que SDDM aparece y que la sesión **Plasma** inicia correctamente (fallback).
4. Probar una sesión Sway manualmente desde SDDM o desde una TTY; no cambiar todavía la sesión por defecto. Revisar Waybar, Dunst, Rofi, Kitty y los scripts de `~/.local/bin`.
5. Solo después de validar Sway en una sesión real, proponer como cambio separado `services.displayManager.defaultSession = "sway"`, con autorización y nueva validación.

## 8. Si algo falla

- **No hay login o la contraseña no funciona:** no reiniciar a ciegas; desde el menú de arranque elegir la generación anterior o entrar en una TTY de rescate. No editar `/etc/shadow` a mano salvo como último recurso con ayuda experta.
- **Falla la construcción:** corregir en el repo y repetir `nixos-rebuild build`. No usar `--impure` ni desactivar comprobaciones para “saltar” el error sin entenderlo.
- **Falla Sway pero Plasma funciona:** es un fallback esperado; revisar logs (`journalctl --user`, ejecutar `waybar`/`sway` desde TTY) sin tocar la sesión por defecto.
- **Rollback desde el sistema activo:** `sudo nixos-rebuild switch --rollback` (solo si hay acceso y autorización) o seleccionar la generación anterior en el cargador de arranque.

## 9. Archivos que no se deben modificar sin motivo explícito

- `nixos-config/modules/users.nix`: mantener `users.mutableUsers = true` y la ausencia de campos de contraseña.
- `nixos-config/modules/desktop/sddm.nix`: mantener `defaultSession = "plasma"` durante la migración.
- `nixos-config/hosts/thinkpad-t14-g3/hardware-configuration.nix`: solo debe contener el hardware real de la ThinkPad.
- `nixos-config/flake.lock`: no actualizar revisiones como parte de la migración inicial.
- `nixos-config/flake.nix`: no volver a añadir Home Manager ni `home-manager` como input.
- Cualquier archivo con secretos, hashes de contraseña o credenciales: nunca.

## Resumen para el agente

1. Instalar dotfiles solo con `./install.sh` (sin `sudo`).
2. Verificar `passwd -S "$USER"` = `P`, login en TTY y `sudo -v`.
3. Copiar el hardware real y ajustar `cpuVariant`.
4. Mantener `mutableUsers = true`, sin contraseñas declaradas y con Plasma por defecto.
5. Construir con `nixos-rebuild build` y revisar que no haya errores.
6. Pedir autorización explícita antes de `sudo nixos-rebuild boot` o `switch`.
7. Tras reiniciar, validar login por TTY, `passwd -S`, `sudo` y Plasma antes de probar Sway.
