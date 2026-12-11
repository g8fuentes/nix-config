{
  description = "g8-space nix config";

  inputs = {

    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.05";
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixos-unstable";
    home-manager.url = "github:nix-community/home-manager/release-26.05";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";

    nix-darwin.url = "github:nix-darwin/nix-darwin/nix-darwin-26.05";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";
    nixos-wsl.url = "github:nix-community/NixOS-WSL/main";
    nixvim.url = "github:nix-community/nixvim/nixos-26.05";
    nixvim.inputs.nixpkgs.follows = "nixpkgs";
    neorg-overlay.url = "github:nvim-neorg/nixpkgs-neorg-overlay";
    stylix.url = "github:nix-community/stylix/release-26.05";
    stylix.inputs.nixpkgs.follows = "nixpkgs";
    sops-nix.url = "github:Mic92/sops-nix";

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

      darwinConfigurations.m1 = mkHost.darwin { hostname = "m1"; };
      darwinPackages = self.darwinConfigurations.m1.pkgs;

      homeConfigurations = {
        "g8-fuentes@server" = mkHome {
          user = "g8-fuentes";
          host = "server";
          system = "x86_64-linux";
        };

        "g8-fuentes@desktop" = mkHome {
          user = "g8-fuentes";
          host = "desktop";
          system = "x86_64-linux";
        };

        "g8-fuentes@acer" = mkHome {
          user = "g8-fuentes";
          host = "acer";
          system = "x86_64-linux";
        };

        "g8-fuentes@avell" = mkHome {
          user = "g8-fuentes";
          host = "avell";
          system = "x86_64-linux";
        };

        # Termux: NixOS em proot como root, com Nix single-user
        "g8-fuentes@mercury" = mkHome {
          user = "g8-fuentes";
          host = "mercury";
          system = "aarch64-linux";
          sops = false;
        };

        "administrador@m1" = mkHome {
          user = "administrador";
          host = "m1";
          system = "aarch64-darwin";
        };
      };
    };
}
