{ ... }:

{
  hardware.graphics.enable = true;

  # Needed for CPU microcode and firmware; the generated hardware file
  # ties AMD microcode updates to this option.
  hardware.enableRedistributableFirmware = true;
}
