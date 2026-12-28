{ config, lib, pkgs, ... }:

let
  cfg = config.kr13g.thinkpad;
in
{
  options.kr13g.thinkpad = {
    enable = lib.mkEnableOption "soporte para ThinkPad T14 Gen 3";

    cpuVariant = lib.mkOption {
      type = lib.types.enum [ "intel" "amd" ];
      default = "intel";
      description = ''
        Variante de CPU de la ThinkPad T14 Gen 3:
        "intel" (Core 12ª gen + Iris Xe) o "amd" (Ryzen 6000 PRO + Radeon 680M).
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    # Actualizaciones de BIOS/EC/Thunderbolt por LVFS (fwupd).
    services.fwupd.enable = true;

    # Perfiles de energía (los usa Plasma/Powerdevil). No habilitar TLP a la vez.
    services.power-profiles-daemon.enable = true;
    services.upower.enable = true;

    # Touchpad y TrackPoint (libinput en Wayland; regla udev para botón central).
    services.libinput.enable = true;
    hardware.trackpoint.emulateWheel = true;

    # Lector de huellas (si el modelo lo trae): enrolar con `fprintd-enroll`.
    services.fprintd.enable = true;

    # Módulo ACPI de ThinkPad (Fn, batería, ventiladores, luz del teclado).
    boot.kernelModules = [ "thinkpad_acpi" ];

    # CPU: microcódigo y gestión térmica según la variante.
    hardware.cpu.intel.updateMicrocode = cfg.cpuVariant == "intel";
    hardware.cpu.amd.updateMicrocode = cfg.cpuVariant == "amd";
    services.thermald.enable = cfg.cpuVariant == "intel";

    # P-state activo en Ryzen 6000 (mejor gestión de frecuencia que passive).
    boot.kernelParams = lib.optionals (cfg.cpuVariant == "amd") [ "amd_pstate=active" ];

    environment.systemPackages = with pkgs; [
      fprintd
      lm_sensors
    ];
  };
}
