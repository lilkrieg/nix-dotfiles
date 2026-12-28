{ pkgs, ... }:

{
  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
    nerd-fonts.symbols-only
    # Waybar usa Libertinus Mono. PxPlus IBM VGA8 se instala como dotfile en
    # ~/.local/share/fonts; si se quiere global, puede añadirse aquí también.
    libertinus
  ];
}
