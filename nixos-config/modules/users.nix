{ pkgs, ... }:

{
  # SEGURIDAD DE ACCESO:
  # - No definir hashedPassword ni initialPassword aquí. La contraseña vive en
  #   /etc/shadow y se conserva entre generaciones mientras mutableUsers sea true.
  # - Nunca cambiar a mutableUsers = false sin un hashedPassword válido y probado
  #   antes con `passwd -S h3rkr13g` (debe mostrar estado P) y un login real en TTY.
  users.mutableUsers = true;

  users.users.h3rkr13g = {
    isNormalUser = true;
    description = "h3rkr13g";
    extraGroups = [
      "networkmanager"
      "wheel"
      "lp"
      "lpadmin"
    ];
    shell = pkgs.zsh;
    packages = with pkgs; [
      kdePackages.kate
    ];
  };
}
