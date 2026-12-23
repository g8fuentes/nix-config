{ inputs, ... }: {

  flake-inputs = final: _: {
    inputs = builtins.mapAttrs (_: flake:
      let
        legacyPackages = (flake.legacyPackages or { }).${final.stdenv.hostPlatform.system} or { };
        packages = (flake.packages or { }).${final.stdenv.hostPlatform.system} or { };
      in if legacyPackages != { } then legacyPackages else packages) inputs;
  };
  unstable-packages = final: _: {
    unstable = import inputs.nixpkgs-unstable {
      system = final.stdenv.hostPlatform.system;
      config.allowUnfree = true;
    };
  };

  neorg =
    final: prev:
    inputs.neorg-overlay.overlays.default (final // { system = final.stdenv.hostPlatform.system; }) prev;
}
