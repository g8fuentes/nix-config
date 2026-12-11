# Construtor de home-manager config, nomeada "<user>@<host>".
#
# Monta tres camadas, sempre na mesma ordem:
#   home/common/global           - base, em toda config
#   home/common/users/<user>.nix - o usuario (vem do nome da config)
#   home/<user>/<host>.nix       - o host, so com o que e opcional
#
# `sops = false` para hosts sem o modulo do sops-nix (mercury roda single-user
# em proot). home/common/global/sops.nix ja se desativa sozinho nesse caso, o
# flag existe so para nao carregar o modulo.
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
  modules = [
    inputs.stylix.homeModules.stylix
    inputs.nixvim.homeModules.nixvim
    ../home/common/global
    ../home/common/users/${user}.nix
    ../home/${user}/${host}.nix
  ]
  ++ inputs.nixpkgs.lib.optional sops inputs.sops-nix.homeModules.sops
  ++ modules;
}
