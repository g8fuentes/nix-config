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
  homeModules = import ./homeModules.nix { inherit inputs; };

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

  # `homeUsers`: usuarios cujo home-manager roda junto do `darwin-rebuild
  # switch`, com a mesma config de home/<user>/<hostname>.nix que o
  # standalone "<user>@<hostname>" usaria.
  darwin =
    {
      hostname,
      homeUsers ? [ ],
      modules ? [ ],
      specialArgs ? { },
    }:
    inputs.nix-darwin.lib.darwinSystem {
      specialArgs = args specialArgs;
      modules = [
        global
        ../hosts/darwin/${hostname}
      ]
      ++ inputs.nixpkgs.lib.optionals (homeUsers != [ ]) [
        inputs.home-manager.darwinModules.home-manager
        {
          home-manager = {
            # pkgs próprio do HM: cada usuário já define nixpkgs.config/overlays
            useGlobalPkgs = false;
            useUserPackages = true;
            # arquivos que já existam fora do HM viram *.hm-bak em vez de travar
            backupFileExtension = "hm-bak";
            extraSpecialArgs = { inherit inputs outputs; };
            users = inputs.nixpkgs.lib.genAttrs homeUsers (user: {
              imports = homeModules {
                inherit user;
                host = hostname;
              };
            });
          };
        }
      ]
      ++ modules;
    };
}
