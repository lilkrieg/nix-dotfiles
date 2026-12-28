{ pkgs, ... }:

# Configuración común a todos los hosts. Lo específico de cada máquina
# (hardware-configuration.nix, hostname, OpenRGB, ThinkPad...) vive en hosts/.
{
  imports = [
    ./modules/core.nix
    ./modules/users.nix
    ./modules/networking.nix
    ./modules/audio.nix
    ./modules/graphics.nix
    ./modules/fonts.nix
    ./modules/shell.nix
    ./modules/printing.nix
    ./modules/applications.nix
    ./modules/optimization.nix

    ./modules/desktop/sddm.nix
    ./modules/desktop/hyprland.nix
    ./modules/desktop/noctalia.nix
    ./modules/desktop/portals.nix
    ./modules/desktop/sway.nix
  ];

  system.stateVersion = "26.05";
}
