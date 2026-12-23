{ pkgs, ... }:
{
  programs.vivaldi = {
    enable = true;
    package = pkgs.vivaldi;
    commandLineArgs = [ "--no-default-browser-check" ];
  };

  home.sessionVariables.BROWSER = "vivaldi";
}
