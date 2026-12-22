{ pkgs, inputs, ... }:
{
  # lives in its own repo now: github:g8fuentes/ytm-cli
  home.packages = [
    inputs.ytm-cli.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];
}
