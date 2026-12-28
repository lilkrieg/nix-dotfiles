{ lib, pkgs, ... }:

{
  programs.sway = {
    enable = true;
    package = pkgs.swayfx;

    xwayland.enable = true;
    wrapperFeatures.gtk = true;

    # El módulo de NixOS añadiría foot, wmenu y pulseaudio por defecto.
    # Usamos los paquetes del sistema y el stack elegido.
    extraPackages = [ ];

    extraSessionCommands = ''
      export XDG_CURRENT_DESKTOP=sway
      export XDG_SESSION_TYPE=wayland
      export MOZ_ENABLE_WAYLAND=1
      export NIXOS_OZONE_WL=1
      export QT_QPA_PLATFORM='wayland;xcb'
      export QT_QPA_PLATFORMTHEME=qt6ct
      export ELECTRON_OZONE_PLATFORM_HINT=auto
      export XCURSOR_THEME=breeze_cursors
      export XCURSOR_SIZE=24
    '';
  };

  security.pam.services.swaylock = { };

  xdg.portal.extraPortals = with pkgs; [
    xdg-desktop-portal-wlr
    xdg-desktop-portal-gtk
  ];

  xdg.portal.config.sway = {
    # programs.sway sets this to "gtk" by default; we want wlr for
    # ScreenCast/Screenshot and gtk for the file chooser.
    default = lib.mkForce [
      "gtk"
      "wlr"
    ];
    "org.freedesktop.impl.portal.ScreenCast" = [ "wlr" ];
    "org.freedesktop.impl.portal.Screenshot" = [ "wlr" ];
  };

  environment.systemPackages = with pkgs; [
    polkit_gnome
    lm_sensors
  ];
}
