{
  pkgs,
  config,
  inputs,
  ...
}:
let
  theme = import ../../../theme.nix { inherit pkgs; };
in
{
  imports = [ inputs.stylix.nixosModules.stylix ];

  _module.args.theme = theme;

  stylix = {
    enable = true;
    autoEnable = true;
    polarity = theme.polarity;
    base16Scheme = theme.base16Scheme;
    fonts.monospace = theme.monospace;
    opacity = {
      applications = 1.0;
      terminal = 1.0;
      desktop = 1.0;
    };
    override = { };
    targets = {
      console.enable = true;
      # sem stylix.image (host sem wallpaper) o grub cai no fundo sólido base00
      grub.useWallpaper = config.stylix.image != null;
    };
  };

}
