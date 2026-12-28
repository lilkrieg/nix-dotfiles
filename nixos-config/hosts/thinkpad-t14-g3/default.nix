{ ... }:

# ThinkPad T14 Gen 3.
# El hostname debe coincidir con el atributo del flake (kr13g-t14) para que
# `nixos-rebuild build --flake <ruta>/nixos-config#kr13g-t14` funcione sin
# cambios. Este archivo NO lo modifica install.sh.
{
  imports = [
    ./hardware-configuration.nix
    ../../modules/hardware/thinkpad-t14-g3.nix
  ];

  networking.hostName = "kr13g-t14";

  kr13g.thinkpad.enable = true;

  # "intel" para las T14 Gen 3 con Core 12ª gen (Iris Xe).
  # "amd" para las T14 Gen 3 con Ryzen 6000 PRO (Radeon 680M).
  # Ajustar manualmente en la máquina nueva según `lscpu` (fabricante y
  # modelo); install.sh no toca esta configuración.
  kr13g.thinkpad.cpuVariant = "intel";
}
