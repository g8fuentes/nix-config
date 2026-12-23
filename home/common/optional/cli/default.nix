{
  pkgs,
  lib,
  config,
  outputs,
  ...
}:
{

  imports = [
    ./cava.nix
    ./ytm.nix
  ];
  programs = {
    bat = {
      enable = true;
      extraPackages = with pkgs.bat-extras; [
        batdiff
        batman
        batgrep
        batwatch
      ];
    };
    bottom = {
      enable = true;
      package = pkgs.bottom;
      settings = {
        flags = {
          temperature_type = "c";
          rate = 500;
        };
        # o stylix define widgets.bg_color = base00, o que tapa a
        # transparência do terminal; redefine os widgets sem bg_color
        styles.widgets =
          with config.lib.stylix.colors.withHashtag;
          lib.mkForce {
            border_color = base03;
            selected_border_color = base0D;
            widget_title.color = base05;
            text.color = base05;
            selected_text = {
              color = base0D;
              bg_color = base03;
            };
            disabled_text.color = base02;
          };
      };
    };
    feh.enable = true;
    jq.enable = true;
    lsd.enable = true;
    yazi = {
      enable = true;
      package = pkgs.yazi;
      enableZshIntegration = true;
      keymap = { };
      settings = { };
      theme = { };
    };
  };

  home.packages = outputs.lib.available pkgs [
    "clock-rs"
    "cmatrix"
  ];

}
