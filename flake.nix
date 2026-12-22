{
  description = "g8-space nix config";

  inputs = {

    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.11";
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixos-unstable";
    home-manager.url = "github:nix-community/home-manager/release-26.11";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";

    nix-darwin.url = "github:nix-darwin/nix-darwin/nix-darwin-26.11";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";
    nixos-wsl.url = "github:nix-community/NixOS-WSL/main";
    nixvim.url = "github:nix-community/nixvim/nixos-26.11";
    nixvim.inputs.nixpkgs.follows = "nixpkgs";
    neorg-overlay.url = "github:nvim-neorg/nixpkgs-neorg-overlay";
    stylix.url = "github:nix-community/stylix/release-26.11";
    stylix.inputs.nixpkgs.follows = "nixpkgs";
    sops-nix.url = "github:Mic92/sops-nix";
    ytm-cli.url = "github:g8fuentes/ytm-cli";
    ytm-cli.inputs.nixpkgs.follows = "nixpkgs";

    nur = {
      url = "github:nix-community/NUR";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    zen-browser.url = "github:0xc000022070/zen-browser-flake";
    zen-browser.inputs.nixpkgs.follows = "nixpkgs-unstable";

  };

  outputs =
    { self, nixpkgs, ... }@inputs:
    let
      inherit (self) outputs;
      domain = "g8-space.com.br";
      forEachSystem = nixpkgs.lib.genAttrs [
        "x86_64-linux"
        "aarch64-linux"
        "x86_64-darwin"
        "aarch64-darwin"
      ];

      forEachPkgs = f: forEachSystem (sys: f nixpkgs.legacyPackages.${sys});

      mkHost = import ./lib/mkHost.nix { inherit inputs outputs; };
      mkHome = import ./lib/mkHome.nix { inherit inputs outputs; };
    in
    {
      lib = import ./lib { inherit (nixpkgs) lib; };
      overlays = import ./overlays { inherit inputs outputs; };
      packages = forEachPkgs (pkgs: import ./pkgs { inherit pkgs; });
      devShells = forEachPkgs (pkgs: import ./shell.nix { inherit pkgs; });

      nixosConfigurations = {
        server = mkHost.nixos {
          hostname = "server";
          specialArgs = { inherit domain; };
        };

        # NixOS dentro do WSL
        desktop = mkHost.nixos {
          hostname = "desktop";
          modules = [ inputs.nixos-wsl.nixosModules.wsl ];
        };

        acer = mkHost.nixos { hostname = "acer"; };
        avell = mkHost.nixos { hostname = "avell"; };
      };

      # home-manager do administrador roda junto do darwin-rebuild switch
      darwinConfigurations.m1 = mkHost.darwin {
        hostname = "m1";
        homeUsers = [ "administrador" ];
      };
      darwinPackages = self.darwinConfigurations.m1.pkgs;

      homeConfigurations = {
        "g8fuentes@server" = mkHome {
          user = "g8fuentes";
          host = "server";
          system = "x86_64-linux";
        };

        "g8fuentes@desktop" = mkHome {
          user = "g8fuentes";
          host = "desktop";
          system = "x86_64-linux";
        };

        "g8fuentes@acer" = mkHome {
          user = "g8fuentes";
          host = "acer";
          system = "x86_64-linux";
        };

        "g8fuentes@avell" = mkHome {
          user = "g8fuentes";
          host = "avell";
          system = "x86_64-linux";
        };

        # Termux: NixOS em proot como root, com Nix single-user
        "g8fuentes@mercury" = mkHome {
          user = "g8fuentes";
          host = "mercury";
          system = "aarch64-linux";
          sops = false;
        };

        # administrador@m1 não tem standalone: roda dentro de
        # darwinConfigurations.m1 (darwin-rebuild switch)
      };
    };
}
