# Importado em toda home-manager config por lib/mkHome.nix.
{ ... }:
{
  imports = [
    ./dependencies.nix
    ./programs.nix
    ./services.nix
    ./sops.nix
    ./stylix.nix
  ];
}
