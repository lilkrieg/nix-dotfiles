{ pkgs, ... }:

{
  # CUPS local: socket-activated y escuchando solo en localhost.
  # cups-browsed descubre impresoras de red vía DNS-SD/Avahi.
  services.printing = {
    enable = true;
    browsed.enable = true;
    drivers = with pkgs; [
      gutenprint
      foomatic-db-ppds
      hplip
      brlaser
      splix
      epson-escpr
      epson-escpr2
      postscript-lexmark
    ];
  };

  # Descubrimiento mDNS/DNS-SD (impresoras IPP Everywhere/AirPrint en red).
  services.avahi = {
    enable = true;
    nssmdns4 = true;
    openFirewall = true;
  };

  # Impresoras y escáneres USB compatibles con IPP Everywhere/AirScan.
  services.ipp-usb.enable = true;

  environment.systemPackages = with pkgs; [
    system-config-printer
    kdePackages.print-manager
  ];
}
