# PLANTILLA de referencia para la ThinkPad T14 Gen 3.
#
# install.sh NO copia ni modifica este archivo. Antes de construir o activar
# la configuración en la máquina nueva, reemplazarlo por el archivo real que
# genera el instalador de NixOS (contiene los UUID de TU disco):
#
#   cp /etc/nixos/hardware-configuration.nix \
#      <ruta-al-repo>/nixos-config/hosts/thinkpad-t14-g3/hardware-configuration.nix
#
# Si el archivo real no existe, regenerarlo con:
#
#   sudo nixos-generate-config --root /
#
# Esta versión de ejemplo sirve solo para que el flake evalúe antes de eso;
# los UUID de abajo son placeholders y no deben usarse para arrancar.
{ config, lib, modulesPath, ... }:

{
  imports = [
    (modulesPath + "/installer/scan/not-detected.nix")
  ];

  boot.initrd.availableKernelModules = [
    "nvme"
    "xhci_pci"
    "thunderbolt"
    "usb_storage"
    "sd_mod"
    "rtsx_pci_sdmmc"
  ];
  boot.initrd.kernelModules = [ ];
  boot.kernelModules = [ ];
  boot.extraModulePackages = [ ];

  # Placeholder: se reemplaza por los UUID/labels reales generados en la T14.
  fileSystems."/" = {
    device = "/dev/disk/by-label/nixos";
    fsType = "ext4";
  };

  fileSystems."/boot" = {
    device = "/dev/disk/by-label/BOOT";
    fsType = "vfat";
    options = [ "fmask=0077" "dmask=0077" ];
  };

  swapDevices = [ ];

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
}
