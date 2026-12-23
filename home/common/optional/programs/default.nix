{ pkgs, ... }:
{

  imports = [
    ./vscode.nix
    ./xdg.nix
  ];
  programs = {

    concord = {
      enable = true;
    };
    onlyoffice.enable = true;
    obs-studio = {
      enable = true;
      plugins = with pkgs.obs-studio-plugins; [
        obs-backgroundremoval
        obs-pipewire-audio-capture
        obs-shaderfilter
        wlrobs
      ];
    };
  };
  home.packages = with pkgs; [
    pulsemixer
  ];

}
