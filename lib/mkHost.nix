# Construtores de sistema (NixOS e nix-darwin).
#
# Todo host recebe hosts/common/global por baixo — essa camada nunca depende de
# um modulo de usuario para entrar. O modulo da maquina vem de
# hosts/<plataforma>/<hostname>.
#
# Usuarios do sistema NAO sao injetados aqui: quais usuarios existem em cada
# maquina nao se deduz do hostname, entao cada host importa
# hosts/common/users/<user>.nix explicitamente.
{ inputs, outputs }:
let
  global = ../hosts/common/global;

  args =
    specialArgs:
    {
      inherit inputs outputs;
    }
    // specialArgs;
in
{
  nixos =
    {
      hostname,
      modules ? [ ],
      specialArgs ? { },
    }:
    inputs.nixpkgs.lib.nixosSystem {
      specialArgs = args specialArgs;
      modules = [
        global
        ../hosts/nixos/${hostname}
        inputs.sops-nix.nixosModules.sops
      ]
      ++ modules;
    };

  darwin =
    {
      hostname,
      modules ? [ ],
      specialArgs ? { },
    }:
    inputs.nix-darwin.lib.darwinSystem {
      specialArgs = args specialArgs;
      modules = [
        global
        ../hosts/darwin/${hostname}
      ]
      ++ modules;
    };
}
