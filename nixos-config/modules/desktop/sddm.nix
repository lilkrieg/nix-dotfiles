{ ... }:

{
  services.xserver.enable = true;
  services.displayManager.sddm.enable = true;
  services.desktopManager.plasma6.enable = true;

  # Se mantiene Plasma como fallback durante la transición.
  # El cambio a "sway" se hará solo después de validar la sesión en la
  # máquina nueva. No cambiar esta línea durante una migración inicial.
  services.displayManager.defaultSession = "plasma";

  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };
}
