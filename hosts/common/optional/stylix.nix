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
      terminal = 0.85;
      desktop = 1.0;
    };
    override = { };
    targets = {
      console.enable = true;
      # tema do grub definido manualmente em hosts/common/optional/boot/grub.nix
      grub.enable = false;
    };
  };

}
