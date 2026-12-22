# Construtor de home-manager config standalone, nomeada "<user>@<host>".
#
# Os modulos vem de lib/homeModules.nix (mesma lista usada quando o
# home-manager roda dentro do sistema, ver lib/mkHost.nix).
{ inputs, outputs }:
{
  user,
  host,
  system,
  sops ? true,
  modules ? [ ],
}:
inputs.home-manager.lib.homeManagerConfiguration {
  pkgs = inputs.nixpkgs.legacyPackages.${system};
  extraSpecialArgs = { inherit inputs outputs; };
  modules = import ./homeModules.nix { inherit inputs; } { inherit user host sops; } ++ modules;
}
