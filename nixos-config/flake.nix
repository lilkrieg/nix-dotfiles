{
  description = "Configuración NixOS de referencia (solo sistema) para kr13g / ThinkPad T14 Gen 3. Los dotfiles de usuario viven fuera de este flake.";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    noctalia = {
      url = "github:noctalia-dev/noctalia";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { nixpkgs, ... }@inputs:
    let
      # Un host = configuración común + módulo de host (hardware y ajustes
      # propios de la máquina). Este flake NO gestiona archivos de usuario:
      # los dotfiles se instalan aparte con ../install.sh.
      mkHost = hostModule: nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";

        modules = [
          ./configuration.nix
          hostModule

          inputs.noctalia.nixosModules.default
        ];
      };
    in
    {
      nixosConfigurations = {
        # Escritorio AMD de referencia (Ryzen 7 7700X).
        kr13g = mkHost ./hosts/kr13g;

        # ThinkPad T14 Gen 3 (Intel o AMD; ver kr13g.thinkpad.cpuVariant).
        kr13g-t14 = mkHost ./hosts/thinkpad-t14-g3;
      };
    };
}
