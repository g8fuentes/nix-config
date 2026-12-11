{ pkgs }:
let
  base16Scheme = "${pkgs.base16-schemes}/share/themes/kanagawa.yaml";

  colors = builtins.listToAttrs (
    map
      (
        line:
        let
          m = builtins.match " *(base0[0-9A-F]): *\"#?([0-9a-fA-F]{6})\".*" line;
        in
        {
          name = builtins.elemAt m 0;
          value = "#" + pkgs.lib.toLower (builtins.elemAt m 1);
        }
      )
      (
        builtins.filter (line: builtins.match " *base0[0-9A-F]: *\"#?[0-9a-fA-F]{6}\".*" line != null) (
          pkgs.lib.splitString "\n" (builtins.readFile base16Scheme)
        )
      )
  );
in
{
  name = "kanagawa";
  variant = "wave";
  polarity = "dark";
  inherit base16Scheme colors;
  vscode = {
    extension = pkgs.vscode-utils.buildVscodeMarketplaceExtension {
      mktplcRef = {
        publisher = "metaphore";
        name = "kanagawa-vscode-color-theme";
        version = "1.2.0";
        hash = "sha256-5cyVI6mAe+jG+kYQBRkKNzIRDYoY4LpW71yamlNEHRM=";
      };
    };
    colorTheme = "Kanagawa Wave";
  };
  monospace = {
    name = "JetBrainsMonoNL Nerd Font";
    package = pkgs.nerd-fonts.jetbrains-mono or (pkgs.nerdfonts.override { fonts = [ "JetBrainsMono" ]; });
  };
  wallpaper =
    name:
    pkgs.runCommand "wallpaper-${name}.png" { nativeBuildInputs = [ pkgs.lutgen ]; } ''
      colors=$(sed -nE 's/^ *base0[0-9A-F]: *"#?([0-9a-fA-F]{6})".*/#\1/p' ${base16Scheme})
      lutgen apply -o $out ${./wallpapers + "/${name}.png"} -- $colors
    '';

  # wallpaper animado (GIF em loop infinito) gerado a partir da paleta do tema
  animatedWallpaper = pkgs.callPackage ./pkgs/digital-rain-wallpaper { base16Palette = colors; };
}
