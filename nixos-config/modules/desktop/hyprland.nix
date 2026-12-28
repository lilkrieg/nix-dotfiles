{ ... }:

{
  programs.hyprland = {
    enable = true;
    withUWSM = true;
    xwayland.enable = true;
  };

  # Qt6ct se activa por sesión (env.lua en Hyprland, extraSessionCommands en
  # Sway). No se exporta globalmente para no romper Plasma: con
  # QT_QPA_PLATFORMTHEME=qt6ct, Dolphin y el escritorio KDE ignoran su tema.
  # Los archivos ~/.config/qt6ct y ~/.config/qt5ct los instala install.sh
  # como dotfiles de usuario, no este módulo.
  environment.sessionVariables = {
    NIXOS_OZONE_WL = "1";
    MOZ_ENABLE_WAYLAND = "1";
  };
}
