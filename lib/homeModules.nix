# Lista de modulos de uma config home-manager "<user>@<host>".
#
# Compartilhada entre o home-manager standalone (lib/mkHome.nix) e o
# home-manager como modulo do sistema (lib/mkHost.nix), para os dois montarem
# exatamente a mesma config. Sempre na mesma ordem:
#   home/common/global           - base, em toda config
#   home/common/users/<user>.nix - o usuario
#   home/<user>/<host>.nix       - o host, so com o que e opcional
#
# `sops = false` para hosts sem o modulo do sops-nix (mercury roda single-user
# em proot). home/common/global/sops.nix ja se desativa sozinho nesse caso, o
# flag existe so para nao carregar o modulo.
{ inputs }:
{
  user,
  host,
  sops ? true,
}:
[
  inputs.stylix.homeModules.stylix
  inputs.nixvim.homeModules.nixvim
  ../home/common/global
  ../home/common/users/${user}.nix
  ../home/${user}/${host}.nix
]
++ inputs.nixpkgs.lib.optional sops inputs.sops-nix.homeModules.sops
