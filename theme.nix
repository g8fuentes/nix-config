{ pkgs }:
let
  base16Scheme = "${pkgs.base16-schemes}/share/themes/everforest-dark-hard.yaml";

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
  name = "everforest";
  variant = "hard";
  polarity = "dark";
  inherit base16Scheme colors;
  vscode = {
    # não existe no nixpkgs: baixado direto do Marketplace
    extension = pkgs.vscode-utils.extensionFromVscodeMarketplace {
      publisher = "sainnhe";
      name = "everforest";
      version = "0.3.0";
      hash = "sha256-nZirzVvM160ZTpBLTimL2X35sIGy5j2LQOok7a2Yc7U=";
    };
    colorTheme = "Everforest Dark";
    # settings extras da extensão (contraste hard)
    settings = {
      "everforest.darkContrast" = "hard";
    };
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
