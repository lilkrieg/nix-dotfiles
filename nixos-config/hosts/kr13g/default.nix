{ ... }:

{
  imports = [
    ./hardware-configuration.nix
  ];

  networking.hostName = "kr13g";

  # Iluminación RGB de la placa AMD del escritorio. No aplica a la ThinkPad.
  services.hardware.openrgb = {
    enable = true;
    motherboard = "amd";
  };
}
